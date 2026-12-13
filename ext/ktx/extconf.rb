require "mkmf"
require "fileutils"

# Check for pre-compiled binary (installed by binary gem)
dlext = RbConfig::CONFIG["DLEXT"]
binary_name = "ktx_ext.#{dlext}"
binary_path = File.expand_path("../../../lib/ktx/#{binary_name}", __dir__)

# Skip CMake build if pre-compiled binary exists (binary gem install)
# and not forced to build from source
if File.exist?(binary_path) && !ENV["KTX_FORCE_BUILD"] && !arg_config("--use-system-libraries")
  puts "Using pre-compiled binary: #{binary_path}"
  $INCFLAGS << " -I#{File.expand_path("../../../include", binary_path)}" if File.directory?(File.expand_path("../../../include", binary_path))
  create_makefile("ktx/ktx_ext")
  exit
end

# Allow opting into a pre-installed system libktx
if arg_config("--use-system-libraries") || ENV["KTX_USE_SYSTEM_LIBRARIES"]
  pkg_config("ktx")
  abort("libktx not found on system. Install via package manager or build without --use-system-libraries") unless have_header("ktx.h") && have_library("ktx", "ktxTexture_CreateFromNamedFile")
else
  # Build vendored KTX-Software statically via CMake
  cmake = find_executable("cmake") or abort("cmake is required to build bundled libktx. Install cmake or use --use-system-libraries")

  # __dir__ is the actual source directory (evaluated at parse time)
  # From ext/ktx/, vendor is ../../vendor/KTX-Software
  vendor_dir = File.expand_path("../../vendor/KTX-Software", __dir__)
  build_dir  = File.expand_path("build_libktx", Dir.pwd)
  install_dir = File.expand_path("install_libktx", Dir.pwd)

  FileUtils.mkdir_p(build_dir)

  cmake_args = [
    "-S", vendor_dir,
    "-B", build_dir,
    "-DCMAKE_BUILD_TYPE=Release",
    "-DCMAKE_INSTALL_PREFIX=#{install_dir}",
    "-DCMAKE_INSTALL_LIBDIR=lib",
    "-DBUILD_SHARED_LIBS=OFF",
    "-DCMAKE_POSITION_INDEPENDENT_CODE=ON",
    "-DKTX_FEATURE_STATIC_LIBRARY=ON",
    "-DKTX_FEATURE_TESTS=OFF",
    "-DKTX_FEATURE_TOOLS=OFF",
    "-DKTX_FEATURE_LOADTEST_APPS=OFF",
    "-DKTX_FEATURE_DOC=OFF",
    "-DKTX_FEATURE_GL_UPLOAD=OFF",
    "-DKTX_FEATURE_VK_UPLOAD=OFF",
    "-DBASISU_SUPPORT_SSE=OFF"
  ]

  system(cmake, *cmake_args) or abort("CMake configuration for libktx failed")
  system(cmake, "--build", build_dir, "--config", "Release", "--parallel") or abort("libktx build failed")
  system(cmake, "--install", build_dir, "--config", "Release") or abort("libktx install failed")

  $INCFLAGS << " -I#{install_dir}/include"
  $LDFLAGS  << " -L#{install_dir}/lib"

  # Link static libktx and C++ runtime required by BasisU/ASTC
  Dir.glob("#{install_dir}/lib/*.a").each do |lib|
    $LOCAL_LIBS << " #{lib}"
  end
  have_library("stdc++") || have_library("c++")
end

# Sanitizer flags (enabled via KTX_SANITIZE=1 env var)
if ENV["KTX_SANITIZE"]
  $CFLAGS << " -O1 -g -fsanitize=address,undefined -fno-omit-frame-pointer"
  $LDFLAGS << " -fsanitize=address,undefined"
  $CFLAGS << " -fno-optimize-sibling-calls"
end

$CFLAGS << " -Wall -Wextra -Wno-unused-parameter"

# Add all C source files in ext/ktx/
$srcs = Dir.glob(File.join(__dir__, "*.c")).map { |f| File.basename(f) }

create_makefile("ktx/ktx_ext")