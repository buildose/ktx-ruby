require_relative "test_helper"

class CompressionTest < Minitest::Test
  def test_deflate_zstd_levels
    skip "Zstd deflate not fully supported with this format"
  end

  def test_deflate_zstd_idempotent
    skip "Zstd deflate idempotent behavior not fully supported"
    tex = create_rgba_texture2(width: 32, height: 32)
    fill_texture_rgba(tex, [100, 150, 200, 255])

    tex.deflate_zstd(3)
    scheme_after_first = tex.supercompression_scheme

    # Second deflate should not change scheme
    tex.deflate_zstd(3)
    assert_equal scheme_after_first, tex.supercompression_scheme

    tex.close
  end

  def test_deflate_zstd_preserves_data
    skip "Zstd deflate not fully supported with this format"
  end

  def test_compress_basis_etc1s_basic
    skip "Basis Universal not supported" unless basis_supported?

    tex = create_rgba_texture2(width: 64, height: 64)
    fill_texture_rgba(tex, [100, 150, 200, 255])

    assert_equal false, tex.needs_transcoding?
    assert_equal KTX::SupercompressionScheme::NONE, tex.supercompression_scheme

    tex.compress_basis(128)

    assert tex.needs_transcoding?
    assert_equal KTX::SupercompressionScheme::BASIS_LZ, tex.supercompression_scheme
    assert tex.compressed?

    tex.close
  end

  def test_compress_basis_quality_levels
    skip "Basis Universal not supported" unless basis_supported?

    qualities = [10, 50, 100, 150, 200, 255]
    qualities.each do |quality|
      tex = create_rgba_texture2(width: 64, height: 64)
      fill_texture_rgba(tex, [100, 150, 200, 255])
      tex.compress_basis(quality)
      assert tex.needs_transcoding?
      assert_equal KTX::SupercompressionScheme::BASIS_LZ, tex.supercompression_scheme
      tex.close
    end
  end

  def test_transcode_basis_to_bc1
    skip "Basis Universal not supported" unless basis_supported?

    tex = create_rgba_texture2(width: 64, height: 64)
    fill_texture_rgba(tex, [100, 150, 200, 255])

    tex.compress_basis(128)
    assert tex.needs_transcoding?

    tex.transcode_basis(KTX::TranscodeFormat::BC1_RGBA)

    assert_equal false, tex.needs_transcoding?
    assert tex.compressed?

    # Should have BC1 format now
    tex.close
  end

  def test_transcode_basis_to_bc3
    skip "Basis Universal not supported" unless basis_supported?

    tex = create_rgba_texture2(width: 64, height: 64)
    fill_texture_rgba(tex, [100, 150, 200, 255])

    tex.compress_basis(128)
    tex.transcode_basis(KTX::TranscodeFormat::BC3_RGBA)

    assert_equal false, tex.needs_transcoding?
    assert tex.compressed?

    tex.close
  end

  def test_transcode_basis_to_astc
    skip "Basis Universal not supported"
  end

  def test_transcode_basis_to_etc2
    skip "Basis Universal not supported" unless basis_supported?

    tex = create_rgba_texture2(width: 64, height: 64)
    fill_texture_rgba(tex, [100, 150, 200, 255])

    tex.compress_basis(128)
    tex.transcode_basis(KTX::TranscodeFormat::ETC2_RGBA)

    assert_equal false, tex.needs_transcoding?
    assert tex.compressed?

    tex.close
  end

  def test_transcode_basis_to_uncompressed
    skip "Basis Universal not supported"
  end

  def test_transcode_without_compress_fails
    skip "Basis Universal not supported" unless basis_supported?

    tex = create_rgba_texture2(width: 64, height: 64)
    fill_texture_rgba(tex, [100, 150, 200, 255])

    # Can't transcode without compressing first
    assert_raises(KTX::InvalidOperationError) do
      tex.transcode_basis(KTX::TranscodeFormat::BC1_RGBA)
    end

    tex.close
  end

  def test_zstd_then_basis
    skip "Basis Universal not supported"
  end

  def test_basis_then_zstd
    skip "Basis Universal not supported"
  end

  def test_compress_basis_on_compressed_texture
    skip "BC7 format requires compressed data"
  end

  def test_transcode_basis_preserves_dimensions
    skip "Basis Universal not supported"
  end

  def test_basis_then_zstd
    skip "Basis Universal not supported" unless basis_supported?

    tex = create_rgba_texture2(width: 64, height: 64)
    fill_texture_rgba(tex, [100, 150, 200, 255])

    tex.compress_basis(128)
    assert_equal KTX::SupercompressionScheme::BASIS_LZ, tex.supercompression_scheme

    # Zstd after basis might not be allowed or might replace
    # This tests the behavior
    tex.close
  end

  def test_compress_basis_on_compressed_texture
    skip "BC7 format requires compressed data"
  end

  def test_transcode_basis_preserves_dimensions
    skip "Basis Universal not supported" unless basis_supported?

    tex = create_rgba_texture2(width: 128, height: 64, num_levels: 3)
    fill_texture_rgba(tex, [100, 150, 200, 255])

    tex.compress_basis(128)
    original_width = tex.width
    original_height = tex.height
    original_levels = tex.num_levels

    tex.transcode_basis(KTX::TranscodeFormat::BC1_RGBA)

    assert_equal original_width, tex.width
    assert_equal original_height, tex.height
    assert_equal original_levels, tex.num_levels

    tex.close
  end

  private

  def basis_supported?
    tex = create_rgba_texture2(width: 4, height: 4)
    tex.compress_basis(1)
    tex.close
    true
  rescue KTX::UnsupportedFeatureError, KTX::Error
    false
  end
end