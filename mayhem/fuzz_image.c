// Harness for catimg's image loading path: stb_image decoders (PNG/JPEG/GIF/BMP/PSD/TGA/HDR/PIC/PNM),
// catimg's animated-GIF frame stitching (stbi__xload_main), the pixel conversion in
// img_load_from_data, then the resize and colour conversion catimg runs on the result.
// sh_image.c is included so the static img_load_from_data is reachable.
#include "../src/sh_image.c"

// catimg's main() calls init_hash_colors() once before any conversion; do the same. The table is then only a
// memo of colour -> nearest palette entry (a pure function of the colour), so per-input results don't depend on it.
int LLVMFuzzerInitialize(int *argc, char ***argv) {
    (void)argc; (void)argv;
    init_hash_colors();
    return 0;
}

int LLVMFuzzerTestOneInput(const uint8_t *data, size_t size) {
    int w = 0, h = 0, frames = 0, channels = 0;
    // stbi_xload_from_memory takes an int length
    if (size > 0x7fffffff) return -1;
    stbi_uc *ptr = stbi_xload_from_memory(data, (int)size, &w, &h, &frames, &channels);
    // img_load_from_data exit(1)s when the decoder failed (ptr NULL) or reports an empty image;
    // that is its documented failure path, so reject those inputs.
    if (!ptr) return -1;
    if (!w || !h) { stbi_image_free(ptr); return -1; }
    image_t img;
    img_load_from_data(&img, ptr, w, h, frames, channels);
    img_resize(&img, 0.5f, 0.5f);
    img_convert_colors(&img);
    img_free(&img);
    return 0;
}
