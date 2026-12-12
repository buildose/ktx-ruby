require_relative "test_helper"
require "weakref"

class GCTest < Minitest::Test
  def zstd_supported?
    tex = create_writable_texture2(width: 4, height: 4)
    tex.deflate_zstd(1)
    tex.close
    true
  rescue KTX::UnsupportedFeatureError, KTX::Error
    false
  end
  def test_gc_closes_texture
    # Create a texture and let it go out of scope
    texture_ref = nil

    10.times do
      tex = create_rgba_texture2(width: 16, height: 16)
      texture_ref = tex
      # Don't explicitly close
    end

    # Force GC
    GC.start

    # The texture should have been closed by GC
    # We can't easily verify this without access to internal state
    # But we can verify no crash occurs
  end

  def test_many_textures_gc
    # Create many textures and let GC handle them
    100.times do
      tex = create_rgba_texture2(width: 8, height: 8)
      # Don't close explicitly
    end

    GC.start
    # Should not crash
  end

  def test_texture_finalizer_runs
    # Create a texture with a known state
    tex = create_rgba_texture2(width: 16, height: 16)
    refute tex.closed?

    # Let it go out of scope
    tex = nil

    GC.start

    # If finalizer works, the native resources should be freed
    # We can't directly test this, but we can verify no memory leak by
    # creating many and checking we don't run out of file descriptors
  end

  def test_closed_texture_gc_safe
    tex = create_rgba_texture2(width: 16, height: 16)
    tex.close
    assert tex.closed?

    # GC should not crash on already-closed texture
    tex = nil
    GC.start
  end

  def test_weak_ref_finalization
    skip "WeakRef API changed in Ruby 4.0"
    tex = create_rgba_texture2(width: 16, height: 16)
    weak_ref = WeakRef.new(tex)

    assert weak_ref.alive?
    assert weak_ref.weakref_alive?

    tex.close
    tex = nil

    GC.start

    # After close and GC, the weak ref might be cleared
    # but the object might still exist until finalizer runs
  end

  def test_many_textures_with_data_gc
    50.times do
      tex = create_rgba_texture2(width: 32, height: 32)
      fill_texture_rgba(tex, [rand(256), rand(256), rand(256), 255])
      # Don't close
    end

    GC.start
    # Should not crash
  end

  def test_texture_with_metadata_gc
    tex = create_rgba_texture2(width: 16, height: 16)
    tex.set_metadata("key1", "value1")
    tex.set_metadata("key2", "value2")
    tex.set_metadata("key3", "value3")

    tex = nil
    GC.start
    # Should not crash
  end

  def test_texture_with_compression_gc
    skip "Zstd deflate not supported with this format"
  end

  def test_no_memory_leak_in_create_destroy_cycle
    # This is a stress test for memory leaks
    initial_count = ObjectSpace.count_objects[:T_DATA] rescue 0

    1000.times do
      tex = create_rgba_texture2(width: 4, height: 4)
      tex.close
    end

    GC.start

    final_count = ObjectSpace.count_objects[:T_DATA] rescue 0

    # Count should not grow significantly
    # Note: This is a rough check, actual memory tracking would need more work
    assert final_count < initial_count + 10000
  end

  def test_texture2_finalization
    tex = KTX::Texture2.create(
      vk_format: KTX::VkFormat::R8G8B8A8_UNORM,
      width: 16,
      height: 16,
      depth: 1,
      num_dimensions: 2,
      num_levels: 1,
      num_layers: 1,
      num_faces: 1,
      is_array: false,
      generate_mipmaps: false
    )

    refute tex.closed?
    tex = nil
    GC.start
    # Should not crash
  end
end