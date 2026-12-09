/* Everything is placed by hand on a 1280x800 canvas, without LVGL layouts or themes. */
#pragma once

#include <stdbool.h>

#include "fonts.h"
#include "lvgl.h"

/* ---- Screens (app.c moves between them, screens.c fills them) ---- */

typedef enum {
    SCREEN_HOME,
    SCREEN_AIR,
    SCREEN_POWER,
    SCREEN_LIGHTS,
    SCREEN_WATER,
    SCREEN_LEVELING,
    SCREEN_ALL_INFO,
    SCREEN_COUNT,
} screen_t;

typedef struct {
    const char *title;               /* NULL on Home, which shows the unit serial instead */
    void (*build)(lv_obj_t *parent); /* fills the left column, or the whole overlay for All Info */
} screen_desc_t;

extern const screen_desc_t screens[SCREEN_COUNT];

void app_create(void);
void app_go(screen_t screen);
void app_back(void);           /* leaves All Info for the screen under it */
void app_house_refresh(void);  /* shows the house render that matches the lights */

/* ---- State: the mock values the on-screen controls change ---- */

typedef struct {
    bool on;
    float brightness; /* 0..1 */
    float color;      /* 0..1 */
} light_t;

typedef struct {
    bool hvac_on;
    bool stove_outlets_on;
    bool solar_charging_on;
    light_t main_light;
    light_t bathroom_light;
    bool pump_on;
    bool heater_on;
} state_t;

extern state_t state;

/* ---- Colours ---- */

#define COLOR_BG lv_color_hex(0xF2F2F4)
#define COLOR_TEXT lv_color_hex(0x1C1C1E)
#define COLOR_TEXT_2 lv_color_hex(0x8E8E93)
#define COLOR_TEXT_3 lv_color_hex(0xA1A1A6)
#define COLOR_INK lv_color_hex(0x111111)
#define COLOR_ICON lv_color_hex(0x2C2C2E)
#define COLOR_LABEL lv_color_hex(0x3A3A3C)
#define COLOR_TRACK lv_color_hex(0xE5E5EA)
#define COLOR_DOT_OFF lv_color_hex(0xD1D1D6)
#define COLOR_SELECTED lv_color_hex(0x141416)

/* An opacity given in percent. */
#define PCT(p) (LV_OPA_COVER * (p) / 100)

/* ---- Widgets ---- */

typedef enum { ALIGN_LEFT, ALIGN_CENTER, ALIGN_RIGHT } align_t;

/* No padding, scrolling or clicks. */
lv_obj_t *box(lv_obj_t *parent, int32_t x, int32_t y, int32_t w, int32_t h);

/* A filled rectangle with fully rounded ends: dots, knobs, tracks, pill buttons. */
lv_obj_t *solid(lv_obj_t *parent, int32_t x, int32_t y, int32_t w, int32_t h, lv_color_t color);

/* Frosted glass: a translucent white fill with a white rim. */
void glass(lv_obj_t *obj, int fill_pct, int rim_pct);
void shadow(lv_obj_t *obj, int pct, int32_t width, int32_t offset_y);

/* x is the left edge, centre or right edge, depending on align. */
lv_obj_t *text(lv_obj_t *parent, const lv_font_t *font, lv_color_t color, align_t align, int32_t x, int32_t baseline,
               const char *str);

/* The baseline that centres a font's capital letters in a box `height` tall. */
int32_t cap_center_baseline(const lv_font_t *font, int32_t height);

lv_obj_t *glass_card(lv_obj_t *parent, int32_t x, int32_t y, int32_t w, int32_t h);
lv_obj_t *field_label(lv_obj_t *card, align_t align, int32_t x, int32_t baseline, const char *str);
lv_obj_t *big_value(lv_obj_t *card, int32_t x, int32_t baseline, const char *str);

/* A 300x70 glass pill at the left column's x, with a label and a right-aligned value. */
lv_obj_t *row_pill(lv_obj_t *parent, int32_t y, const char *label, const char *value);

/* Ten dots, filled in proportion to pct. */
void dot_meter(lv_obj_t *parent, int32_t x, int32_t cy, int pct);

/* An On | Off switch 172x46 bound to *value. Sends LV_EVENT_VALUE_CHANGED after each flip. */
lv_obj_t *segmented(lv_obj_t *parent, int32_t x, int32_t y, bool *value);

/* A 160-wide bar centred on cx that a drag fills, bound to *value. Returns the fill. */
lv_obj_t *brightness_bar(lv_obj_t *parent, int32_t cx, int32_t y, float *value, bool on);

/* A 160-wide track centred on cx with a draggable knob, bound to *value. */
lv_obj_t *color_slider(lv_obj_t *parent, int32_t cx, int32_t cy, float *value);

/* A dark pill button with white text. */
lv_obj_t *ink_button(lv_obj_t *parent, int32_t x, int32_t y, int32_t w, int32_t h, const char *str);

/* Replaces any animation already running on obj; a NULL path is linear. */
void animate(void *obj, lv_anim_exec_xcb_t exec, int32_t from, int32_t to, uint32_t ms, uint32_t delay,
             lv_anim_path_cb_t path);

/* Fades obj out, then deletes it. */
void fade_out_and_delete(lv_obj_t *obj, uint32_t ms);

/* Setters for animate(). */
void set_x(void *obj, int32_t v);
void set_opa(void *obj, int32_t v);
void set_text_opa(void *obj, int32_t v);
void set_translate_x(void *obj, int32_t v);
