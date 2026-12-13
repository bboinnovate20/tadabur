// Implementation of dk_mushaf.h. Modelled on DigitalKhatt/mushaf-android
// app/src/main/cpp/text-rendering.cpp (MIT).
#include "dk_mushaf.h"

#include <hb-ot.h>
#include <hb.h>

#include <cmath>

namespace {

hb_face_t *g_face = nullptr;
hb_font_t *g_font = nullptr;
hb_draw_funcs_t *g_draw = nullptr;
hb_language_t g_lang;
hb_feature_t g_features[1];

struct PathSink {
  float *out;
  int cap;
  int n;
  bool overflow;
  void push(float op, float a = 0, float b = 0, float c = 0, float d = 0,
            float e = 0, float f = 0) {
    if (n + 7 > cap) {
      overflow = true;
      return;
    }
    float *p = out + n;
    p[0] = op;
    p[1] = a;
    p[2] = b;
    p[3] = c;
    p[4] = d;
    p[5] = e;
    p[6] = f;
    n += 7;
  }
};

void move_to(hb_draw_funcs_t *, void *d, hb_draw_state_t *, float x, float y,
             void *) {
  static_cast<PathSink *>(d)->push(0, x, y);
}
void line_to(hb_draw_funcs_t *, void *d, hb_draw_state_t *, float x, float y,
             void *) {
  static_cast<PathSink *>(d)->push(1, x, y);
}
void quad_to(hb_draw_funcs_t *, void *d, hb_draw_state_t *, float cx, float cy,
             float x, float y, void *) {
  static_cast<PathSink *>(d)->push(2, cx, cy, x, y);
}
void cubic_to(hb_draw_funcs_t *, void *d, hb_draw_state_t *, float c1x,
              float c1y, float c2x, float c2y, float x, float y, void *) {
  static_cast<PathSink *>(d)->push(3, c1x, c1y, c2x, c2y, x, y);
}
void close_path(hb_draw_funcs_t *, void *d, hb_draw_state_t *, void *) {
  static_cast<PathSink *>(d)->push(4);
}

void release_font() {
  if (g_font) hb_font_destroy(g_font);
  if (g_face) hb_face_destroy(g_face);
  g_font = nullptr;
  g_face = nullptr;
}

int init_blob(hb_blob_t *blob) {
  release_font();
  g_face = hb_face_create(blob, 0);
  hb_blob_destroy(blob);
  g_font = hb_font_create(g_face);
  const unsigned upem = hb_face_get_upem(g_face);
  hb_font_set_scale(g_font, upem, upem);
  g_lang = hb_language_from_string("ar", -1);
  g_features[0] = {HB_TAG('t', 'j', 'w', 'd'), 1, 0, (unsigned)-1};
  if (!g_draw) {
    g_draw = hb_draw_funcs_create();
    hb_draw_funcs_set_move_to_func(g_draw, move_to, nullptr, nullptr);
    hb_draw_funcs_set_line_to_func(g_draw, line_to, nullptr, nullptr);
    hb_draw_funcs_set_quadratic_to_func(g_draw, quad_to, nullptr, nullptr);
    hb_draw_funcs_set_cubic_to_func(g_draw, cubic_to, nullptr, nullptr);
    hb_draw_funcs_set_close_path_func(g_draw, close_path, nullptr, nullptr);
    hb_draw_funcs_make_immutable(g_draw);
  }
  return (int)upem;
}

}  // namespace

extern "C" {

int dk_init(const char *font_path) {
  hb_blob_t *blob = hb_blob_create_from_file_or_fail(font_path);
  if (!blob) return -1;
  return init_blob(blob);
}

int dk_init_memory(const uint8_t *data, int length) {
  hb_blob_t *blob = hb_blob_create_or_fail(
      (const char *)data, length, HB_MEMORY_MODE_DUPLICATE, nullptr, nullptr);
  if (!blob) return -1;
  return init_blob(blob);
}

int dk_shape_line(const char *utf8, int line_width, int tajweed, DkGlyph *out,
                  int cap) {
  if (!g_font) return 0;
  g_features[0].value = tajweed ? 1 : 0;
  hb_buffer_t *buf = hb_buffer_create();
  hb_buffer_set_direction(buf, HB_DIRECTION_RTL);
  hb_buffer_set_script(buf, HB_SCRIPT_ARABIC);
  hb_buffer_set_language(buf, g_lang);
  hb_buffer_add_utf8(buf, utf8, -1, 0, -1);
  if (line_width > 0) hb_buffer_set_justify(buf, line_width);
  hb_shape(g_font, buf, g_features, 1);
  unsigned count = 0;
  hb_glyph_info_t *info = hb_buffer_get_glyph_infos(buf, &count);
  hb_glyph_position_t *pos = hb_buffer_get_glyph_positions(buf, &count);
  if ((int)count > cap) {
    hb_buffer_destroy(buf);
    return -(int)count;
  }
  for (unsigned i = 0; i < count; i++) {
    DkGlyph &g = out[i];
    g.gid = info[i].codepoint;
    g.x_advance = pos[i].x_advance;
    g.x_offset = pos[i].x_offset;
    g.y_offset = pos[i].y_offset;
    g.cluster = info[i].cluster;
    g.left_tatweel = info[i].lefttatweel;
    g.right_tatweel = info[i].righttatweel;
    g.rgba = 0;
    // Same rule as DigitalKhatt/mushaf-android: tajweed colour lookups start
    // at index 152 in this font, and the colour is packed in base_codepoint.
    if (tajweed && pos[i].lookup_index >= 152) {
      const uint32_t b = pos[i].base_codepoint;
      g.rgba = (b & 0xFFFFFF00u) | 0xFFu;
    }
  }
  hb_buffer_destroy(buf);
  return (int)count;
}

int dk_glyph_path(uint32_t gid, double left_tatweel, double right_tatweel,
                  float *out, int cap) {
  if (!g_font) return -1;
  int coords[2] = {(int)lround(left_tatweel * 16384.0),
                   (int)lround(right_tatweel * 16384.0)};
  const bool stretched = coords[0] || coords[1];
  if (stretched) hb_font_set_var_coords_normalized(g_font, coords, 2);
  PathSink sink{out, cap, 0, false};
  hb_font_draw_glyph(g_font, gid, g_draw, &sink);
  if (stretched) hb_font_set_var_coords_normalized(g_font, nullptr, 0);
  return sink.overflow ? -1 : sink.n;
}

}  // extern "C"
