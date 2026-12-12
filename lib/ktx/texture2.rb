require_relative "constants"

module KTX
  class Texture2 < Texture
    unless $ktx_extension_loaded
      # Create a new KTX2 texture
      # @param vk_format [Integer] VkFormat value
      # @param width [Integer] Base width
      # @param height [Integer] Base height
      # @param depth [Integer] Base depth (default 1)
      # @param num_dimensions [Integer] Number of dimensions (default 2)
      # @param num_levels [Integer] Number of mip levels (default 1)
      # @param num_layers [Integer] Number of array layers (default 1)
      # @param num_faces [Integer] Number of faces (default 1)
      # @param is_array [Boolean] Whether it's an array texture (default false)
      # @param generate_mipmaps [Boolean] Whether to generate mipmaps (default false)
      # @return [Texture2]
      def self.create(vk_format:, width:, height:, depth: 1, num_dimensions: 2,
                      num_levels: 1, num_layers: 1, num_faces: 1,
                      is_array: false, generate_mipmaps: false)
        raise NotImplementedError, "C extension not loaded"
      end
    else
      # When C extension is loaded, define create method that handles keyword arguments
      def self.create(vk_format:, width:, height:, depth: 1, num_dimensions: 2,
                      num_levels: 1, num_layers: 1, num_faces: 1,
                      is_array: false, generate_mipmaps: false)
        opts = {
          vk_format: vk_format,
          width: width,
          height: height,
          depth: depth,
          num_dimensions: num_dimensions,
          num_levels: num_levels,
          num_layers: num_layers,
          num_faces: num_faces,
          is_array: is_array,
          generate_mipmaps: generate_mipmaps
        }
        ktx_texture2_create_from_hash(opts)
      end

      # VkFormat of the texture
      # @return [Integer]
      def vk_format
        raise NotImplementedError, "C extension not loaded"
      end

      # Supercompression scheme
      # @return [Integer] One of SupercompressionScheme constants
      def supercompression_scheme
        raise NotImplementedError, "C extension not loaded"
      end

      # @return [Boolean] true if texture needs transcoding
      def needs_transcoding?
        raise NotImplementedError, "C extension not loaded"
      end

      # Number of color components
      # @return [Integer]
      def num_components
        raise NotImplementedError, "C extension not loaded"
      end

      # Size of each component in bytes
      # @return [Integer]
      def component_size
        raise NotImplementedError, "C extension not loaded"
      end

      # Deflate texture using Zstd supercompression
      # @param level [Integer] Compression level (default 3)
      def deflate_zstd(level = 3)
        raise NotImplementedError, "C extension not loaded"
      end

      # Compress texture using Basis Universal
      # @param quality [Integer] Quality 1-255 (default 128)
      def compress_basis(quality: 128)
        raise NotImplementedError, "C extension not loaded"
      end

      # Transcode Basis compressed texture to another format
      # @param output_format [Integer] TranscodeFormat constant
      # @param flags [Integer] Transcode flags (default 0)
      def transcode_basis(output_format, flags: 0)
        raise NotImplementedError, "C extension not loaded"
      end
    end

    # Inspect for debugging
    def inspect
      if closed?
        "#<#{self.class}:0x#{object_id.to_s(16)} closed>"
      else
        "#<#{self.class}:0x#{object_id.to_s(16)} #{width}x#{height}x#{depth} " \
        "vk_format=#{vk_format} levels=#{num_levels} layers=#{num_layers} " \
        "supercompression=#{supercompression_scheme} needs_transcoding=#{needs_transcoding?}>"
      end
    end
  end
end