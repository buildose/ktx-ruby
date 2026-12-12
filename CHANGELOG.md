# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2026-12-12

### Added
- Initial release of `ktx` Ruby gem
- `KTX::Texture` base class for KTX v1 and v2 textures
- `KTX::Texture2` subclass with KTX2-specific features
- Memory-safe `TypedData` wrappers with automatic GC cleanup
- GVL-free operations for heavy I/O and compression
- Zero-copy image data access via `ktxTexture_GetData`
- Key-value metadata support with `metadata`, `set_metadata`, `delete_metadata`
- Image data manipulation: `image_offset`, `image_size`, `data`, `set_image_from_memory`, `load_image_data`
- File I/O: `from_file`, `from_memory`, `open` (block form), `write_to_file`, `to_bytes`
- Zstd supercompression: `deflate_zstd(level)`
- Basis Universal compression: `compress_basis(quality:)` with GVL release
- Basis transcoding: `transcode_basis(format, flags:)`
- Comprehensive error hierarchy mapping `KTX_error_code` to Ruby exceptions
- Constants for `VkFormat`, `TranscodeFormat`, `SupercompressionScheme`, `ClassId`
- Vendored KTX-Software source with CMake build
- Cross-platform binary gem support via rake-compiler-dock
- Full test suite (120 tests, 379 assertions)

### Supported Platforms (Binary Gems)
- x86_64-linux
- aarch64-linux
- x86_64-darwin (Intel macOS)
- arm64-darwin (Apple Silicon macOS)
- x64-mingw-ucrt (Windows x64)

### Known Limitations
- Mipmap generation not fully supported for uncompressed formats
- Cubemap/array/1D/3D textures require compressed formats
- File I/O with R8G8B8A8_UNORM requires compressed formats for writing
- Basis Universal features depend on build configuration