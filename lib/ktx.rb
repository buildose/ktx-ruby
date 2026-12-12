require_relative "ktx/version"
require_relative "ktx/errors"
require_relative "ktx/constants"

# Load Ruby wrapper first (defines stubs)
require_relative "ktx/texture"
require_relative "ktx/texture2"

# Load the C extension (overrides stubs)
$ktx_extension_loaded = false
begin
  require "ktx/ktx_ext"
  $ktx_extension_loaded = true
rescue LoadError
  # If not compiled yet, stub classes already defined above
  $ktx_extension_loaded = false
end

module KTX
  # Convenience method to check if extension is loaded
  def self.loaded?
    $ktx_extension_loaded
  end
end