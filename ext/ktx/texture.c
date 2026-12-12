#include "ktx_ext.h"

/* TypedData free function */
static void ktx_texture_free(void *ptr) {
    ktx_texture_wrapper_t *wrapper = (ktx_texture_wrapper_t *)ptr;
    if (wrapper->tex) {
        ktxTexture_Destroy(wrapper->tex);
        wrapper->tex = NULL;
    }
    ruby_xfree(wrapper);
}

/* TypedData size function */
static size_t ktx_texture_size(const void *ptr) {
    const ktx_texture_wrapper_t *wrapper = (const ktx_texture_wrapper_t *)ptr;
    size_t size = sizeof(ktx_texture_wrapper_t);
    if (wrapper->tex) {
        size += ktxTexture_GetDataSize(wrapper->tex);
    }
    return size;
}

rb_data_type_t ktx_texture_data_type = {
    .wrap_struct_name = "KTX::Texture",
    .function = {
        .dfree = ktx_texture_free,
        .dsize = ktx_texture_size,
    },
    .flags = RUBY_TYPED_FREE_IMMEDIATELY,
};

/* Unwrap helper - raises if texture is closed */
ktxTexture *ktx_get_texture(VALUE self) {
    ktx_texture_wrapper_t *wrapper;
    TypedData_Get_Struct(self, ktx_texture_wrapper_t, &ktx_texture_data_type, wrapper);
    if (!wrapper->tex) {
        rb_raise(cKTXError, "texture is closed");
    }
    return wrapper->tex;
}

ktxTexture2 *ktx_get_texture2(VALUE self) {
    ktxTexture *tex = ktx_get_texture(self);
    if (tex->classId != ktxTexture2_c) {
        rb_raise(cKTXError, "not a KTX2 texture");
    }
    return (ktxTexture2 *)tex;
}

/* Allocate a new wrapper */
VALUE ktx_texture_allocate(VALUE klass) {
    ktx_texture_wrapper_t *wrapper = ruby_xcalloc(1, sizeof(ktx_texture_wrapper_t));
    return TypedData_Wrap_Struct(klass, &ktx_texture_data_type, wrapper);
}

/* close method */
VALUE ktx_texture_close(VALUE self) {
    ktx_texture_wrapper_t *wrapper;
    TypedData_Get_Struct(self, ktx_texture_wrapper_t, &ktx_texture_data_type, wrapper);
    if (wrapper->tex) {
        ktxTexture_Destroy(wrapper->tex);
        wrapper->tex = NULL;
        RB_GC_GUARD(self);
    }
    return Qnil;
}

/* closed? method */
VALUE ktx_texture_closed_p(VALUE self) {
    ktx_texture_wrapper_t *wrapper;
    TypedData_Get_Struct(self, ktx_texture_wrapper_t, &ktx_texture_data_type, wrapper);
    return wrapper->tex ? Qfalse : Qtrue;
}

/* GVL-free callbacks */
void *ktx_create_from_file_nogvl(void *arg) {
    ktx_create_from_file_args_t *args = (ktx_create_from_file_args_t *)arg;
    args->result = ktxTexture_CreateFromNamedFile(args->path, args->flags, args->out_tex);
    return NULL;
}

void *ktx_create_from_memory_nogvl(void *arg) {
    ktx_create_from_memory_args_t *args = (ktx_create_from_memory_args_t *)arg;
    args->result = ktxTexture_CreateFromMemory(args->bytes, args->size, args->flags, args->out_tex);
    return NULL;
}

void *ktx_write_to_file_nogvl(void *arg) {
    ktx_write_to_file_args_t *args = (ktx_write_to_file_args_t *)arg;
    args->result = ktxTexture_WriteToNamedFile(args->tex, args->path);
    return NULL;
}

void *ktx_write_to_memory_nogvl(void *arg) {
    ktx_write_to_memory_args_t *args = (ktx_write_to_memory_args_t *)arg;
    args->result = ktxTexture_WriteToMemory(args->tex, args->bytes, args->size);
    return NULL;
}

void *ktx_get_image_offset_nogvl(void *arg) {
    ktx_get_image_offset_args_t *args = (ktx_get_image_offset_args_t *)arg;
    args->result = ktxTexture_GetImageOffset(args->tex, args->level, args->layer, args->face_slice, args->offset);
    return NULL;
}

void *ktx_load_image_data_nogvl(void *arg) {
    ktx_load_image_data_args_t *args = (ktx_load_image_data_args_t *)arg;
    args->result = ktxTexture_LoadImageData(args->tex, args->buffer, args->buf_size);
    return NULL;
}

/* from_file class method */
VALUE ktx_texture_from_file(int argc, VALUE *argv, VALUE klass) {
    VALUE path, load_image_data;
    rb_scan_args(argc, argv, "11", &path, &load_image_data);
    FilePathValue(path);
    const char *c_path = StringValueCStr(path);

    ktxTextureCreateFlags flags = KTX_TEXTURE_CREATE_NO_FLAGS;
    if (RTEST(load_image_data)) {
        flags |= KTX_TEXTURE_CREATE_LOAD_IMAGE_DATA_BIT;
    }

    ktx_create_from_file_args_t args = {
        .path = c_path,
        .flags = flags,
        .out_tex = NULL,
        .result = KTX_SUCCESS
    };

    rb_thread_call_without_gvl(ktx_create_from_file_nogvl, &args, RUBY_UBF_IO, NULL);

    ktx_check_error(args.result);

    ktxTexture *tex = *args.out_tex;
    VALUE result;
    if (tex->classId == ktxTexture2_c) {
        result = TypedData_Wrap_Struct(cKTXTexture2, &ktx_texture_data_type, ruby_xcalloc(1, sizeof(ktx_texture_wrapper_t)));
    } else {
        result = TypedData_Wrap_Struct(cKTXTexture, &ktx_texture_data_type, ruby_xcalloc(1, sizeof(ktx_texture_wrapper_t)));
    }
    ktx_texture_wrapper_t *wrapper;
    TypedData_Get_Struct(result, ktx_texture_wrapper_t, &ktx_texture_data_type, wrapper);
    wrapper->tex = tex;

    return result;
}

/* from_memory class method */
VALUE ktx_texture_from_memory(int argc, VALUE *argv, VALUE klass) {
    VALUE bytes, load_image_data;
    rb_scan_args(argc, argv, "11", &bytes, &load_image_data);
    StringValue(bytes);

    ktxTextureCreateFlags flags = KTX_TEXTURE_CREATE_NO_FLAGS;
    if (RTEST(load_image_data)) {
        flags |= KTX_TEXTURE_CREATE_LOAD_IMAGE_DATA_BIT;
    }

    ktx_create_from_memory_args_t args = {
        .bytes = (const ktx_uint8_t *)RSTRING_PTR(bytes),
        .size = RSTRING_LEN(bytes),
        .flags = flags,
        .out_tex = NULL,
        .result = KTX_SUCCESS
    };

    rb_thread_call_without_gvl(ktx_create_from_memory_nogvl, &args, RUBY_UBF_IO, NULL);

    ktx_check_error(args.result);

    ktxTexture *tex = *args.out_tex;
    VALUE result;
    if (tex->classId == ktxTexture2_c) {
        result = TypedData_Wrap_Struct(cKTXTexture2, &ktx_texture_data_type, ruby_xcalloc(1, sizeof(ktx_texture_wrapper_t)));
    } else {
        result = TypedData_Wrap_Struct(cKTXTexture, &ktx_texture_data_type, ruby_xcalloc(1, sizeof(ktx_texture_wrapper_t)));
    }
    ktx_texture_wrapper_t *wrapper;
    TypedData_Get_Struct(result, ktx_texture_wrapper_t, &ktx_texture_data_type, wrapper);
    wrapper->tex = tex;

    return result;
}

/* write_to_file instance method */
VALUE ktx_texture_write_to_file(VALUE self, VALUE path) {
    ktxTexture *tex = ktx_get_texture(self);
    FilePathValue(path);
    const char *c_path = StringValueCStr(path);

    ktx_write_to_file_args_t args = {
        .tex = tex,
        .path = c_path,
        .result = KTX_SUCCESS
    };

    rb_thread_call_without_gvl(ktx_write_to_file_nogvl, &args, RUBY_UBF_IO, NULL);

    ktx_check_error(args.result);
    return Qnil;
}

/* to_bytes instance method */
VALUE ktx_texture_to_bytes(VALUE self) {
    ktxTexture *tex = ktx_get_texture(self);

    ktx_write_to_memory_args_t args = {
        .tex = tex,
        .bytes = NULL,
        .size = 0,
        .result = KTX_SUCCESS
    };

    rb_thread_call_without_gvl(ktx_write_to_memory_nogvl, &args, RUBY_UBF_IO, NULL);

    ktx_check_error(args.result);

    VALUE str = rb_str_new((const char *)args.bytes, (long)args.size);
    free(args.bytes);
    return str;
}

/* Metadata accessors */
VALUE ktx_texture_width(VALUE self) {
    ktxTexture *tex = ktx_get_texture(self);
    return UINT2NUM(tex->baseWidth);
}

VALUE ktx_texture_height(VALUE self) {
    ktxTexture *tex = ktx_get_texture(self);
    return UINT2NUM(tex->baseHeight);
}

VALUE ktx_texture_depth(VALUE self) {
    ktxTexture *tex = ktx_get_texture(self);
    return UINT2NUM(tex->baseDepth);
}

VALUE ktx_texture_num_dimensions(VALUE self) {
    ktxTexture *tex = ktx_get_texture(self);
    return UINT2NUM(tex->numDimensions);
}

VALUE ktx_texture_num_levels(VALUE self) {
    ktxTexture *tex = ktx_get_texture(self);
    return UINT2NUM(tex->numLevels);
}

VALUE ktx_texture_num_layers(VALUE self) {
    ktxTexture *tex = ktx_get_texture(self);
    return UINT2NUM(tex->numLayers);
}

VALUE ktx_texture_num_faces(VALUE self) {
    ktxTexture *tex = ktx_get_texture(self);
    return UINT2NUM(tex->numFaces);
}

VALUE ktx_texture_is_array_p(VALUE self) {
    ktxTexture *tex = ktx_get_texture(self);
    return tex->isArray ? Qtrue : Qfalse;
}

VALUE ktx_texture_is_cubemap_p(VALUE self) {
    ktxTexture *tex = ktx_get_texture(self);
    return tex->isCubemap ? Qtrue : Qfalse;
}

VALUE ktx_texture_is_compressed_p(VALUE self) {
    ktxTexture *tex = ktx_get_texture(self);
    return tex->isCompressed ? Qtrue : Qfalse;
}

VALUE ktx_texture_generate_mipmaps_p(VALUE self) {
    ktxTexture *tex = ktx_get_texture(self);
    return tex->generateMipmaps ? Qtrue : Qfalse;
}

VALUE ktx_texture_data_size(VALUE self) {
    ktxTexture *tex = ktx_get_texture(self);
    return SIZET2NUM(ktxTexture_GetDataSize(tex));
}

VALUE ktx_texture_element_size(VALUE self) {
    ktxTexture *tex = ktx_get_texture(self);
    return UINT2NUM(ktxTexture_GetElementSize(tex));
}

VALUE ktx_texture_class_id(VALUE self) {
    ktxTexture *tex = ktx_get_texture(self);
    return UINT2NUM(tex->classId);
}

/* texture2? */
VALUE ktx_texture_texture2_p(VALUE self) {
    ktxTexture *tex = ktx_get_texture(self);
    return tex->classId == ktxTexture2_c ? Qtrue : Qfalse;
}

/* open class method */
VALUE ktx_texture_open(int argc, VALUE *argv, VALUE klass) {
    VALUE path, load_image_data, block;
    rb_scan_args(argc, argv, "11&", &path, &load_image_data, &block);
    FilePathValue(path);
    const char *c_path = StringValueCStr(path);

    ktxTextureCreateFlags flags = KTX_TEXTURE_CREATE_NO_FLAGS;
    if (RTEST(load_image_data)) {
        flags |= KTX_TEXTURE_CREATE_LOAD_IMAGE_DATA_BIT;
    }

    ktx_create_from_file_args_t args = {
        .path = c_path,
        .flags = flags,
        .out_tex = NULL,
        .result = KTX_SUCCESS
    };

    rb_thread_call_without_gvl(ktx_create_from_file_nogvl, &args, RUBY_UBF_IO, NULL);

    ktx_check_error(args.result);

    ktxTexture *tex = *args.out_tex;
    VALUE result;
    if (tex->classId == ktxTexture2_c) {
        result = TypedData_Wrap_Struct(cKTXTexture2, &ktx_texture_data_type, ruby_xcalloc(1, sizeof(ktx_texture_wrapper_t)));
    } else {
        result = TypedData_Wrap_Struct(cKTXTexture, &ktx_texture_data_type, ruby_xcalloc(1, sizeof(ktx_texture_wrapper_t)));
    }
    ktx_texture_wrapper_t *wrapper;
    TypedData_Get_Struct(result, ktx_texture_wrapper_t, &ktx_texture_data_type, wrapper);
    wrapper->tex = tex;

    if (block) {
        return rb_ensure(rb_yield, result, (VALUE (*)(ANYARGS))ktx_texture_close, result);
    }

    return result;
}

/* image_offset */
VALUE ktx_texture_image_offset(int argc, VALUE *argv, VALUE self) {
    ktxTexture *tex = ktx_get_texture(self);
    VALUE level, layer, face_slice;
    rb_scan_args(argc, argv, "12", &level, &layer, &face_slice);

    ktx_uint32_t c_level = NUM2UINT(level);
    ktx_uint32_t c_layer = NIL_P(layer) ? 0 : NUM2UINT(layer);
    ktx_uint32_t c_face_slice = NIL_P(face_slice) ? 0 : NUM2UINT(face_slice);

    ktx_get_image_offset_args_t args = {
        .tex = tex,
        .level = c_level,
        .layer = c_layer,
        .face_slice = c_face_slice,
        .offset = NULL,
        .result = KTX_SUCCESS
    };
    ktx_size_t offset = 0;
    args.offset = &offset;

    rb_thread_call_without_gvl(ktx_get_image_offset_nogvl, &args, RUBY_UBF_IO, NULL);

    ktx_check_error(args.result);
    return SIZET2NUM(offset);
}

/* image_size */
VALUE ktx_texture_image_size(VALUE self, VALUE level) {
    ktxTexture *tex = ktx_get_texture(self);
    ktx_uint32_t c_level = NUM2UINT(level);
    ktx_size_t size = ktxTexture_GetImageSize(tex, c_level);
    return SIZET2NUM(size);
}

/* data - returns copy of image data */
VALUE ktx_texture_data(VALUE self) {
    ktxTexture *tex = ktx_get_texture(self);
    ktx_uint8_t *data = ktxTexture_GetData(tex);
    ktx_size_t size = ktxTexture_GetDataSize(tex);
    return rb_str_new((const char *)data, (long)size);
}

/* load_image_data */
VALUE ktx_texture_load_image_data(VALUE self) {
    ktxTexture *tex = ktx_get_texture(self);
    ktx_size_t size = ktxTexture_GetDataSize(tex);
    ktx_uint8_t *buffer = ruby_xmalloc(size);

    ktx_load_image_data_args_t args = {
        .tex = tex,
        .buffer = buffer,
        .buf_size = size,
        .result = KTX_SUCCESS
    };

    rb_thread_call_without_gvl(ktx_load_image_data_nogvl, &args, RUBY_UBF_IO, NULL);

    ktx_check_error(args.result);
    return Qnil;
}

/* set_image_from_memory */
VALUE ktx_texture_set_image_from_memory(int argc, VALUE *argv, VALUE self) {
    ktxTexture *tex = ktx_get_texture(self);
    VALUE level, layer, face_slice, bytes;
    rb_scan_args(argc, argv, "40", &level, &layer, &face_slice, &bytes);
    StringValue(bytes);

    ktx_uint32_t c_level = NUM2UINT(level);
    ktx_uint32_t c_layer = NIL_P(layer) ? 0 : NUM2UINT(layer);
    ktx_uint32_t c_face_slice = NIL_P(face_slice) ? 0 : NUM2UINT(face_slice);

    KTX_error_code err = ktxTexture_SetImageFromMemory(tex, c_level, c_layer, c_face_slice,
                                                        (const ktx_uint8_t *)RSTRING_PTR(bytes),
                                                        RSTRING_LEN(bytes));
    ktx_check_error(err);
    return Qnil;
}

/* metadata - returns Hash of key-value pairs */
VALUE ktx_texture_metadata(VALUE self) {
    ktxTexture *tex = ktx_get_texture(self);
    VALUE hash = rb_hash_new();

    ktxHashListEntry *entry = tex->kvDataHead;
    while (entry) {
        unsigned int key_len;
        char *key;
        unsigned int value_len;
        void *value;

        ktxHashListEntry_GetKey(entry, &key_len, &key);
        ktxHashListEntry_GetValue(entry, &value_len, &value);
        /* key_len includes null terminator, exclude it */
        if (key_len > 0) key_len--;
        VALUE rb_key = rb_utf8_str_new(key, key_len);
        VALUE rb_value = rb_utf8_str_new((const char *)value, value_len);
        rb_hash_aset(hash, rb_key, rb_value);
        entry = ktxHashList_Next(entry);
    }

    return hash;
}

/* set_metadata - add or update key-value pair in texture's kvDataHead */
VALUE ktx_texture_set_metadata(VALUE self, VALUE key, VALUE value) {
    ktxTexture *tex = ktx_get_texture(self);
    StringValue(key);
    StringValue(value);

    // kvDataHead is initialized to NULL by texture creation.
    // ktxHashList_AddKVPair handles NULL head correctly.
    KTX_error_code err = ktxHashList_AddKVPair(&tex->kvDataHead,
                                                StringValueCStr(key),
                                                (unsigned int)RSTRING_LEN(value),
                                                (const void *)RSTRING_PTR(value));
    ktx_check_error(err);
    return Qnil;
}

/* delete_metadata - delete key from texture's kvDataHead */
VALUE ktx_texture_delete_metadata(VALUE self, VALUE key) {
    ktxTexture *tex = ktx_get_texture(self);
    StringValue(key);

    KTX_error_code err = ktxHashList_DeleteKVPair(&tex->kvDataHead, StringValueCStr(key));
    ktx_check_error(err);
    return Qnil;
}

void Init_ktx_texture(void) {
    /* Methods will be registered in ktx_ext.c */
}