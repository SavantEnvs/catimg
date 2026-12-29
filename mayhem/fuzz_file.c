// Harness for catimg's FILE loader (stbi_xload): the same stb_image decoders as fuzz_image, plus what only the
// file path has -- the YUYV raw-frame fallback keyed on exact file sizes (e.g. 160x120x2 bytes) -- followed by
// catimg's conversion, resize and colour mapping. The input is staged in a temp file under $TMPDIR.
#include "../src/sh_image.c"
#include <unistd.h>

// catimg's main() calls init_hash_colors() once before any conversion; do the same. The table is then only a
// memo of colour -> nearest palette entry (a pure function of the colour), so per-input results don't depend on it.
int LLVMFuzzerInitialize(int *argc, char ***argv) {
    (void)argc; (void)argv;
    init_hash_colors();
    return 0;
}

int LLVMFuzzerTestOneInput(const uint8_t *data, size_t size) {
    const char *dir = getenv("TMPDIR");
    char path[4096];
    snprintf(path, sizeof path, "%s/catimg-fuzz-XXXXXX", dir && *dir ? dir : "/tmp");
    int fd = mkstemp(path);
    if (fd < 0) { perror("mkstemp"); abort(); }
    size_t off = 0;
    while (off < size) {
        ssize_t n = write(fd, data + off, size - off);
        if (n <= 0) { perror("write"); abort(); }
        off += (size_t)n;
    }
    close(fd);

    int w = 0, h = 0, frames = 0, channels = 0;
    stbi_uc *ptr = stbi_xload(path, &w, &h, &frames, &channels);
    unlink(path);
    // img_load_from_data exit(1)s when the decoder failed (ptr NULL) or reports an empty image: its documented
    // failure path, so reject those inputs.
    if (!ptr) return -1;
    if (!w || !h) { stbi_image_free(ptr); return -1; }
    image_t img;
    img_load_from_data(&img, ptr, w, h, frames, channels);
    img_resize(&img, 0.5f, 0.5f);
    img_convert_colors(&img);
    img_free(&img);
    return 0;
}
