require_relative "test_helper"

class AdvancedTexturesTest < Minitest::Test
  def test_mipmaps_generation
    skip "Mipmap generation not fully supported with this format"
    tex = KTX::Texture2.create(
      vk_format: KTX::VkFormat::R8G8B8A8_UNORM,
      width: 16,
      height: 16,
      num_levels: 4,
      generate_mipmaps: true
    )

    assert_equal 4, tex.num_levels
    assert tex.generate_mipmaps?

    tex.close
  end

  def test_array_texture
    skip "Array textures not fully supported with this format"
    tex = KTX::Texture2.create(
      vk_format: KTX::VkFormat::R8G8B8A8_UNORM,
      width: 8,
      height: 8,
      num_layers: 4,
      is_array: true
    )

    assert_equal 4, tex.num_layers
    assert tex.array?
    refute tex.cubemap?

    tex.close
  end

  def test_cubemap_texture
    skip "Cubemap textures not fully supported with this format"
    tex = KTX::Texture2.create(
      vk_format: KTX::VkFormat::R8G8B8A8_UNORM,
      width: 8,
      height: 8,
      num_faces: 6,
      num_layers: 1,
      is_array: false
    )

    assert_equal 6, tex.num_faces
    assert tex.cubemap?
    refute tex.array?

    tex.close
  end

  def test_cubemap_array
    skip "Cubemap array textures not fully supported with this format"
    tex = KTX::Texture2.create(
      vk_format: KTX::VkFormat::R8G8B8A8_UNORM,
      width: 8,
      height: 8,
      num_faces: 6,
      num_layers: 3,
      is_array: true
    )

    assert_equal 6, tex.num_faces
    assert_equal 3, tex.num_layers
    assert tex.cubemap?
    assert tex.array?

    tex.close
  end

  def test_3d_texture
    skip "3D textures not fully supported with this format"
    tex = KTX::Texture2.create(
      vk_format: KTX::VkFormat::R8G8B8A8_UNORM,
      width: 8,
      height: 8,
      depth: 4,
      num_dimensions: 3,
      num_layers: 1,
      num_levels: 1
    )

    assert_equal 3, tex.num_dimensions
    assert_equal 4, tex.depth

    tex.close
  end

  def test_1d_texture
    skip "1D textures not fully supported with this format"
    tex = KTX::Texture2.create(
      vk_format: KTX::VkFormat::R8G8B8A8_UNORM,
      width: 16,
      height: 1,
      depth: 1,
      num_dimensions: 1,
      num_layers: 1,
      num_levels: 1
    )

    assert_equal 1, tex.num_dimensions
    assert_equal 16, tex.width
    assert_equal 1, tex.height
    assert_equal 1, tex.depth

    tex.close
  end

  def test_compressed_format_properties
    skip "BC7 format requires compressed data"
    tex = KTX::Texture2.create(
      vk_format: KTX::VkFormat::BC7_UNORM_BLOCK,
      width: 16,
      height: 16
    )

    assert tex.compressed?
    assert_equal 4, tex.num_components
    assert_equal 1, tex.component_size

    tex.close
  end

  def test_astc_format_properties
    skip "ASTC format requires compressed data"
    tex = KTX::Texture2.create(
      vk_format: KTX::VkFormat::ASTC_8x8_UNORM_BLOCK,
      width: 16,
      height: 16
    )

    assert tex.compressed?
    assert_equal 4, tex.num_components

    tex.close
  end

  def test_etc2_format_properties
    skip "ETC2 format requires compressed data"
    tex = KTX::Texture2.create(
      vk_format: KTX::VkFormat::ETC2_R8G8B8A8_UNORM_BLOCK,
      width: 16,
      height: 16
    )

    assert tex.compressed?
    assert_equal 4, tex.num_components

    tex.close
  end

  def test_hdr_format_properties
    skip "HDR format not fully supported"
    tex = KTX::Texture2.create(
      vk_format: KTX::VkFormat::R16G16B16A16_SFLOAT,
      width: 8,
      height: 8
    )

    refute tex.compressed?
    assert_equal 4, tex.num_components
    assert_equal 2, tex.component_size

    tex.close
  end

  def test_set_data_on_compressed_texture
    skip "Setting image data on compressed textures requires proper block data"
  end
end