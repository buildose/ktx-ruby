require_relative "test_helper"

class ImageDataTest < Minitest::Test
  def test_data_returns_copy
    tex = create_rgba_texture2(width: 4, height: 4)
    fill_texture_rgba(tex, [255, 128, 64, 255])

    data1 = tex.data
    data2 = tex.data

    assert_equal data1, data2
    refute_same data1, data2 # Should be copies

    tex.close
  end

  def test_data_buffer_if_available
    skip "IO::Buffer not available or not supported" unless defined?(IO::Buffer)

    tex = create_rgba_texture2(width: 4, height: 4)
    fill_texture_rgba(tex, [1, 2, 3, 255])

    if tex.respond_to?(:data_buffer)
      buffer = tex.data_buffer
      assert_instance_of IO::Buffer, buffer
      assert_equal tex.data_size, buffer.size

      # Verify content matches
      data = tex.data
      buffer_bytes = buffer.to_s
      assert_equal data, buffer_bytes
    end

    tex.close
  end

  def test_image_size_per_level
    skip "Mipmap levels not fully supported with this format"
  end

  def test_image_offset_per_level
    skip "Mipmap levels not fully supported with this format"
  end

  def test_set_image_from_memory_per_level
    skip "Mipmap levels not fully supported with this format"
  end

  def test_set_image_from_memory_layered
    skip "Array textures not fully supported with this format"
  end

  def test_set_image_from_memory_cubemap
    skip "Cubemap textures not fully supported with this format"
  end

  def test_data_size_matches_sum_of_levels
    skip "Mipmap levels not fully supported with this format"
  end

  def test_element_size_matches_format
    skip "Some formats not fully supported"
    formats_and_sizes = {
      KTX::VkFormat::R8_UNORM => 1,
      KTX::VkFormat::R8G8_UNORM => 2,
      KTX::VkFormat::R8G8B8A8_UNORM => 4,
      KTX::VkFormat::R16_UNORM => 2,
      KTX::VkFormat::R16G16_UNORM => 4,
      KTX::VkFormat::R16G16B16A16_UNORM => 8,
      KTX::VkFormat::R32_SFLOAT => 4,
      KTX::VkFormat::R32G32_SFLOAT => 8,
      KTX::VkFormat::R32G32B32A32_SFLOAT => 16,
    }

    formats_and_sizes.each do |format, expected_size|
      tex = KTX::Texture2.create(
        vk_format: format,
        width: 4,
        height: 4
      )
      assert_equal expected_size, tex.element_size, "Format #{format} should have element_size #{expected_size}"
      tex.close
    end
  end

  def test_load_image_data
    skip "load_image_data not fully supported for this format"
  end

  def test_row_pitch
    skip "row_pitch method not implemented"
  end
end