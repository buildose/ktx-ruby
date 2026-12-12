require_relative "constants"

module KTX
  class Texture
    # Only define stubs if extension is not loaded
    unless $ktx_extension_loaded
      # Open a texture file with automatic cleanup via block
      # @param path [String] Path to KTX file
      # @param load_image_data [Boolean] Whether to load image data immediately
      # @yield [Texture] The texture object
      # @return [Object] Block return value
      def self.open(path, load_image_data: true, &block)
        texture = from_file(path, load_image_data: load_image_data)
        return texture unless block_given?

        begin
          yield texture
        ensure
          texture.close unless texture.closed?
        end
      end

      # Create texture from file
      # @param path [String] Path to KTX file
      # @param load_image_data [Boolean] Whether to load image data immediately
      # @return [Texture, Texture2] Appropriate texture subclass
      def self.from_file(path, load_image_data: true)
        raise NotImplementedError, "C extension not loaded"
      end

      # Create texture from memory
      # @param bytes [String] Binary KTX data
      # @param load_image_data [Boolean] Whether to load image data immediately
      # @return [Texture, Texture2] Appropriate texture subclass
      def self.from_memory(bytes, load_image_data: true)
        raise NotImplementedError, "C extension not loaded"
      end

      # Close the texture and free native resources
      def close
        raise NotImplementedError, "C extension not loaded"
      end

      # Check if texture is closed
      # @return [Boolean]
      def closed?
        raise NotImplementedError, "C extension not loaded"
      end

      # Width of base level
      # @return [Integer]
      def width
        raise NotImplementedError, "C extension not loaded"
      end

      # Height of base level
      # @return [Integer]
      def height
        raise NotImplementedError, "C extension not loaded"
      end

      # Depth of base level
      # @return [Integer]
      def depth
        raise NotImplementedError, "C extension not loaded"
      end

      # Number of dimensions (1, 2, or 3)
      # @return [Integer]
      def num_dimensions
        raise NotImplementedError, "C extension not loaded"
      end

      # Number of mip levels
      # @return [Integer]
      def num_levels
        raise NotImplementedError, "C extension not loaded"
      end

      # Number of array layers
      # @return [Integer]
      def num_layers
        raise NotImplementedError, "C extension not loaded"
      end

      # Number of faces (6 for cubemap, 1 otherwise)
      # @return [Integer]
      def num_faces
        raise NotImplementedError, "C extension not loaded"
      end

      # @return [Boolean] true if array texture
      def array?
        raise NotImplementedError, "C extension not loaded"
      end

      # @return [Boolean] true if cubemap
      def cubemap?
        raise NotImplementedError, "C extension not loaded"
      end

      # @return [Boolean] true if compressed format
      def compressed?
        raise NotImplementedError, "C extension not loaded"
      end

      # @return [Boolean] true if mipmaps should be generated
      def generate_mipmaps?
        raise NotImplementedError, "C extension not loaded"
      end

      # Total size of image data in bytes
      # @return [Integer]
      def data_size
        raise NotImplementedError, "C extension not loaded"
      end

      # Size of one element in bytes
      # @return [Integer]
      def element_size
        raise NotImplementedError, "C extension not loaded"
      end

      # Class ID (1 = Texture1, 2 = Texture2)
      # @return [Integer]
      def class_id
        raise NotImplementedError, "C extension not loaded"
      end

      # @return [Boolean] true if KTX2 texture
      def texture2?
        class_id == ClassId::TEXTURE2
      end

      # Get image offset for a given level/layer/face
      # @param level [Integer] Mip level
      # @param layer [Integer] Array layer (default 0)
      # @param face_slice [Integer] Face slice (default 0)
      # @return [Integer] Byte offset
      def image_offset(level, layer = 0, face_slice = 0)
        raise NotImplementedError, "C extension not loaded"
      end

      # Get image size for a given level
      # @param level [Integer] Mip level
      # @return [Integer] Size in bytes
      def image_size(level)
        raise NotImplementedError, "C extension not loaded"
      end

      # Get copy of all image data
      # @return [String] Binary data
      def data
        raise NotImplementedError, "C extension not loaded"
      end

      # Load image data from file (for textures opened with load_image_data: false)
      def load_image_data
        raise NotImplementedError, "C extension not loaded"
      end

      # Set image data from memory
      # @param level [Integer] Mip level
      # @param layer [Integer] Array layer
      # @param face_slice [Integer] Face slice
      # @param bytes [String] Binary image data
      def set_image_from_memory(level, layer, face_slice, bytes)
        raise NotImplementedError, "C extension not loaded"
      end

      # Write texture to file
      # @param path [String] Output path
      def write_to_file(path)
        raise NotImplementedError, "C extension not loaded"
      end

      # Get texture as binary KTX data
      # @return [String] Binary KTX data
      def to_bytes
        raise NotImplementedError, "C extension not loaded"
      end

      # Get all metadata as Hash
      # @return [Hash<String, String>]
      def metadata
        raise NotImplementedError, "C extension not loaded"
      end

      # Set metadata key-value pair
      # @param key [String]
      # @param value [String]
      def set_metadata(key, value)
        raise NotImplementedError, "C extension not loaded"
      end

      # Delete metadata key
      # @param key [String]
      def delete_metadata(key)
        raise NotImplementedError, "C extension not loaded"
      end
    end

    # Inspect for debugging
    def inspect
      if closed?
        "#<#{self.class}:0x#{object_id.to_s(16)} closed>"
      else
        "#<#{self.class}:0x#{object_id.to_s(16)} #{width}x#{height}x#{depth} " \
        "levels=#{num_levels} layers=#{num_layers} faces=#{num_faces} " \
        "compressed=#{compressed?} class_id=#{class_id}>"
      end
    end
  end
end