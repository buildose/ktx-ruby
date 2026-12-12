#include "ktx_ext.h"

/* Callback for rb_hash_foreach to merge hashes */
static int hash_merge_cb(VALUE key, VALUE value, VALUE arg) {
    rb_hash_aset((VALUE)arg, key, value);
    return ST_CONTINUE;
}

/* GVL-free callbacks for Texture2 operations */
void *ktx_deflate_zstd_nogvl(void *arg) {
    ktx_deflate_zstd_args_t *args = (ktx_deflate_zstd_args_t *)arg;
    args->result = ktxTexture2_DeflateZstd(args->tex, args->level);
    return NULL;
}

void *ktx_compress_basis_nogvl(void *arg) {
    ktx_compress_basis_args_t *args = (ktx_compress_basis_args_t *)arg;
    args->result = ktxTexture2_CompressBasis(args->tex, args->quality);
    return NULL;
}

void *ktx_transcode_basis_nogvl(void *arg) {
    ktx_transcode_basis_args_t *args = (ktx_transcode_basis_args_t *)arg;
    args->result = ktxTexture2_TranscodeBasis(args->tex, args->output_format, args->flags);
    return NULL;
}

/* Texture2.create class method */
VALUE ktx_texture2_create(int argc, VALUE *argv, VALUE klass) {
    VALUE opts;
    
    /* Use rb_scan_args with ":" format to get keyword arguments as a hash */
    rb_scan_args(argc, argv, ":", &opts);
    
    if (NIL_P(opts)) {
        opts = rb_hash_new();
    }
    Check_Type(opts, T_HASH);
    
    /* Set defaults for any missing required arguments */
    if (NIL_P(rb_hash_aref(opts, ID2SYM(rb_intern("vk_format"))))) {
        rb_raise(rb_eArgError, "vk_format is required");
    }
    if (NIL_P(rb_hash_aref(opts, ID2SYM(rb_intern("width"))))) {
        rb_raise(rb_eArgError, "width is required");
    }
    if (NIL_P(rb_hash_aref(opts, ID2SYM(rb_intern("height"))))) {
        rb_raise(rb_eArgError, "height is required");
    }
    if (NIL_P(rb_hash_aref(opts, ID2SYM(rb_intern("depth"))))) {
        rb_hash_aset(opts, ID2SYM(rb_intern("depth")), INT2NUM(1));
    }
    if (NIL_P(rb_hash_aref(opts, ID2SYM(rb_intern("num_dimensions"))))) {
        rb_hash_aset(opts, ID2SYM(rb_intern("num_dimensions")), INT2NUM(2));
    }
    if (NIL_P(rb_hash_aref(opts, ID2SYM(rb_intern("num_levels"))))) {
        rb_hash_aset(opts, ID2SYM(rb_intern("num_levels")), INT2NUM(1));
    }
    if (NIL_P(rb_hash_aref(opts, ID2SYM(rb_intern("num_layers"))))) {
        rb_hash_aset(opts, ID2SYM(rb_intern("num_layers")), INT2NUM(1));
    }
    if (NIL_P(rb_hash_aref(opts, ID2SYM(rb_intern("num_faces"))))) {
        rb_hash_aset(opts, ID2SYM(rb_intern("num_faces")), INT2NUM(1));
    }
    if (NIL_P(rb_hash_aref(opts, ID2SYM(rb_intern("is_array"))))) {
        rb_hash_aset(opts, ID2SYM(rb_intern("is_array")), Qfalse);
    }
    if (NIL_P(rb_hash_aref(opts, ID2SYM(rb_intern("generate_mipmaps"))))) {
        rb_hash_aset(opts, ID2SYM(rb_intern("generate_mipmaps")), Qfalse);
    }

    ktxTextureCreateInfo createInfo = {0};
    createInfo.vkFormat = NUM2UINT(rb_hash_aref(opts, ID2SYM(rb_intern("vk_format"))));
    createInfo.baseWidth = NUM2UINT(rb_hash_aref(opts, ID2SYM(rb_intern("width"))));
    createInfo.baseHeight = NUM2UINT(rb_hash_aref(opts, ID2SYM(rb_intern("height"))));
    createInfo.baseDepth = NUM2UINT(rb_hash_aref(opts, ID2SYM(rb_intern("depth"))));
    createInfo.numDimensions = NUM2UINT(rb_hash_aref(opts, ID2SYM(rb_intern("num_dimensions"))));
    createInfo.numLevels = NUM2UINT(rb_hash_aref(opts, ID2SYM(rb_intern("num_levels"))));
    createInfo.numLayers = NUM2UINT(rb_hash_aref(opts, ID2SYM(rb_intern("num_layers"))));
    createInfo.numFaces = NUM2UINT(rb_hash_aref(opts, ID2SYM(rb_intern("num_faces"))));
    createInfo.isArray = RTEST(rb_hash_aref(opts, ID2SYM(rb_intern("is_array"))));
    createInfo.generateMipmaps = RTEST(rb_hash_aref(opts, ID2SYM(rb_intern("generate_mipmaps"))));

    ktxTexture2 *tex = NULL;
    KTX_error_code err = ktxTexture2_Create(&createInfo, KTX_TEXTURE_CREATE_ALLOC_STORAGE, &tex);
    ktx_check_error(err);

    VALUE result = TypedData_Wrap_Struct(cKTXTexture2, &ktx_texture_data_type, ruby_xcalloc(1, sizeof(ktx_texture_wrapper_t)));
    ktx_texture_wrapper_t *wrapper;
    TypedData_Get_Struct(result, ktx_texture_wrapper_t, &ktx_texture_data_type, wrapper);
    wrapper->tex = (ktxTexture *)tex;

    return result;
}

/* Texture2.create_from_hash - accepts a hash for Ruby wrapper to call */
VALUE ktx_texture2_create_from_hash(VALUE self, VALUE hash) {
    Check_Type(hash, T_HASH);
    
    ktxTextureCreateInfo createInfo = {0};
    createInfo.vkFormat = NUM2UINT(rb_hash_aref(hash, ID2SYM(rb_intern("vk_format"))));
    createInfo.baseWidth = NUM2UINT(rb_hash_aref(hash, ID2SYM(rb_intern("width"))));
    createInfo.baseHeight = NUM2UINT(rb_hash_aref(hash, ID2SYM(rb_intern("height"))));
    createInfo.baseDepth = NUM2UINT(rb_hash_aref(hash, ID2SYM(rb_intern("depth"))));
    createInfo.numDimensions = NUM2UINT(rb_hash_aref(hash, ID2SYM(rb_intern("num_dimensions"))));
    createInfo.numLevels = NUM2UINT(rb_hash_aref(hash, ID2SYM(rb_intern("num_levels"))));
    createInfo.numLayers = NUM2UINT(rb_hash_aref(hash, ID2SYM(rb_intern("num_layers"))));
    createInfo.numFaces = NUM2UINT(rb_hash_aref(hash, ID2SYM(rb_intern("num_faces"))));
    createInfo.isArray = RTEST(rb_hash_aref(hash, ID2SYM(rb_intern("is_array"))));
    createInfo.generateMipmaps = RTEST(rb_hash_aref(hash, ID2SYM(rb_intern("generate_mipmaps"))));

    ktxTexture2 *tex = NULL;
    KTX_error_code err = ktxTexture2_Create(&createInfo, KTX_TEXTURE_CREATE_ALLOC_STORAGE, &tex);
    ktx_check_error(err);

    VALUE result = TypedData_Wrap_Struct(cKTXTexture2, &ktx_texture_data_type, ruby_xcalloc(1, sizeof(ktx_texture_wrapper_t)));
    ktx_texture_wrapper_t *wrapper;
    TypedData_Get_Struct(result, ktx_texture_wrapper_t, &ktx_texture_data_type, wrapper);
    wrapper->tex = (ktxTexture *)tex;

    return result;
}

/* deflate_zstd */
VALUE ktx_texture2_deflate_zstd(int argc, VALUE *argv, VALUE self) {
    ktxTexture2 *tex = ktx_get_texture2(self);
    VALUE level;
    rb_scan_args(argc, argv, "01", &level);
    ktx_uint32_t c_level = NIL_P(level) ? 3 : NUM2UINT(level);

    ktx_deflate_zstd_args_t args = {
        .tex = tex,
        .level = c_level,
        .result = KTX_SUCCESS
    };

    rb_thread_call_without_gvl(ktx_deflate_zstd_nogvl, &args, RUBY_UBF_PROCESS, NULL);

    ktx_check_error(args.result);
    return Qnil;
}

/* compress_basis */
VALUE ktx_texture2_compress_basis(int argc, VALUE *argv, VALUE self) {
    ktxTexture2 *tex = ktx_get_texture2(self);
    VALUE quality;
    rb_scan_args(argc, argv, "01", &quality);
    ktx_uint32_t c_quality = NIL_P(quality) ? 128 : NUM2UINT(quality);

    ktx_compress_basis_args_t args = {
        .tex = tex,
        .quality = c_quality,
        .result = KTX_SUCCESS
    };

    rb_thread_call_without_gvl(ktx_compress_basis_nogvl, &args, RUBY_UBF_PROCESS, NULL);

    ktx_check_error(args.result);
    return Qnil;
}

/* transcode_basis */
VALUE ktx_texture2_transcode_basis(int argc, VALUE *argv, VALUE self) {
    ktxTexture2 *tex = ktx_get_texture2(self);
    VALUE output_format, flags;
    rb_scan_args(argc, argv, "11", &output_format, &flags);
    ktx_uint32_t c_output_format = NUM2UINT(output_format);
    ktx_uint32_t c_flags = NIL_P(flags) ? 0 : NUM2UINT(flags);

    ktx_transcode_basis_args_t args = {
        .tex = tex,
        .output_format = c_output_format,
        .flags = c_flags,
        .result = KTX_SUCCESS
    };

    rb_thread_call_without_gvl(ktx_transcode_basis_nogvl, &args, RUBY_UBF_PROCESS, NULL);

    ktx_check_error(args.result);
    return Qnil;
}

/* vk_format accessor */
VALUE ktx_texture2_vk_format(VALUE self) {
    ktxTexture2 *tex = ktx_get_texture2(self);
    return UINT2NUM(tex->vkFormat);
}

/* supercompression_scheme accessor */
VALUE ktx_texture2_supercompression_scheme(VALUE self) {
    ktxTexture2 *tex = ktx_get_texture2(self);
    return UINT2NUM(tex->supercompressionScheme);
}

/* needs_transcoding? */
VALUE ktx_texture2_needs_transcoding_p(VALUE self) {
    ktxTexture2 *tex = ktx_get_texture2(self);
    return ktxTexture2_NeedsTranscoding(tex) ? Qtrue : Qfalse;
}

/* num_components */
VALUE ktx_texture2_num_components(VALUE self) {
    ktxTexture2 *tex = ktx_get_texture2(self);
    return UINT2NUM(ktxTexture2_GetNumComponents(tex));
}

/* component_size */
VALUE ktx_texture2_component_size(VALUE self) {
    ktxTexture2 *tex = ktx_get_texture2(self);
    ktx_uint32_t num_components, component_byte_length;
    ktxTexture2_GetComponentInfo(tex, &num_components, &component_byte_length);
    return UINT2NUM(component_byte_length);
}

void Init_ktx_texture2(void) {
    /* Define Texture2 class as subclass of Texture */
    cKTXTexture2 = rb_define_class_under(mKTX, "Texture2", cKTXTexture);

    /* Class methods */
    rb_define_singleton_method(cKTXTexture2, "create", ktx_texture2_create, -1);
    rb_define_singleton_method(cKTXTexture2, "ktx_texture2_create_from_hash", ktx_texture2_create_from_hash, 1);

    /* Instance methods */
    rb_define_method(cKTXTexture2, "deflate_zstd", ktx_texture2_deflate_zstd, -1);
    rb_define_method(cKTXTexture2, "compress_basis", ktx_texture2_compress_basis, -1);
    rb_define_method(cKTXTexture2, "transcode_basis", ktx_texture2_transcode_basis, -1);

    /* Accessors */
    rb_define_method(cKTXTexture2, "vk_format", ktx_texture2_vk_format, 0);
    rb_define_method(cKTXTexture2, "supercompression_scheme", ktx_texture2_supercompression_scheme, 0);
    rb_define_method(cKTXTexture2, "needs_transcoding?", ktx_texture2_needs_transcoding_p, 0);
    rb_define_method(cKTXTexture2, "num_components", ktx_texture2_num_components, 0);
    rb_define_method(cKTXTexture2, "component_size", ktx_texture2_component_size, 0);
}