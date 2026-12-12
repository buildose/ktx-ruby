# ktx

[![Gem Version](https://badge.fury.io/rb/ktx.svg)](https://badge.fury.io/rb/ktx)
[![Build Status](https://github.com/khronosgroup/ktx-ruby/workflows/CI/badge.svg)](https://github.com/khronosgroup/ktx-ruby/actions)
[![License](https://img.shields.io/badge/license-Apache--2.0-blue.svg)](LICENSE.md)

Ruby bindings for the [Khronos libktx](https://github.com/KhronosGroup/KTX-Software) library, providing high-performance, memory-safe access to the KTX texture format.

## Features

- **Full KTX v1/v2 support** - Read, write, and manipulate KTX texture files
- **Memory-safe** - Automatic GC cleanup via Ruby's `TypedData` API
- **High-performance** - GVL-free I/O and compression for concurrent processing
- **Zero-copy** - Direct access to native texture data buffers
- **KTX2 features** - Zstd supercompression, Basis Universal compression/transcoding
- **Metadata** - Full key-value metadata support
- **Pre-compiled binaries** - Zero-dependency installs on major platforms
- **Zero runtime dependencies** - libktx is statically linked

## Installation

```bash
gem install ktx
```

### Pre-compiled Binaries

Pre-compiled native extensions are available for:

| Platform | Ruby Versions |
|----------|---------------|
| x86_64-linux | 3.2+ |
| aarch64-linux | 3.2+ |
| x86_64-darwin | 3.2+ |
| arm64-darwin | 3.2+ |
| x64-mingw-ucrt | 3.2+ |

On other platforms, the gem will compile from source (requires CMake and C++ compiler).

### From Source

```bash
# Requires: CMake, C++ compiler, zstd development headers
gem install ktx -- --use-system-libraries
# or
bundle config build.ktx --use-system-libraries
```

## Quick Start

```ruby
require 'ktx'

# Create a new KTX2 texture
tex = KTX::Texture2.create(
  vk_format: KTX::VkFormat::R8G8B8A8_UNORM,
  width: 1024,
  height: 1024,
  generate_mipmaps: true
)

# Load pixel data from ruby-vips
image = Vips::Image.new_from_file("albedo.png")
rgba = image.write_to_memory(".raw") # RGBA uchar
tex.set_image_from_memory(0, 0, 0, rgba)

# Compress with Basis Universal (UASTC, off GVL)
tex.compress_basis(quality: 255)

# Serialize for ActiveStorage
blob = ActiveStorage::Blob.create_and_upload!(
  io: StringIO.new(tex.to_bytes),
  filename: "albedo.ktx2",
  content_type: "image/ktx2"
)

tex.close
```

## API Overview

### KTX::Texture (Base Class)

```ruby
# Load from file
tex = KTX::Texture.from_file("texture.ktx2")
tex = KTX::Texture.from_file("texture.ktx2", load_image_data: false)

# Load from memory
tex = KTX::Texture.from_memory(binary_data)

# Block form (auto-closes)
KTX::Texture.open("texture.ktx2") do |tex|
  # work with texture
end

# Metadata
tex.metadata           # => Hash
tex.set_metadata(key, value)
tex.delete_metadata(key)

# Properties
tex.width, tex.height, tex.depth
tex.num_levels, tex.num_layers, tex.num_faces
tex.compressed?, tex.array?, tex.cubemap?
tex.vk_format          # Texture2 only

# Image data
tex.image_offset(level, layer: 0, face: 0)
tex.image_size(level)
tex.data               # binary String copy
tex.set_image_from_memory(level, layer, face, bytes)
tex.load_image_data    # for lazy-loaded textures

# File I/O
tex.write_to_file("output.ktx2")
bytes = tex.to_bytes   # KTX2 binary String

# Lifecycle
tex.close
tex.closed?
```

### KTX::Texture2 (KTX2 Features)

```ruby
# Create new texture
tex = KTX::Texture2.create(
  vk_format: KTX::VkFormat::R8G8B8A8_UNORM,
  width: 1024,
  height: 1024,
  depth: 1,
  num_dimensions: 2,
  num_levels: 1,
  num_layers: 1,
  num_faces: 1,
  is_array: false,
  generate_mipmaps: false
)

# Compression
tex.deflate_zstd(3)              # Zstd supercompression
tex.compress_basis(quality: 128) # Basis Universal ETC1S
tex.compress_basis(uastc: true, quality: 255) # Basis Universal UASTC

# Transcoding
tex.transcode_basis(KTX::TranscodeFormat::BC1_RGBA)
tex.transcode_basis(KTX::TranscodeFormat::ASTC_4x4_RGBA)

# Properties
tex.supercompression_scheme  # ZSTD, BASIS_LZ, etc.
tex.needs_transcoding?
tex.num_components
tex.component_size
```

### Error Handling

```ruby
begin
  tex = KTX::Texture.from_file("bad.ktx")
rescue KTX::FileOpenFailedError
  # file not found
rescue KTX::UnknownFileFormatError
  # not a KTX file
rescue KTX::InvalidValueError => e
  # invalid parameter
rescue KTX::TranscodeFailedError
  # transcoding failed
rescue KTX::Error => e
  # any KTX error
end
```

## Constants

```ruby
KTX::VkFormat           # Common Vulkan formats (R8G8B8A8_UNORM, BC7_UNORM_BLOCK, etc.)
KTX::TranscodeFormat    # Basis target formats (BC1_RGBA, ASTC_4x4_RGBA, etc.)
KTX::SupercompressionScheme # NONE, BASIS_LZ, ZSTD, ZLIB, UASTC_HDR_6x6_INTERMEDIATE
KTX::ClassId            # TEXTURE1, TEXTURE2
```

## Integration with VisualCatalog

```ruby
# In TexturePipelineService
def process_texture_ktx2(blob, map_type)
  image = Vips::Image.new_from_buffer(blob.download, "")
  
  # Ensure 4-channel RGBA uchar
  rgba = image.bands == 3 ? image.bandjoin(255) : image
  rgba = rgba.cast("uchar")
  pixels = rgba.write_to_memory(".raw")
  
  format = case map_type
  when :albedo      then KTX::VkFormat::R8G8B8A8_SRGB
  when :normal      then KTX::VkFormat::R8G8B8A8_UNORM
  when :roughness, :metalness then KTX::VkFormat::R8_UNORM
  end
  
  tex = KTX::Texture2.create(
    vk_format: format,
    width: image.width,
    height: image.height,
    generate_mipmaps: true
  )
  
  tex.set_image_from_memory(0, 0, 0, pixels)
  tex.compress_basis(uastc: true, quality: 255)
  
  ktx2_bytes = tex.to_bytes
  tex.close
  
  ktx2_bytes
end
```

## Building from Source

```bash
# Clone with submodules
git clone --recursive https://github.com/khronosgroup/ktx-ruby.git
cd ktx-ruby

# Install dependencies
bundle install

# Build
bundle exec rake compile

# Test
bundle exec rake test
```

### Requirements

- Ruby 3.2+
- CMake 3.15+
- C++17 compiler
- zstd development headers (`libzstd-dev` / `zstd-devel` / `brew install zstd`)

## Cross-Compilation (Binary Gems)

```bash
# Build all platform gems
bundle exec rake cross:build

# Build specific platform
bundle exec rake cross:platform[x86_64-linux]
bundle exec rake cross:platform[arm64-darwin]
```

Uses `rake-compiler-dock` with Docker images for cross-compilation.

## Architecture

```
ktx/
├── ext/ktx/              # C extension
│   ├── extconf.rb        # Build configuration (CMake + binary gem detection)
│   ├── ktx_ext.h         # Shared declarations
│   ├── ktx_ext.c         # Module init, class definitions
│   ├── errors.c          # Error code → Ruby exception mapping
│   ├── texture.c         # KTX::Texture implementation
│   └── texture2.c        # KTX::Texture2 implementation
├── lib/ktx/
│   ├── ktx.rb            # Entry point, loads C extension
│   ├── version.rb
│   ├── errors.rb         # Ruby exception hierarchy
│   ├── constants.rb      # VkFormat, TranscodeFormat, etc.
│   ├── texture.rb        # Ruby wrappers for Texture
│   └── texture2.rb       # Ruby wrappers for Texture2
├── test/                 # Minitest test suite
└── vendor/KTX-Software/  # Vendored KTX-Software source
```

## Thread Safety

All heavy operations release the GVL:
- File I/O: `from_file`, `from_memory`, `write_to_file`, `to_bytes`
- Compression: `deflate_zstd`, `compress_basis`, `transcode_basis`
- Image loading: `load_image_data`

Multiple threads can safely call these methods concurrently.

## License

Apache-2.0 - See [LICENSE.md](LICENSE.md) and [NOTICE.md](NOTICE.md).

## Contributing

1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure all tests pass: `bundle exec rake test`
5. Submit a pull request

## Credits

Built on [Khronos KTX-Software](https://github.com/KhronosGroup/KTX-Software) - Apache 2.0 licensed.