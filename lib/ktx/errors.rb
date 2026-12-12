module KTX
  # Base exception class for all KTX errors
  class Error < StandardError; end

  # File I/O errors
  class FileOpenFailedError < Error; end
  class FileUnexpectedEofError < Error; end

  # Operation errors
  class InvalidOperationError < Error; end
  class InvalidValueError < Error; end
  class NotFoundError < Error; end
  class OutOfMemoryError < Error; end

  # Transcoding/compression errors
  class TranscodeFailedError < Error; end

  # Format errors
  class UnknownFileFormatError < Error; end
  class UnsupportedTextureTypeError < Error; end
  class UnsupportedFeatureError < Error; end
end