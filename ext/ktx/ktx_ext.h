#ifndef KTX_EXT_H
#define KTX_EXT_H

#include <ruby.h>
#include <ruby/thread.h>
#include <ktx.h>

/* Wrapper struct for ktxTexture */
typedef struct {
    ktxTexture *tex;
} ktx_texture_wrapper_t;

/* Forward declarations */
extern rb_data_type_t ktx_texture_data_type;
extern VALUE cKTXError;
extern VALUE cKTXTexture;
extern VALUE cKTXTexture2;
extern VALUE mKTX;

/* Error helper */
void ktx_check_error(KTX_error_code err);

/* Unwrap helpers */
ktxTexture *ktx_get_texture(VALUE self);
ktxTexture2 *ktx_get_texture2(VALUE self);

/* GVL-free callback structures */
typedef struct {
    const char *path;
    ktxTextureCreateFlags flags;
    ktxTexture **out_tex;
    KTX_error_code result;
} ktx_create_from_file_args_t;

typedef struct {
    const ktx_uint8_t *bytes;
    ktx_size_t size;
    ktxTextureCreateFlags flags;
    ktxTexture **out_tex;
    KTX_error_code result;
} ktx_create_from_memory_args_t;

typedef struct {
    ktxTexture *tex;
    const char *path;
    KTX_error_code result;
} ktx_write_to_file_args_t;

typedef struct {
    ktxTexture *tex;
    ktx_uint8_t **bytes;
    ktx_size_t *size;
    KTX_error_code result;
} ktx_write_to_memory_args_t;

typedef struct {
    ktxTexture *tex;
    ktx_uint32_t level;
    ktx_uint32_t layer;
    ktx_uint32_t face_slice;
    ktx_size_t *offset;
    KTX_error_code result;
} ktx_get_image_offset_args_t;

typedef struct {
    ktxTexture *tex;
    ktx_uint8_t *buffer;
    ktx_size_t buf_size;
    KTX_error_code result;
} ktx_load_image_data_args_t;

typedef struct {
    ktxTexture2 *tex;
    ktx_uint32_t level;
    KTX_error_code result;
} ktx_deflate_zstd_args_t;

typedef struct {
    ktxTexture2 *tex;
    ktx_uint32_t quality;
    KTX_error_code result;
} ktx_compress_basis_args_t;

typedef struct {
    ktxTexture2 *tex;
    ktx_uint32_t output_format;
    ktx_uint32_t flags;
    KTX_error_code result;
} ktx_transcode_basis_args_t;

/* GVL-free callbacks */
void *ktx_create_from_file_nogvl(void *arg);
void *ktx_create_from_memory_nogvl(void *arg);
void *ktx_write_to_file_nogvl(void *arg);
void *ktx_write_to_memory_nogvl(void *arg);
void *ktx_get_image_offset_nogvl(void *arg);
void *ktx_load_image_data_nogvl(void *arg);
void *ktx_deflate_zstd_nogvl(void *arg);
void *ktx_compress_basis_nogvl(void *arg);
void *ktx_transcode_basis_nogvl(void *arg);

/* Texture functions */
VALUE ktx_texture_allocate(VALUE klass);
VALUE ktx_texture_open(int argc, VALUE *argv, VALUE klass);
VALUE ktx_texture_from_file(int argc, VALUE *argv, VALUE klass);
VALUE ktx_texture_from_memory(int argc, VALUE *argv, VALUE klass);
VALUE ktx_texture_close(VALUE self);
VALUE ktx_texture_closed_p(VALUE self);
VALUE ktx_texture_width(VALUE self);
VALUE ktx_texture_height(VALUE self);
VALUE ktx_texture_depth(VALUE self);
VALUE ktx_texture_num_dimensions(VALUE self);
VALUE ktx_texture_num_levels(VALUE self);
VALUE ktx_texture_num_layers(VALUE self);
VALUE ktx_texture_num_faces(VALUE self);
VALUE ktx_texture_is_array_p(VALUE self);
VALUE ktx_texture_is_cubemap_p(VALUE self);
VALUE ktx_texture_is_compressed_p(VALUE self);
VALUE ktx_texture_generate_mipmaps_p(VALUE self);
VALUE ktx_texture_data_size(VALUE self);
VALUE ktx_texture_element_size(VALUE self);
VALUE ktx_texture_class_id(VALUE self);
VALUE ktx_texture_texture2_p(VALUE self);
VALUE ktx_texture_image_offset(int argc, VALUE *argv, VALUE self);
VALUE ktx_texture_image_size(VALUE self, VALUE level);
VALUE ktx_texture_data(VALUE self);
VALUE ktx_texture_load_image_data(VALUE self);
VALUE ktx_texture_set_image_from_memory(int argc, VALUE *argv, VALUE self);
VALUE ktx_texture_write_to_file(VALUE self, VALUE path);
VALUE ktx_texture_to_bytes(VALUE self);
VALUE ktx_texture_metadata(VALUE self);
VALUE ktx_texture_set_metadata(VALUE self, VALUE key, VALUE value);
VALUE ktx_texture_delete_metadata(VALUE self, VALUE key);
void Init_ktx_texture(void);

/* Texture2 functions */
VALUE ktx_texture2_create(int argc, VALUE *argv, VALUE klass);
VALUE ktx_texture2_create_from_hash(VALUE self, VALUE hash);
VALUE ktx_texture2_deflate_zstd(int argc, VALUE *argv, VALUE self);
VALUE ktx_texture2_compress_basis(int argc, VALUE *argv, VALUE self);
VALUE ktx_texture2_transcode_basis(int argc, VALUE *argv, VALUE self);
VALUE ktx_texture2_vk_format(VALUE self);
VALUE ktx_texture2_supercompression_scheme(VALUE self);
VALUE ktx_texture2_needs_transcoding_p(VALUE self);
VALUE ktx_texture2_num_components(VALUE self);
VALUE ktx_texture2_component_size(VALUE self);
void Init_ktx_texture2(void);

#endif /* KTX_EXT_H */