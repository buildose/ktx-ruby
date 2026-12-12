require "rake/extensiontask"
require "bundler/gem_tasks"

spec = Gem::Specification.load("ktx.gemspec")

Rake::ExtensionTask.new("ktx_ext", spec) do |ext|
  ext.lib_dir = "lib/ktx"
  ext.ext_dir = "ext/ktx"
  ext.cross_compile = true
  ext.cross_platform = %w[
    x86_64-linux
    aarch64-linux
    x86_64-darwin
    arm64-darwin
    x64-mingw-ucrt
  ]
  ext.cross_compiling do |gem|
    # Don't ship vendored source in binary gems
    gem.files.reject! { |f| f.start_with?("vendor/") }
  end
end

task default: [:compile, :test]

require "rake/testtask"
Rake::TestTask.new(:test) do |t|
  t.libs << "test"
  t.libs << "lib"
  t.test_files = FileList["test/**/*_test.rb"]
  t.verbose = true
  t.warning = false
end

# Cross-compilation helper task
namespace :cross do
  desc "Build all platform gems using rake-compiler-dock"
  task :build do
    sh "bundle exec rake-compiler-dock --bundle 'bundle exec rake native gem'"
  end

  desc "Build and test a specific platform"
  task :platform, [:platform] do |t, args|
    platform = args[:platform] || "x86_64-linux"
    sh "bundle exec rake-compiler-dock --platform #{platform} --bundle 'bundle exec rake native gem test'"
  end
end

# Release helper
namespace :release do
  desc "Build all platform gems and prepare for release"
  task :prepare => ["cross:build"] do
    puts "All platform gems built in pkg/"
    puts "Run 'rake release:publish' to push to RubyGems"
  end

  desc "Publish all platform gems to RubyGems"
  task :publish do
    Dir["pkg/*.gem"].each do |gem|
      sh "gem push #{gem}"
    end
  end
end