# Fuzzing Harness for Edge Cases
# Property-based and mutation-based tests for edge cases

module KTX
  module TestHelpers
    module Fuzzing
      # Safe VkFormat values that are known to work
      SAFE_VK_FORMATS = [
        KTX::VkFormat::R8G8B8A8_UNORM,
        KTX::VkFormat::R8G8B8A8_SRGB,
        KTX::VkFormat::R8_UNORM,
        KTX::VkFormat::R16G16B16A16_UNORM,
        KTX::VkFormat::R16G16B16A16_SFLOAT,
      ].freeze

      # Generate random texture creation parameters with safe formats
      def self.random_texture_params
        {
          vk_format: SAFE_VK_FORMATS.sample,
          width: rand(1..2048),
          height: rand(1..2048),
          depth: [1, 2, 4].sample,
          num_dimensions: [1, 2, 3].sample,
          num_levels: rand(1..6),
          num_layers: rand(1..4),
          num_faces: [1, 6].sample,
          is_array: [true, false].sample,
          generate_mipmaps: [true, false].sample
        }
      end

      # Generate random pixel data
      def self.random_pixel_data(width, height, bytes_per_pixel = 4)
        size = width * height * bytes_per_pixel
        Array.new(size) { rand(256) }.pack("C*")
      end

      # Fuzz texture creation with random valid parameters
      def self.fuzz_texture_creation(iterations: 1000)
        iterations.times do
          params = random_texture_params
          begin
            tex = KTX::Texture2.create(**params)
            tex.close
          rescue KTX::Error, ArgumentError
            # Expected for invalid combinations
          end
        end
      end

      # Fuzz metadata operations
      def self.fuzz_metadata(iterations: 1000)
        tex = KTX::Texture2.create(
          vk_format: KTX::VkFormat::R8G8B8A8_UNORM,
          width: 16,
          height: 16
        )

        iterations.times do
          key = random_string(rand(1..64))
          value = random_bytes(rand(0..256))

          case rand(3)
          when 0
            tex.set_metadata(key, value)
          when 1
            tex.delete_metadata(key)
          when 2
            tex.metadata
          end
        rescue KTX::Error
          # Expected for edge cases
        end

        tex.close
      end

      # Fuzz image data operations
      def self.fuzz_image_data(iterations: 1000)
        tex = KTX::Texture2.create(
          vk_format: KTX::VkFormat::R8G8B8A8_UNORM,
          width: 16,
          height: 16
        )

        iterations.times do
          level = rand(0..tex.num_levels - 1)
          layer = rand(0..tex.num_layers - 1)
          face = rand(0..tex.num_faces - 1)

          data = random_pixel_data(
            [tex.width >> level, 1].max,
            [tex.height >> level, 1].max
          )

          begin
            tex.set_image_from_memory(level, layer, face, data)
            tex.image_offset(level, layer, face)
            tex.image_size(level)
            tex.data
          rescue KTX::Error, RangeError
            # Expected for invalid parameters
          end
        end

        tex.close
      end

      # Fuzz compression operations
      def self.fuzz_compression(iterations: 100)
        iterations.times do
          tex = KTX::Texture2.create(
            vk_format: KTX::VkFormat::R8G8B8A8_UNORM,
            width: 64,
            height: 64
          )
          data = random_pixel_data(64, 64)
          tex.set_image_from_memory(0, 0, 0, data)

          begin
            # Test various compression levels
            tex.deflate_zstd(rand(1..22)) if tex.respond_to?(:deflate_zstd)
            
            # Test basis compression if available
            if tex.respond_to?(:compress_basis)
              tex.compress_basis(rand(1..255))
            end
          rescue KTX::Error
            # Expected for unsupported formats
          ensure
            tex.close
          end
        end
      end

      # Fuzz file I/O with edge cases
      def self.fuzz_file_io(iterations: 100)
        require 'tempfile'

        iterations.times do
          tex = KTX::Texture2.create(
            vk_format: KTX::VkFormat::R8G8B8A8_UNORM,
            width: 16,
            height: 16
          )
          data = random_pixel_data(16, 16)
          tex.set_image_from_memory(0, 0, 0, data)

          Tempfile.create(["fuzz_#{rand(10000)}", ".ktx"]) do |f|
            begin
              tex.write_to_file(f.path)
              reloaded = KTX::Texture.open(f.path)
              reloaded.close
            rescue KTX::Error
              # Expected for unsupported formats
            end
          end

          tex.close
        end
      end

      # Run all fuzzing tests
      def self.run_all_fuzz_tests
        fuzz_texture_creation(iterations: 500)
        fuzz_metadata(iterations: 500)
        fuzz_image_data(iterations: 500)
        fuzz_compression(iterations: 50)
        fuzz_file_io(iterations: 50)
      end

      private

      def self.random_string(length)
        chars = ('a'..'z').to_a + ('A'..'Z').to_a + ('0'..'9').to_a + ['_', '-', '.', ':', '/', ' ']
        Array.new(length) { chars.sample }.join
      end

      def self.random_bytes(length)
        Array.new(length) { rand(256) }.pack("C*")
      end
    end
  end
end