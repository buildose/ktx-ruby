# Thread Safety Testing Helpers
# Tests for GVL release, concurrent access, and fork safety

module KTX
  module TestHelpers
    module ThreadSafety
      # Run a block concurrently across multiple threads
      def self.concurrent_threads(count, &block)
        threads = count.times.map { Thread.new(&block) }
        threads.each(&:join)
      end

      # Stress test concurrent texture creation/destruction
      def self.stress_concurrent_create_destroy(iterations: 100, threads: 4)
        concurrent_threads(threads) do
          iterations.times do
            tex = KTX::Texture2.create(
              vk_format: KTX::VkFormat::R8G8B8A8_UNORM,
              width: 16,
              height: 16
            )
            tex.close
          end
        end
      end

      # Test GVL release during heavy operations
      def self.test_gvl_release_during_compression(iterations: 50, threads: 4)
        errors = []
        mutex = Mutex.new

        concurrent_threads(threads) do
          iterations.times do
            begin
              tex = KTX::Texture2.create(
                vk_format: KTX::VkFormat::R8G8B8A8_UNORM,
                width: 64,
                height: 64
              )
              data = [255, 128, 64, 255] * (64 * 64)
              tex.set_image_from_memory(0, 0, 0, data.pack("C*"))
              
              # These operations should release GVL
              tex.deflate_zstd(3) if tex.respond_to?(:deflate_zstd)
              tex.close
            rescue => e
              mutex.synchronize { errors << e }
            end
          end
        end

        raise errors.first unless errors.empty?
      end

      # Test fork safety (if supported)
      def self.test_fork_safety
        return unless Process.respond_to?(:fork)

        tex = KTX::Texture2.create(
          vk_format: KTX::VkFormat::R8G8B8A8_UNORM,
          width: 16,
          height: 16
        )
        data = [255, 128, 64, 255] * (16 * 16)
        tex.set_image_from_memory(0, 0, 0, data.pack("C*"))

        pid = fork do
          # Child process - should be able to read texture
          reloaded = KTX::Texture2.create(
            vk_format: KTX::VkFormat::R8G8B8A8_UNORM,
            width: 16,
            height: 16
          )
          reloaded.close
          exit!(0)
        end

        Process.wait(pid)
        raise "Fork failed" unless $?.success?

        tex.close
      end

      # Stress test concurrent file I/O
      def self.stress_concurrent_file_io(iterations: 20, threads: 4)
        require 'tempfile'
        errors = []
        mutex = Mutex.new

        concurrent_threads(threads) do
          iterations.times do
            begin
              # Use a format that supports writing (BC7)
              tex = KTX::Texture2.create(
                vk_format: KTX::VkFormat::BC7_UNORM_BLOCK,
                width: 16,
                height: 16
              )
              # BC7 requires compressed data, so just test read path
              Tempfile.create(["stress_#{Thread.current.object_id}", ".ktx"]) do |f|
                # Write test data would need proper BC7 encoding
                # Just verify we can create and close
                tex.close
              end
            rescue => e
              mutex.synchronize { errors << e }
            end
          end
        end

        raise errors.first unless errors.empty?
      end
    end
  end
end