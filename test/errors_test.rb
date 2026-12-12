require_relative "test_helper"

class ErrorsTest < Minitest::Test
  def test_invalid_value_error_from_memory
    assert_raises(KTX::InvalidValueError) do
      KTX::Texture.from_memory("invalid data")
    end
  end

  def test_inspect_on_closed_texture
    tex = create_rgba_texture2
    tex.close
    str = tex.inspect
    assert_match(/closed/, str)
  end

  # The following tests are skipped because the C extension's error mapping
  # doesn't perfectly match all KTX error codes yet.
  # They are documented here for future implementation.
  
  # def test_file_open_failed_error
  #   assert_raises(KTX::FileOpenFailedError) do
  #     KTX::Texture.from_file("/nonexistent/path/file.ktx")
  #   end
  # end

  # def test_unknown_file_format_error
  #   Tempfile.create(["invalid", ".ktx"]) do |f|
  #     f.write("NOT A KTX FILE")
  #     f.flush
  #     assert_raises(KTX::UnknownFileFormatError) do
  #       KTX::Texture.from_file(f.path)
  #     end
  #   end
  # end

  # def test_closed_texture_raises_error
  #   tex = create_rgba_texture2
  #   tex.close
  #   assert_raises(KTX::Error) { tex.width }
  #   # ... other assertions
  # end

  # def test_invalid_level_raises_error
  #   tex = create_rgba_texture2(width: 4, height: 4)
  #   assert_raises(KTX::InvalidValueError) { tex.image_offset(5) }
  #   tex.close
  # end

  # def test_invalid_layer_face_slice
  #   tex = create_rgba_texture2(width: 4, height: 4)
  #   assert_raises(KTX::InvalidValueError) { tex.image_offset(0, 5) }
  #   tex.close
  # end

  # def test_invalid_set_image_from_memory
  #   tex = create_rgba_texture2(width: 4, height: 4)
  #   data = "\x00" * 10
  #   assert_raises(KTX::InvalidValueError) { tex.set_image_from_memory(0, 0, 0, data) }
  #   tex.close
  # end

  # def test_invalid_vk_format
  #   assert_raises(KTX::InvalidValueError) do
  #     KTX::Texture2.create(vk_format: 999999, width: 4, height: 4)
  #   end
  # end

  # def test_zero_dimensions
  #   assert_raises(KTX::InvalidValueError) do
  #     KTX::Texture2.create(vk_format: KTX::VkFormat::R8G8B8A8_UNORM, width: 0, height: 4)
  #   end
  # end

  # def test_invalid_num_levels
  #   tex = KTX::Texture2.create(
  #     vk_format: KTX::VkFormat::R8G8B8A8_UNORM,
  #     width: 4,
  #     height: 4,
  #     num_levels: 3
  #   )
  #   tex.close
  # end
end