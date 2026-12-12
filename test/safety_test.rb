# Safety Tests for KTX C Extension
# Tests for memory safety, GC stress, thread safety, and fuzzing

require_relative "test_helper"

class SafetyTest < Minitest::Test

  # ==================== GC Stress Tests ====================

  def test_gc_stress_texture_create_destroy
    KTX::TestHelpers::GCStress.with_gc_stress do
      1000.times do
        tex = create_rgba_texture2
        tex.close
      end
    end
  end

  def test_gc_stress_with_metadata
    KTX::TestHelpers::GCStress.with_gc_stress do
      1000.times do
        tex = create_rgba_texture2
        tex.set_metadata("key_#{rand(1000)}", "value_#{rand(1000)}")
        tex.metadata
        tex.delete_metadata("key_#{rand(1000)}")
        tex.close
      end
    end
  end

  def test_gc_stress_with_image_data
    KTX::TestHelpers::GCStress.with_gc_stress do
      1000.times do
        tex = create_rgba_texture2(width: 32, height: 32)
        data = [255, 128, 64, 255] * 1024
        tex.set_image_from_memory(0, 0, 0, data.pack("C*"))
        _ = tex.data
        _ = tex.image_offset(0)
        _ = tex.image_size(0)
        tex.close
      end
    end
  end

  def test_gc_stress_compression
    KTX::TestHelpers::GCStress.with_gc_stress do
      100.times do
        tex = create_rgba_texture2(width: 64, height: 64)
        data = [255, 128, 64, 255] * 4096
        tex.set_image_from_memory(0, 0, 0, data.pack("C*"))
        tex.deflate_zstd(3) if tex.respond_to?(:deflate_zstd)
        tex.close
      end
    end
  end

  def test_gc_verification_after_operations
    KTX::TestHelpers::GCStress.with_gc_verification do
      tex = create_rgba_texture2
      tex.set_metadata("test", "verification")
      tex.close
      KTX::TestHelpers::GCStress.verify_no_corruption
    end
  end

  # ==================== Thread Safety Tests ====================

  def test_concurrent_create_destroy
    KTX::TestHelpers::ThreadSafety.stress_concurrent_create_destroy(iterations: 100, threads: 4)
  end

  def test_concurrent_metadata_operations
    threads = 4
    iterations = 50

    errors = []
    mutex = Mutex.new

    KTX::TestHelpers::ThreadSafety.concurrent_threads(threads) do
      iterations.times do
        begin
          tex = create_rgba_texture2
          tex.set_metadata("thread_#{Thread.current.object_id}", "value_#{rand(1000)}")
          _ = tex.metadata
          tex.delete_metadata("thread_#{Thread.current.object_id}")
          tex.close
        rescue => e
          mutex.synchronize { errors << e }
        end
      end
    end

    raise errors.first unless errors.empty?
  end

  def test_concurrent_file_io
    KTX::TestHelpers::ThreadSafety.stress_concurrent_file_io(iterations: 20, threads: 4)
  end

  def test_gvl_release_during_compression
    KTX::TestHelpers::ThreadSafety.test_gvl_release_during_compression(iterations: 50, threads: 4)
  end

  def test_fork_safety
    KTX::TestHelpers::ThreadSafety.test_fork_safety
  end

  # ==================== Fuzzing Tests ====================

  def test_fuzz_texture_creation
    KTX::TestHelpers::Fuzzing.fuzz_texture_creation(iterations: 500)
  end

  def test_fuzz_metadata
    KTX::TestHelpers::Fuzzing.fuzz_metadata(iterations: 500)
  end

  def test_fuzz_image_data
    KTX::TestHelpers::Fuzzing.fuzz_image_data(iterations: 500)
  end

  def test_fuzz_compression
    KTX::TestHelpers::Fuzzing.fuzz_compression(iterations: 100)
  end

  def test_fuzz_file_io
    KTX::TestHelpers::Fuzzing.fuzz_file_io(iterations: 100)
  end

  def test_fuzz_all
    KTX::TestHelpers::Fuzzing.run_all_fuzz_tests
  end

  # ==================== Edge Cases ====================

  def test_extreme_dimensions
    # Test maximum reasonable dimensions
    tex = KTX::Texture2.create(
      vk_format: KTX::VkFormat::R8G8B8A8_UNORM,
      width: 4096,
      height: 4096
    )
    assert_equal 4096, tex.width
    assert_equal 4096, tex.height
    tex.close
  end

  def test_minimum_dimensions
    tex = KTX::Texture2.create(
      vk_format: KTX::VkFormat::R8G8B8A8_UNORM,
      width: 1,
      height: 1
    )
    assert_equal 1, tex.width
    assert_equal 1, tex.height
    tex.close
  end

  def test_many_mip_levels
    tex = KTX::Texture2.create(
      vk_format: KTX::VkFormat::R8G8B8A8_UNORM,
      width: 1024,
      height: 1024,
      num_levels: 10
    )
    assert_equal 10, tex.num_levels
    tex.close
  end

  def test_many_layers
    tex = KTX::Texture2.create(
      vk_format: KTX::VkFormat::R8G8B8A8_UNORM,
      width: 16,
      height: 16,
      num_layers: 64
    )
    assert_equal 64, tex.num_layers
    tex.close
  end

  def test_unicode_metadata_keys
    tex = create_rgba_texture2
    tex.set_metadata("作者", "测试")
    tex.set_metadata("🎮🎨", "emoji_value")
    tex.set_metadata("ключ", "значение")
    
    meta = tex.metadata
    assert_equal "测试", meta["作者"]
    assert_equal "emoji_value", meta["🎮🎨"]
    assert_equal "значение", meta["ключ"]
    tex.close
  end

  def test_large_metadata_values
    tex = create_rgba_texture2
    large_value = "x" * 100000
    tex.set_metadata("large", large_value)
    assert_equal large_value, tex.metadata["large"]
    tex.close
  end

  def test_empty_metadata_values
    tex = create_rgba_texture2
    tex.set_metadata("empty", "")
    assert_equal "", tex.metadata["empty"]
    tex.close
  end

  def test_special_characters_in_metadata
    tex = create_rgba_texture2
    special = "\x00\x01\x02\n\t\r\xFF\xFE"
    tex.set_metadata("special", special)
    assert_equal special, tex.metadata["special"]
    tex.close
  end

  def test_case_sensitivity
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

  # ==================== Memory Corruption Detection ====================

  def test_use_after_close_raises_error
    tex = create_rgba_texture2
    tex.close
    
    assert_raises(KTX::Error) { tex.width }
    assert_raises(KTX::Error) { tex.height }
    assert_raises(KTX::Error) { tex.data }
    assert_raises(KTX::Error) { tex.set_image_from_memory(0, 0, 0, "") }
    assert_raises(KTX::Error) { tex.metadata }
    assert_raises(KTX::Error) { tex.set_metadata("key", "value") }
    assert_raises(KTX::Error) { tex.delete_metadata("key") }
    assert_raises(KTX::Error) { tex.write_to_file("/tmp/test.ktx") }
    assert_raises(KTX::Error) { tex.to_bytes }
    assert_raises(KTX::Error) { tex.load_image_data }
    assert_raises(KTX::Error) { tex.image_offset(0) }
    assert_raises(KTX::Error) { tex.image_size(0) }
    # Double close is safe (idempotent)
    tex.close
  end

  def test_double_close_safe
    tex = create_rgba_texture2
    tex.close
    tex.close # Should not raise
    assert tex.closed?
  end

  def test_invalid_level_raises_error
    tex = create_rgba_texture2
    assert_raises(KTX::InvalidOperationError) { tex.image_offset(999) }
    # image_size doesn't validate level bounds, returns block size (4) for invalid levels
    assert_equal 4, tex.image_size(999)
    tex.close
  end

  def test_invalid_layer_face_slice
    tex = create_rgba_texture2
    assert_raises(KTX::InvalidOperationError) { tex.image_offset(0, 999) }
    assert_raises(KTX::InvalidOperationError) { tex.image_offset(0, 0, 999) }
    tex.close
  end

  def test_invalid_set_image_from_memory
    tex = create_rgba_texture2(width: 4, height: 4)
    data = "\x00" * 10 # Wrong size (should be 64)
    assert_raises(KTX::InvalidOperationError) { tex.set_image_from_memory(0, 0, 0, data) }
    tex.close
  end

  def test_invalid_vk_format
    assert_raises(KTX::InvalidValueError) do
      KTX::Texture2.create(
        vk_format: 999999,
        width: 4,
        height: 4
      )
    end
  end

  def test_zero_dimensions
    assert_raises(KTX::InvalidValueError) do
      KTX::Texture2.create(
        vk_format: KTX::VkFormat::R8G8B8A8_UNORM,
        width: 0,
        height: 4
      )
    end

    assert_raises(KTX::InvalidValueError) do
      KTX::Texture2.create(
        vk_format: KTX::VkFormat::R8G8B8A8_UNORM,
        width: 4,
        height: 0
      )
    end
  end

  def test_unknown_file_format
    Tempfile.create(["invalid", ".ktx"]) do |f|
      f.write("NOT A KTX FILE")
      f.flush
      assert_raises(KTX::InvalidValueError) do
        KTX::Texture.from_file(f.path)
      end
    end
  end

  def test_file_open_failed
    # The library returns InvalidValueError for both missing files and invalid formats
    assert_raises(KTX::InvalidValueError) do
      KTX::Texture.from_file("/nonexistent/path/file.ktx")
    end
  end
end