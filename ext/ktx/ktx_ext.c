#include "ktx_ext.h"

/* Exception classes */
VALUE cKTXError;
VALUE cKTXFileOpenFailedError;
VALUE cKTXFileUnexpectedEofError;
VALUE cKTXInvalidOperationError;
VALUE cKTXInvalidValueError;
VALUE cKTXNotFoundError;
VALUE cKTXOutOfMemoryError;
VALUE cKTXTranscodeFailedError;
VALUE cKTXUnknownFileFormatError;
VALUE cKTXUnsupportedTextureTypeError;
VALUE cKTXUnsupportedFeatureError;

/* Module and classes */
VALUE mKTX;
VALUE cKTXTexture;
VALUE cKTXTexture2;

/* Module initialization */
void Init_ktx_ext(void) {
    /* Define module */
    mKTX = rb_define_module("KTX");

    /* Define exception hierarchy */
    cKTXError = rb_define_class_under(mKTX, "Error", rb_eStandardError);

    cKTXFileOpenFailedError = rb_define_class_under(mKTX, "FileOpenFailedError", cKTXError);
    cKTXFileUnexpectedEofError = rb_define_class_under(mKTX, "FileUnexpectedEofError", cKTXError);
    cKTXInvalidOperationError = rb_define_class_under(mKTX, "InvalidOperationError", cKTXError);
    cKTXInvalidValueError = rb_define_class_under(mKTX, "InvalidValueError", cKTXError);
    cKTXNotFoundError = rb_define_class_under(mKTX, "NotFoundError", cKTXError);
    cKTXOutOfMemoryError = rb_define_class_under(mKTX, "OutOfMemoryError", cKTXError);
    cKTXTranscodeFailedError = rb_define_class_under(mKTX, "TranscodeFailedError", cKTXError);
    cKTXUnknownFileFormatError = rb_define_class_under(mKTX, "UnknownFileFormatError", cKTXError);
    cKTXUnsupportedTextureTypeError = rb_define_class_under(mKTX, "UnsupportedTextureTypeError", cKTXError);
    cKTXUnsupportedFeatureError = rb_define_class_under(mKTX, "UnsupportedFeatureError", cKTXError);

    /* Define Texture class */
    cKTXTexture = rb_define_class_under(mKTX, "Texture", rb_cObject);
    rb_define_alloc_func(cKTXTexture, ktx_texture_allocate);

    /* Class methods */
    rb_define_singleton_method(cKTXTexture, "open", ktx_texture_open, -1);
    rb_define_singleton_method(cKTXTexture, "from_file", ktx_texture_from_file, -1);
    rb_define_singleton_method(cKTXTexture, "from_memory", ktx_texture_from_memory, -1);

    /* Instance methods */
    rb_define_method(cKTXTexture, "close", ktx_texture_close, 0);
    rb_define_method(cKTXTexture, "closed?", ktx_texture_closed_p, 0);
    rb_define_method(cKTXTexture, "texture2?", ktx_texture_texture2_p, 0);

    /* Metadata accessors */
    rb_define_method(cKTXTexture, "width", ktx_texture_width, 0);
    rb_define_method(cKTXTexture, "height", ktx_texture_height, 0);
    rb_define_method(cKTXTexture, "depth", ktx_texture_depth, 0);
    rb_define_method(cKTXTexture, "num_dimensions", ktx_texture_num_dimensions, 0);
    rb_define_method(cKTXTexture, "num_levels", ktx_texture_num_levels, 0);
    rb_define_method(cKTXTexture, "num_layers", ktx_texture_num_layers, 0);
    rb_define_method(cKTXTexture, "num_faces", ktx_texture_num_faces, 0);
    rb_define_method(cKTXTexture, "array?", ktx_texture_is_array_p, 0);
    rb_define_method(cKTXTexture, "cubemap?", ktx_texture_is_cubemap_p, 0);
    rb_define_method(cKTXTexture, "compressed?", ktx_texture_is_compressed_p, 0);
    rb_define_method(cKTXTexture, "generate_mipmaps?", ktx_texture_generate_mipmaps_p, 0);
    rb_define_method(cKTXTexture, "data_size", ktx_texture_data_size, 0);
    rb_define_method(cKTXTexture, "element_size", ktx_texture_element_size, 0);
    rb_define_method(cKTXTexture, "class_id", ktx_texture_class_id, 0);

    /* Image data access */
    rb_define_method(cKTXTexture, "image_offset", ktx_texture_image_offset, -1);
    rb_define_method(cKTXTexture, "image_size", ktx_texture_image_size, 1);
    rb_define_method(cKTXTexture, "data", ktx_texture_data, 0);
    rb_define_method(cKTXTexture, "load_image_data", ktx_texture_load_image_data, 0);
    rb_define_method(cKTXTexture, "set_image_from_memory", ktx_texture_set_image_from_memory, -1);

    /* File I/O */
    rb_define_method(cKTXTexture, "write_to_file", ktx_texture_write_to_file, 1);
    rb_define_method(cKTXTexture, "to_bytes", ktx_texture_to_bytes, 0);

    /* Key-value metadata */
    rb_define_method(cKTXTexture, "metadata", ktx_texture_metadata, 0);
    rb_define_method(cKTXTexture, "set_metadata", ktx_texture_set_metadata, 2);
    rb_define_method(cKTXTexture, "delete_metadata", ktx_texture_delete_metadata, 1);

    /* Initialize Texture2 subclass */
    Init_ktx_texture2();
}