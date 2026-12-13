// C API over DigitalKhatt's HarfBuzz fork for Dart FFI.
//
// Shapes one mushaf line (optionally justified to a width, with the font's
// tajweed feature) and returns, per glyph: id, advances/offsets, tatweel
// stretch and colour. Draws a glyph outline with its stretch applied as
// variable-font coordinates.
//
// The engine holds one font at a time and is not thread-safe: call it from a
// single isolate.
#ifndef DK_MUSHAF_H_
#define DK_MUSHAF_H_

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#if defined(_WIN32)
#define DK_EXPORT __declspec(dllexport)
#else
#define DK_EXPORT __attribute__((visibility("default"))) __attribute__((used))
#endif

typedef struct DkGlyph {
  uint32_t gid;
  int32_t x_advance;
  int32_t x_offset;
  int32_t y_offset;
  double left_tatweel;
  double right_tatweel;
  // 0xRRGGBBAA tajweed colour; 0 means default ink.
  uint32_t rgba;
  uint32_t cluster;
} DkGlyph;

// Loads a font from a file. Returns units per em, or -1 on failure.
DK_EXPORT int dk_init(const char *font_path);

// Loads a font from bytes in memory (the bytes are copied). Returns units per
// em, or -1 on failure.
DK_EXPORT int dk_init_memory(const uint8_t *data, int length);

// Shapes one line into `out`, in visual (left-to-right) glyph order. Returns
// the glyph count, or -needed if `cap` is too small, or 0 if no font is
// loaded. line_width <= 0 means no justification.
DK_EXPORT int dk_shape_line(const char *utf8, int line_width, int tajweed,
                            DkGlyph *out, int cap);

// Writes the glyph outline as 7-float records [op, a, b, c, d, e, f]
// (op 0 move, 1 line, 2 quad, 3 cubic, 4 close), in font units, y up.
// Returns the float count, or -1 if `cap` is too small or no font is loaded.
DK_EXPORT int dk_glyph_path(uint32_t gid, double left_tatweel,
                            double right_tatweel, float *out, int cap);

#ifdef __cplusplus
}  // extern "C"
#endif

#endif  // DK_MUSHAF_H_
