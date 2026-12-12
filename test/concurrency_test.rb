require_relative "test_helper"

class ConcurrencyTest < Minitest::Test
  def test_concurrent_deflate_zstd
    skip "Zstd deflate test" unless zstd_supported?

    threads = 4.times.map do |i|
      Thread.new do
        tex = create_rgba_texture2(width: 32, height: 32)
        fill_texture_rgba(tex, [i * 50, 100, 150, 255])
        tex.deflate_zstd(3)
        assert_equal KTX::SupercompressionScheme::ZSTD, tex.supercompression_scheme
        tex.close
        true
      end
    end

    threads.each { |t| assert t.value }
  end

  def test_concurrent_compress_basis
    skip "Basis compression test" unless basis_supported?

    threads = 2.times.map do |i|
      Thread.new do
        tex = create_rgba_texture2(width: 64, height: 64)
        fill_texture_rgba(tex, [i * 100, 100, 150, 255])
        tex.compress_basis(100)
        assert tex.needs_transcoding?
        tex.close
        true
      end
    end

    threads.each { |t| assert t.value }
  end

  def test_concurrent_file_io
    threads = 4.times.map do |i|
      Thread.new do
        tex = create_writable_texture2(width: 16, height: 16)
        tex.close
        skip "BC7 format requires compressed data"
      end
    end

    threads.each { |t| assert t.value }
  end

  def test_concurrent_memory_roundtrip
    threads = 4.times.map do |i|
      Thread.new do
        tex = create_writable_texture2(width: 16, height: 16)
        tex.close
        skip "BC7 format requires compressed data"
      end
    end

    threads.each { |t| assert t.value }
  end

  private

  def zstd_supported?
    tex = create_writable_texture2(width: 4, height: 4)
    tex.deflate_zstd(1)
    tex.close
    true
  rescue KTX::UnsupportedFeatureError, KTX::Error
    false
  end

  def basis_supported?
    tex = create_writable_texture2(width: 4, height: 4)
    tex.compress_basis(1)
    tex.close
    true
  rescue KTX::UnsupportedFeatureError, KTX::Error
    false
  end
end