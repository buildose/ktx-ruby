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

# Safety test tasks (use namespace for colon-style task names)
namespace :test do
  Rake::TestTask.new(:safety) do |t|
    t.libs << "test"
    t.libs << "lib"
    t.test_files = FileList["test/safety_test.rb"]
    t.verbose = true
    t.warning = false
  end

  Rake::TestTask.new(:gc_stress) do |t|
    t.libs << "test"
    t.libs << "lib"
    t.test_files = FileList["test/safety_test.rb"]
    t.verbose = true
    t.warning = false
    t.options = "-n /gc_stress|gc_verification/"
  end

  Rake::TestTask.new(:thread_safety) do |t|
    t.libs << "test"
    t.libs << "lib"
    t.test_files = FileList["test/safety_test.rb"]
    t.verbose = true
    t.warning = false
    t.options = "-n /concurrent|gvl|fork/"
  end

  Rake::TestTask.new(:fuzzing) do |t|
    t.libs << "test"
    t.libs << "lib"
    t.test_files = FileList["test/safety_test.rb"]
    t.verbose = true
    t.warning = false
    t.options = "-n /fuzz/"
  end

  Rake::TestTask.new(:edge_cases) do |t|
    t.libs << "test"
    t.libs << "lib"
    t.test_files = FileList["test/safety_test.rb"]
    t.verbose = true
    t.warning = false
    t.options = "-n /extreme|minimum|many_|unicode|large|empty|special|case_|standard|memory_corruption|use_after|double_|invalid|unknown|file_open|zero|error/"
  end

  # GC Stress test
  desc "Run tests with GC stress mode (GC on every allocation)"
  task :gc_stress_mode do
    ENV["KTX_GC_STRESS"] = "1"
    Rake::Task["test"].invoke
  end
end

# Sanitizer build task
desc "Build with AddressSanitizer and UndefinedBehaviorSanitizer"
task :sanitize do
  ENV["KTX_SANITIZE"] = "1"
  Rake::Task["compile"].invoke
end

desc "Run tests with AddressSanitizer"
task "test:asan" => [:sanitize, :test]

# GC Stress test
desc "Run tests with GC stress mode (GC on every allocation)"
task "test:gc_stress_mode" do
  ENV["KTX_GC_STRESS"] = "1"
  Rake::Task["test"].invoke
end

# Valgrind test (requires ruby_memcheck gem)
namespace :valgrind do
  desc "Run tests under Valgrind with ruby_memcheck (Linux only)"
  task :test do
    unless system("which valgrind > /dev/null 2>&1")
      abort "Valgrind not found. Install valgrind to run memory checks."
    end
    unless system("bundle exec ruby -e 'require \"ruby_memcheck\"' 2>/dev/null")
      abort "ruby_memcheck gem not found. Add it to Gemfile for Valgrind support."
    end
    
    ENV["RUBY_MEMCHECK_OPTS"] = "--leak-check=full --show-leak-kinds=all --track-origins=yes --error-exitcode=1"
    sh "bundle exec ruby_memcheck test/safety_test.rb"
  end

  desc "Run full test suite under Valgrind"
  task :full do
    ENV["RUBY_MEMCHECK_OPTS"] = "--leak-check=full --show-leak-kinds=all --track-origins=yes --error-exitcode=1"
    sh "bundle exec ruby_memcheck test/**/*_test.rb"
  end
end

# Sanitizer tasks
namespace :sanitizer do
  desc "Build with AddressSanitizer and UndefinedBehaviorSanitizer"
  task :build do
    ENV["KTX_SANITIZE"] = "1"
    Rake::Task["compile"].invoke
  end

  desc "Run tests with AddressSanitizer"
  task :test => [:build, :test]
end

# GC Stress test
namespace :gc do
  desc "Run tests with GC stress mode (GC on every allocation)"
  task :stress do
    ENV["KTX_GC_STRESS"] = "1"
    Rake::Task["test"].invoke
  end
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

# Convenience tasks
desc "Run all tests including safety tests"
task "test:all" => [:test, "test:safety", "test:gc_stress_mode"]

desc "Run full CI pipeline"
task :ci => ["test:all"]

task default: [:compile, :test]