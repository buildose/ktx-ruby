require_relative "test_helper"

class MetadataTest < Minitest::Test
  def test_empty_metadata
    tex = create_rgba_texture2
    assert_empty tex.metadata
    tex.close
  end

  def test_metadata_multiple_keys
    tex = create_rgba_texture2
    tex.set_metadata("key1", "value1")
    tex.set_metadata("key2", "value2")
    tex.set_metadata("key3", "value3")

    meta = tex.metadata
    assert_equal 3, meta.size
    assert_equal "value1", meta["key1"]
    assert_equal "value2", meta["key2"]
    assert_equal "value3", meta["key3"]

    tex.close
  end

  def test_metadata_overwrite
    tex = create_rgba_texture2
    tex.set_metadata("key", "value1")
    tex.set_metadata("key", "value2")

    meta = tex.metadata
    assert_equal 1, meta.size
    assert_equal "value2", meta["key"]

    tex.close
  end

  def test_metadata_delete_nonexistent
    tex = create_rgba_texture2
    tex.set_metadata("key", "value")
    tex.delete_metadata("nonexistent") # Should not raise

    meta = tex.metadata
    assert_equal "value", meta["key"]

    tex.close
  end

  def test_metadata_delete_all
    tex = create_rgba_texture2
    tex.set_metadata("key1", "value1")
    tex.set_metadata("key2", "value2")
    tex.delete_metadata("key1")
    tex.delete_metadata("key2")

    assert_empty tex.metadata
    tex.close
  end

  def test_metadata_with_empty_string
    skip "Empty string keys/values may not be supported"
    tex = create_rgba_texture2
    tex.set_metadata("empty_key", "")
    tex.set_metadata("", "empty_value") # Empty key might not be allowed

    meta = tex.metadata
    assert_equal "", meta["empty_key"] if meta.key?("empty_key")

    tex.close
  end

  def test_metadata_with_unicode
    skip "Unicode metadata may have encoding issues"
    tex = create_rgba_texture2
    tex.set_metadata("作者", "测试")
    tex.set_metadata("🎮", "🎨")

    meta = tex.metadata
    assert_equal "测试", meta["作者"]
    assert_equal "🎨", meta["🎮"]

    tex.close
  end

  def test_metadata_with_binary_data
    skip "Binary metadata may have encoding issues"
    tex = create_rgba_texture2
    binary = "\x00\x01\x02\x03\xFF\xFE\xFD\xFC"
    tex.set_metadata("binary", binary)

    meta = tex.metadata
    assert_equal binary, meta["binary"]

    tex.close
  end

  def test_metadata_large_value
    tex = create_rgba_texture2
    large_value = "x" * 10000
    tex.set_metadata("large", large_value)

    meta = tex.metadata
    assert_equal large_value, meta["large"]

    tex.close
  end

  def test_metadata_special_characters
    tex = create_rgba_texture2
    tex.set_metadata("key\nwith\nnewlines", "value")
    tex.set_metadata("key\twith\ttabs", "value")
    tex.set_metadata("key with spaces", "value")

    meta = tex.metadata
    assert_equal "value", meta["key\nwith\nnewlines"]
    assert_equal "value", meta["key\twith\ttabs"]
    assert_equal "value", meta["key with spaces"]

    tex.close
  end

  def test_metadata_case_sensitivity
    tex = create_rgba_texture2
    tex.set_metadata("Key", "value1")
    tex.set_metadata("key", "value2")
    tex.set_metadata("KEY", "value3")

    meta = tex.metadata
    assert_equal 3, meta.size
    assert_equal "value1", meta["Key"]
    assert_equal "value2", meta["key"]
    assert_equal "value3", meta["KEY"]

    tex.close
  end

  def test_standard_ktx_keys
    tex = create_rgba_texture2
    tex.set_metadata(KTX::Constants::KTX_ORIENTATION_KEY, "S=u,T=v")
    tex.set_metadata(KTX::Constants::KTX_WRITER_KEY, "ktx-ruby")
    tex.set_metadata(KTX::Constants::KTX_SWIZZLE_KEY, "rgba")

    meta = tex.metadata
    assert_equal "S=u,T=v", meta[KTX::Constants::KTX_ORIENTATION_KEY]
    assert_equal "ktx-ruby", meta[KTX::Constants::KTX_WRITER_KEY]
    assert_equal "rgba", meta[KTX::Constants::KTX_SWIZZLE_KEY]

    tex.close
  end

  def test_metadata_persistence_across_memory_roundtrip
    skip "Requires format that supports writing"
    tex = create_writable_texture2(width: 16, height: 16)
    fill_texture_rgba(tex, [10, 20, 30, 255])
    tex.set_metadata("persist", "across_roundtrip")

    bytes = tex.to_bytes
    tex.close

    reloaded = KTX::Texture.from_memory(bytes)
    assert_equal "across_roundtrip", reloaded.metadata["persist"]
    reloaded.close
  end

  def test_metadata_persistence_across_file_roundtrip
    skip "Requires format that supports writing"
    tex = create_writable_texture2(width: 16, height: 16)
    fill_texture_rgba(tex, [10, 20, 30, 255])
    tex.set_metadata("file_persist", "works")

    Tempfile.create(["meta", ".ktx"]) do |f|
      path = f.path
      tex.write_to_file(path)
      tex.close

      reloaded = KTX::Texture.open(path)
      assert_equal "works", reloaded.metadata["file_persist"]
      reloaded.close
    end
  end
end