require_relative "test_helper"

class ConstantsTest < Minitest::Test
  def test_vk_format_constants_exist
    # Test that common VkFormat constants are defined
    formats = [
      :UNDEFINED,
      :R8_UNORM,
      :R8G8B8A8_UNORM,
      :R8G8B8A8_SRGB,
      :B8G8R8A8_UNORM,
      :B8G8R8A8_SRGB,
      :R16_UNORM,
      :R16G16_UNORM,
      :R16G16B16A16_UNORM,
      :R16G16B16A16_SFLOAT,
      :R32_SFLOAT,
      :R32G32_SFLOAT,
      :R32G32B32A32_SFLOAT,
      :BC1_RGB_UNORM_BLOCK,
      :BC1_RGBA_UNORM_BLOCK,
      :BC3_UNORM_BLOCK,
      :BC7_UNORM_BLOCK,
      :BC7_SRGB_BLOCK,
      :ETC2_R8G8B8_UNORM_BLOCK,
      :ETC2_R8G8B8A8_UNORM_BLOCK,
      :EAC_R11_UNORM_BLOCK,
      :EAC_R11G11_UNORM_BLOCK,
      :ASTC_4x4_UNORM_BLOCK,
      :ASTC_8x8_UNORM_BLOCK,
    ]

    formats.each do |fmt|
      assert KTX::VkFormat.const_defined?(fmt), "VkFormat::#{fmt} should be defined"
      assert KTX::VkFormat.const_get(fmt).is_a?(Integer), "VkFormat::#{fmt} should be an Integer"
    end
  end

  def test_transcode_format_constants
    formats = [
      :ETC1_RGB,
      :ETC2_RGBA,
      :BC1_RGB,
      :BC1_RGBA,
      :BC3_RGBA,
      :ETC2_RGB,
      :ETC2_RGBA_A1,
      :BC4_R,
      :BC5_RG,
      :BC7_RGBA,
      :ASTC_4x4_RGBA,
      :ASTC_8x8_RGBA,
      :RGBA32,
      :RGBA8,
    ]

    formats.each do |fmt|
      assert KTX::TranscodeFormat.const_defined?(fmt), "TranscodeFormat::#{fmt} should be defined"
      assert KTX::TranscodeFormat.const_get(fmt).is_a?(Integer), "TranscodeFormat::#{fmt} should be an Integer"
    end
  end

  def test_supercompression_scheme_constants
    schemes = [
      :NONE,
      :BASIS_LZ,
      :ZSTD,
      :ZLIB,
      :UASTC_HDR_6x6_INTERMEDIATE,
    ]

    schemes.each do |scheme|
      assert KTX::SupercompressionScheme.const_defined?(scheme), "SupercompressionScheme::#{scheme} should be defined"
      assert KTX::SupercompressionScheme.const_get(scheme).is_a?(Integer), "SupercompressionScheme::#{scheme} should be an Integer"
    end
  end

  def test_class_id_constants
    assert_equal 1, KTX::ClassId::TEXTURE1
    assert_equal 2, KTX::ClassId::TEXTURE2
  end

  def test_error_classes_hierarchy
    assert KTX::FileOpenFailedError < KTX::Error
    assert KTX::FileUnexpectedEofError < KTX::Error
    assert KTX::InvalidOperationError < KTX::Error
    assert KTX::InvalidValueError < KTX::Error
    assert KTX::NotFoundError < KTX::Error
    assert KTX::OutOfMemoryError < KTX::Error
    assert KTX::TranscodeFailedError < KTX::Error
    assert KTX::UnknownFileFormatError < KTX::Error
    assert KTX::UnsupportedTextureTypeError < KTX::Error
    assert KTX::UnsupportedFeatureError < KTX::Error
  end

  def test_error_classes_are_standard_error
    errors = [
      KTX::FileOpenFailedError,
      KTX::FileUnexpectedEofError,
      KTX::InvalidOperationError,
      KTX::InvalidValueError,
      KTX::NotFoundError,
      KTX::OutOfMemoryError,
      KTX::TranscodeFailedError,
      KTX::UnknownFileFormatError,
      KTX::UnsupportedTextureTypeError,
      KTX::UnsupportedFeatureError,
    ]

    errors.each do |err_class|
      assert err_class < StandardError, "#{err_class} should inherit from StandardError"
    end
  end

  def test_standard_ktx_keys
    assert_equal "KTXanimData", KTX::Constants::KTX_ANIMDATA_KEY
    assert_equal "KTXorientation", KTX::Constants::KTX_ORIENTATION_KEY
    assert_equal "KTXswizzle", KTX::Constants::KTX_SWIZZLE_KEY
    assert_equal "KTXmapRange", KTX::Constants::KTX_MAP_RANGE_KEY
    assert_equal "KTXwriter", KTX::Constants::KTX_WRITER_KEY
    assert_equal "KTXwriterScParams", KTX::Constants::KTX_WRITER_SCPARAMS_KEY
  end

  def test_orientation_formats
    assert_equal "S=%c", KTX::Constants::KTX_ORIENTATION1_FMT
    assert_equal "S=%c,T=%c", KTX::Constants::KTX_ORIENTATION2_FMT
    assert_equal "S=%c,T=%c,R=%c", KTX::Constants::KTX_ORIENTATION3_FMT
  end

  def test_version_constant
    assert KTX.const_defined?(:VERSION)
    assert_match(/\d+\.\d+\.\d+/, KTX::VERSION)
  end

  def test_loaded_method
    assert KTX.respond_to?(:loaded?)
    assert KTX.loaded? # Should be true since we're running tests
  end

  def test_vk_format_compressed_formats
    # Test that compressed format aliases work
    assert_equal KTX::VkFormat::BC1_RGB_UNORM_BLOCK, KTX::VkFormat::COMPRESSED_RGB_S3TC_DXT1
    assert_equal KTX::VkFormat::BC1_RGBA_UNORM_BLOCK, KTX::VkFormat::COMPRESSED_RGBA_S3TC_DXT1
    assert_equal KTX::VkFormat::BC2_UNORM_BLOCK, KTX::VkFormat::COMPRESSED_RGBA_S3TC_DXT3
    assert_equal KTX::VkFormat::BC3_UNORM_BLOCK, KTX::VkFormat::COMPRESSED_RGBA_S3TC_DXT5
    assert_equal KTX::VkFormat::BC7_UNORM_BLOCK, KTX::VkFormat::COMPRESSED_RGBA_BPTC_UNORM
    assert_equal KTX::VkFormat::BC7_SRGB_BLOCK, KTX::VkFormat::COMPRESSED_SRGB_ALPHA_BPTC_UNORM
  end

  def test_vk_format_etc_eac_aliases
    assert_equal KTX::VkFormat::EAC_R11_UNORM_BLOCK, KTX::VkFormat::COMPRESSED_R11_EAC
    assert_equal KTX::VkFormat::EAC_R11_SNORM_BLOCK, KTX::VkFormat::COMPRESSED_SIGNED_R11_EAC
    assert_equal KTX::VkFormat::EAC_R11G11_UNORM_BLOCK, KTX::VkFormat::COMPRESSED_RG11_EAC
    assert_equal KTX::VkFormat::EAC_R11G11_SNORM_BLOCK, KTX::VkFormat::COMPRESSED_SIGNED_RG11_EAC
  end

  def test_vk_format_etc2_aliases
    assert_equal KTX::VkFormat::ETC2_R8G8B8_UNORM_BLOCK, KTX::VkFormat::COMPRESSED_RGB8_ETC2
    assert_equal KTX::VkFormat::ETC2_R8G8B8_SRGB_BLOCK, KTX::VkFormat::COMPRESSED_SRGB8_ETC2
    assert_equal KTX::VkFormat::ETC2_R8G8B8A1_UNORM_BLOCK, KTX::VkFormat::COMPRESSED_RGB8_PUNCHTHROUGH_ALPHA1_ETC2
    assert_equal KTX::VkFormat::ETC2_R8G8B8A8_UNORM_BLOCK, KTX::VkFormat::COMPRESSED_RGBA8_ETC2_EAC
  end

  def test_vk_format_bptc_aliases
    assert_equal KTX::VkFormat::BC6H_SFLOAT_BLOCK, KTX::VkFormat::COMPRESSED_RGB_BPTC_SIGNED_FLOAT
    assert_equal KTX::VkFormat::BC6H_UFLOAT_BLOCK, KTX::VkFormat::COMPRESSED_RGB_BPTC_UNSIGNED_FLOAT
  end
end