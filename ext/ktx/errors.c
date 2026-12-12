#include "ktx_ext.h"

/* Exception classes - defined in ktx_ext.c */
extern VALUE cKTXError;
extern VALUE cKTXFileOpenFailedError;
extern VALUE cKTXFileUnexpectedEofError;
extern VALUE cKTXInvalidOperationError;
extern VALUE cKTXInvalidValueError;
extern VALUE cKTXNotFoundError;
extern VALUE cKTXOutOfMemoryError;
extern VALUE cKTXTranscodeFailedError;
extern VALUE cKTXUnknownFileFormatError;
extern VALUE cKTXUnsupportedTextureTypeError;
extern VALUE cKTXUnsupportedFeatureError;

/* Map KTX_error_code to Ruby exception class */
static VALUE error_class_for_code(KTX_error_code err) {
    switch (err) {
        case KTX_FILE_OPEN_FAILED:
            return cKTXFileOpenFailedError;
        case KTX_FILE_UNEXPECTED_EOF:
            return cKTXFileUnexpectedEofError;
        case KTX_INVALID_OPERATION:
            return cKTXInvalidOperationError;
        case KTX_INVALID_VALUE:
            return cKTXInvalidValueError;
        case KTX_NOT_FOUND:
            return cKTXNotFoundError;
        case KTX_OUT_OF_MEMORY:
            return cKTXOutOfMemoryError;
        case KTX_TRANSCODE_FAILED:
            return cKTXTranscodeFailedError;
        case KTX_UNKNOWN_FILE_FORMAT:
            return cKTXUnknownFileFormatError;
        case KTX_UNSUPPORTED_TEXTURE_TYPE:
            return cKTXUnsupportedTextureTypeError;
        case KTX_UNSUPPORTED_FEATURE:
            return cKTXUnsupportedFeatureError;
        default:
            return cKTXError;
    }
}

void ktx_check_error(KTX_error_code err) {
    if (err == KTX_SUCCESS) {
        return;
    }
    VALUE exc_class = error_class_for_code(err);
    const char *msg = ktxErrorString(err);
    rb_raise(exc_class, "%s", msg);
}