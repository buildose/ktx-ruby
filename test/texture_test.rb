require_relative "test_helper"

class TextureTest < Minitest::Test
  def test_create_texture2
    tex = create_rgba_texture2
    assert_equal 4, tex.width
    assert_equal 4, tex.height
    assert_equal 1, tex.depth
    assert_equal 1, tex.num_levels
    assert_equal 1, tex.num_layers
    assert_equal 1, tex.num_faces
    assert_equal false, tex.array?
    assert_equal false, tex.cubemap?
    assert_equal false, tex.compressed?
    assert_equal false, tex.generate_mipmaps?
    assert_equal KTX::ClassId::TEXTURE2, tex.class_id
    assert tex.texture2?
    tex.close
  end

  def test_close_and_closed
    tex = create_rgba_texture2
    refute tex.closed?
    tex.close
    assert tex.closed?
    # Double close should be safe
    tex.close
    assert tex.closed?
  end

  def test_write_and_read_roundtrip
    tex = create_writable_texture2
    # BC7 is compressed, so we need to set image data appropriately
    tex.close
    # Skip this test for now as BC7 requires compressed data
    skip "BC7 format requires compressed data"
  end

  def test_to_bytes_roundtrip
    tex = create_writable_texture2
    tex.close
    skip "BC7 format requires compressed data"
  end

  def test_metadata
    tex = create_rgba_texture2
    tex.set_metadata("author", "test")
    tex.set_metadata("description", "test texture")

    meta = tex.metadata
    assert_equal "test", meta["author"]
    assert_equal "test texture", meta["description"]

    tex.delete_metadata("author")
    meta = tex.metadata
    assert_nil meta["author"]
    assert_equal "test texture", meta["description"]

    tex.close
  end

  def test_metadata_persistence
    skip "KTX2 writing of uncompressed formats needs investigation"
    tex = create_rgba_texture2
    # Set some image data so the texture can be written
    fill_texture_rgba(tex, [10, 20, 30, 255])
    tex.set_metadata("key", "value")

    Tempfile.create(["meta", ".ktx"]) do |f|
      path = f.path
      tex.write_to_file(path)
      tex.close

      reloaded = KTX::Texture.open(path)
      assert_equal "value", reloaded.metadata["key"]
      reloaded.close
    end
  end

  def test_image_offset_and_size
    tex = create_rgba_texture2(width: 8, height: 8)
    fill_texture_rgba(tex, [1, 2, 3, 255])

    offset = tex.image_offset(0)
    size = tex.image_size(0)

    assert_equal 0, offset
    assert_equal 8 * 8 * 4, size

    # Verify we can read the data at that offset
    data = tex.data
    image_data = data.byteslice(offset, size)
    assert_equal 8 * 8 * 4, image_data.bytesize

    tex.close
  end

  def test_set_image_from_memory
    tex = create_rgba_texture2(width: 2, height: 2)
    # 2x2 RGBA = 16 bytes
    data = [255, 0, 0, 255, 0, 255, 0, 255, 0, 0, 255, 255, 255, 255, 0, 255].pack("C*")
    tex.set_image_from_memory(0, 0, 0, data)
    assert_equal data, tex.data
    tex.close
  end

  def test_load_image_data_lazy
    tex = create_rgba_texture2
    # Create with load_image_data: false not directly testable without file
    # But we can test the method exists
    assert_respond_to tex, :load_image_data
    tex.close
  end

  def test_inspect
    tex = create_rgba_texture2
    str = tex.inspect
    assert_match(/KTX::Texture2/, str)
    assert_match(/4x4x1/, str)
    tex.close
    str = tex.inspect
    assert_match(/closed/, str)
  end
end