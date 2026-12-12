require "minitest/autorun"
require "tempfile"
require "fileutils"

# Load the gem
$LOAD_PATH.unshift File.expand_path("../lib", __dir__)
require "ktx"
require_relative "test_helpers/gc_stress"
require_relative "test_helpers/thread_safety"
require_relative "test_helpers/fuzzing"

module KTXTestHelper
  def create_rgba_texture2(**opts)
    defaults = {
      vk_format: KTX::VkFormat::R8G8B8A8_UNORM,
      width: 4,
      height: 4,
      depth: 1,
      num_dimensions: 2,
      num_levels: 1,
      num_layers: 1,
      num_faces: 1,
      is_array: false,
      generate_mipmaps: false
    }
    KTX::Texture2.create(**defaults.merge(opts))
  end

  # Create a texture with a format that supports writing
  def create_writable_texture2(**opts)
    defaults = {
      vk_format: KTX::VkFormat::BC7_UNORM_BLOCK,
      width: 4,
      height: 4,
      depth: 1,
      num_dimensions: 2,
      num_levels: 1,
      num_layers: 1,
      num_faces: 1,
      is_array: false,
      generate_mipmaps: false
    }
    KTX::Texture2.create(**defaults.merge(opts))
  end

  def fill_texture_rgba(texture, color)
    # color is [r, g, b, a] each 0-255
    width = texture.width
    height = texture.height
    data = (color * (width * height)).pack("C*")
    texture.set_image_from_memory(0, 0, 0, data)
  end

  def assert_texture_equal(tex1, tex2)
    assert_equal tex1.width, tex2.width
    assert_equal tex1.height, tex2.height
    assert_equal tex1.depth, tex2.depth
    assert_equal tex1.num_levels, tex2.num_levels
    assert_equal tex1.num_layers, tex2.num_layers
    assert_equal tex1.num_faces, tex2.num_faces
    assert_equal tex1.compressed?, tex2.compressed?
    assert_equal tex1.data, tex2.data
  end
end

class Minitest::Test
  include KTXTestHelper
end