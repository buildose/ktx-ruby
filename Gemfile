source "https://rubygems.org"

gemspec

group :development do
  gem "rake"
  gem "rake-compiler"
  gem "rake-compiler-dock"
  gem "ruby_memcheck", "~> 1.2"  # Valgrind integration for memory leak detection
  # standard 1.35+ depends on parallel 2.3+ which requires Ruby >= 3.3
  gem "standard", "~> 1.34.0"    # Code style checking (compatible with Ruby 3.2+)
end