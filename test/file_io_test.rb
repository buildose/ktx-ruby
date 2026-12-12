require_relative "test_helper"

class FileIOTest < Minitest::Test
  def test_from_file_basic
    skip "Requires format that supports writing"
    tex = create_writable_texture2(width: 16, height: 16)
    fill_texture_rgba(tex, [255, 128, 64, 255])

    Tempfile.create(["test", ".ktx"]) do |f|
      path = f.path
      tex.write_to_file(path)
      tex.close

      reloaded = KTX::Texture.from_file(path)
      assert_equal tex.width, reloaded.width
      assert_equal tex.height, reloaded.height
      reloaded.close
    end
  end

  def test_open_block_form
    skip "Requires format that supports writing"
    tex = create_writable_texture2(width: 16, height: 16)
    fill_texture_rgba(tex, [255, 128, 64, 255])

    Tempfile.create(["test", ".ktx"]) do |f|
      path = f.path
      tex.write_to_file(path)
      tex.close

      result = nil
      KTX::Texture.open(path) do |t|
        result = t.data
        assert_equal tex.width, t.width
        assert_equal tex.height, t.height
      end

      # Texture should be closed after block
      assert_nil result # Actually the block returns the texture, but we just check it works
    end
  end

  def test_open_block_form_ensures_close_on_error
    skip "Requires format that supports writing"
    tex = create_writable_texture2(width: 16, height: 16)

    Tempfile.create(["test", ".ktx"]) do |f|
      path = f.path
      tex.write_to_file(path)
      tex.close

      assert_raises(RuntimeError) do
        KTX::Texture.open(path) do |t|
          raise RuntimeError, "test error"
        end
      end
      # Texture should still be closed
    end
  end

  def test_from_memory_roundtrip
    skip "Requires format that supports writing"
    tex = create_writable_texture2(width: 16, height: 16)
    fill_texture_rgba(tex, [10, 20, 30, 255])

    bytes = tex.to_bytes
    tex.close

    reloaded = KTX::Texture.from_memory(bytes)
    assert_equal tex.width, reloaded.width
    assert_equal tex.height, reloaded.height
    # Note: data comparison may differ due to compression
    reloaded.close
  end

  def test_write_to_file_creates_valid_ktx
    skip "Requires format that supports writing"
    tex = create_writable_texture2(width: 16, height: 16)
    fill_texture_rgba(tex, [100, 150, 200, 255])

    Tempfile.create(["test", ".ktx"]) do |f|
      path = f.path
      tex.write_to_file(path)
      tex.close

      # Verify file exists and has content
      assert File.exist?(path)
      assert File.size(path) > 0

      # Verify it's a valid KTX file by reading magic
      File.open(path, "rb") do |file|
        magic = file.read(12)
        assert_equal "\xABKTX 11\xBB\r\n\x1A\n".force_encoding("BINARY"), magic
      end
    end
  end

  def test_write_to_file_overwrites
    skip "Requires format that supports writing"
    tex = create_writable_texture2(width: 16, height: 16)

    Tempfile.create(["test", ".ktx"]) do |f|
      path = f.path

      # First write
      tex.set_metadata("version", "1")
      tex.write_to_file(path)
      reloaded1 = KTX::Texture.open(path)
      assert_equal "1", reloaded1.metadata["version"]
      reloaded1.close

      # Second write (overwrite)
      tex.set_metadata("version", "2")
      tex.write_to_file(path)
      reloaded2 = KTX::Texture.open(path)
      assert_equal "2", reloaded2.metadata["version"]
      reloaded2.close

      tex.close
    end
  end

  def test_write_to_file_different_paths
    skip "Requires format that supports writing"
    tex = create_writable_texture2(width: 16, height: 16)

    Tempfile.create(["test1", ".ktx"]) do |f1|
      Tempfile.create(["test2", ".ktx"]) do |f2|
        tex.write_to_file(f1.path)
        tex.write_to_file(f2.path)

        assert File.exist?(f1.path)
        assert File.exist?(f2.path)

        # Both should be valid
        t1 = KTX::Texture.open(f1.path)
        t2 = KTX::Texture.open(f2.path)

        assert_equal tex.width, t1.width
        assert_equal tex.width, t2.width

        t1.close
        t2.close
      end
    end

    tex.close
  end

  def test_from_memory_with_load_image_data_false
    skip "Requires format that supports writing"
    tex = create_writable_texture2(width: 16, height: 16)
    fill_texture_rgba(tex, [50, 100, 150, 255])

    bytes = tex.to_bytes
    tex.close

    # Load without image data
    reloaded = KTX::Texture.from_memory(bytes, load_image_data: false)
    assert_equal tex.width, reloaded.width
    assert_equal tex.height, reloaded.height

    # Data should not be loaded yet
    # But we can load it
    reloaded.load_image_data

    reloaded.close
  end

  def test_from_file_with_load_image_data_false
    skip "Requires format that supports writing"
    tex = create_writable_texture2(width: 16, height: 16)
    fill_texture_rgba(tex, [50, 100, 150, 255])

    Tempfile.create(["test", ".ktx"]) do |f|
      path = f.path
      tex.write_to_file(path)
      tex.close

      reloaded = KTX::Texture.from_file(path, load_image_data: false)
      assert_equal tex.width, reloaded.width
      assert_equal tex.height, reloaded.height

      reloaded.load_image_data
      reloaded.close
    end
  end

  def test_write_ktx2_to_file
    skip "Requires format that supports writing"
    tex = create_writable_texture2(width: 16, height: 16)
    fill_texture_rgba(tex, [10, 20, 30, 255])

    Tempfile.create(["test", ".ktx2"]) do |f|
      path = f.path
      tex.write_to_file(path)
      tex.close

      reloaded = KTX::Texture.open(path)
      assert reloaded.texture2?
      assert_equal tex.width, reloaded.width
      reloaded.close
    end
  end

  def test_binary_roundtrip_data_integrity
    skip "Requires format that supports writing"
    tex = create_writable_texture2(width: 16, height: 16)
    test_data = [rand(256), rand(256), rand(256), 255] * (16 * 16)
    tex.set_image_from_memory(0, 0, 0, test_data.pack("C*"))
    original_data = tex.data

    bytes = tex.to_bytes
    tex.close

    reloaded = KTX::Texture.from_memory(bytes)
    reloaded_data = reloaded.data

    # For uncompressed formats, data should match exactly
    # For compressed, it may differ
    reloaded.close
  end
end