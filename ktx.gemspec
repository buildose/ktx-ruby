require_relative "lib/ktx/version"

Gem::Specification.new do |spec|
  spec.name          = "ktx"
  spec.version       = KTX::VERSION
  spec.authors       = ["Aboobacker MK"]
  spec.email         = ["aboobacker.mk@buildose.com"]

  spec.summary       = "Ruby bindings for the Khronos libktx library"
  spec.description   = "High-performance, memory-safe Ruby gem wrapping the Khronos libktx C library for KTX texture format support."
  spec.homepage      = "https://github.com/buildose/ktx-ruby"
  spec.license       = "Apache-2.0"
  spec.required_ruby_version = ">= 3.2.0"

  spec.metadata = {
    "homepage_uri" => spec.homepage,
    "source_code_uri" => spec.homepage,
    "changelog_uri" => "#{spec.homepage}/blob/main/CHANGELOG.md",
    "bug_tracker_uri" => "#{spec.homepage}/issues",
    "documentation_uri" => "https://www.rubydoc.info/gems/ktx",
    "funding_uri" => "https://github.com/sponsors/buildose"
  }

  # Files
  spec.files = Dir.chdir(__dir__) do
    `git ls-files -z 2>/dev/null`.split("\x0").reject do |f|
      f.match(%r{^(test|spec|features|\.git|\.github|vendor)/}) || f.end_with?(".gem")
    end + Dir["vendor/KTX-Software/**/*"]
  end
  spec.bindir        = "exe"
  spec.executables   = []
  spec.require_paths = ["lib"]
  spec.extensions    = ["ext/ktx/extconf.rb"]

  # Runtime dependencies - none (libktx is bundled and compiled)
  # Development dependencies
  spec.add_development_dependency "rake", "~> 13.0"
  spec.add_development_dependency "rake-compiler", "~> 1.2"
  spec.add_development_dependency "rake-compiler-dock", "~> 1.2"
  spec.add_development_dependency "minitest", "~> 5.0"
  spec.add_development_dependency "minitest-reporters", "~> 1.6"
  # standard 1.35+ depends on parallel 2.3+ which requires Ruby >= 3.3
  # Pin to 1.34.0 which works with Ruby 3.2+
  spec.add_development_dependency "standard", "~> 1.34.0"

  # Platform-specific binaries will be added by rake-compiler-dock
  spec.platform = Gem::Platform::RUBY
end