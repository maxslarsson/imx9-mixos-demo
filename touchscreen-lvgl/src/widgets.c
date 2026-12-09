#include "ui.h"

#define SEG_W 172
#define SEG_H 46
#define BAR_W 160
#define KNOB 10

lv_obj_t *box(lv_obj_t *parent, int32_t x, int32_t y, int32_t w, int32_t h)
{
    lv_obj_t *obj = lv_obj_create(parent);
    lv_obj_remove_style_all(obj);
    lv_obj_set_scrollable(obj, false);
    lv_obj_set_clickable(obj, false);
    lv_obj_set_pos(obj, x, y);
    lv_obj_set_size(obj, w, h);
    return obj;
}

lv_obj_t *solid(lv_obj_t *parent, int32_t x, int32_t y, int32_t w, int32_t h, lv_color_t color)
{
    lv_obj_t *obj = box(parent, x, y, w, h);
    lv_obj_set_style_radius(obj, LV_RADIUS_CIRCLE, 0);
    lv_obj_set_style_bg_color(obj, color, 0);
    lv_obj_set_style_bg_opa(obj, LV_OPA_COVER, 0);
    return obj;
}

void glass(lv_obj_t *obj, int fill_pct, int rim_pct)
{
    lv_obj_set_style_bg_color(obj, lv_color_white(), 0);
    lv_obj_set_style_bg_opa(obj, PCT(fill_pct), 0);
    lv_obj_set_style_border_color(obj, lv_color_white(), 0);
    lv_obj_set_style_border_opa(obj, PCT(rim_pct), 0);
    lv_obj_set_style_border_width(obj, 1, 0);
}

void shadow(lv_obj_t *obj, int pct, int32_t width, int32_t offset_y)
{
    lv_obj_set_style_shadow_color(obj, lv_color_black(), 0);
    lv_obj_set_style_shadow_opa(obj, PCT(pct), 0);
    lv_obj_set_style_shadow_width(obj, width, 0);
    lv_obj_set_style_shadow_offset_y(obj, offset_y, 0);
}

lv_obj_t *text(lv_obj_t *parent, const lv_font_t *font, lv_color_t color, align_t align, int32_t x, int32_t baseline,
               const char *str)
{
    /* Centred and right-aligned text gets a wide fixed box and aligns itself inside it. */
    static const int32_t wide = 600;
    static const lv_text_align_t text_align[] = {LV_TEXT_ALIGN_LEFT, LV_TEXT_ALIGN_CENTER, LV_TEXT_ALIGN_RIGHT};
    static const int32_t box_left[] = {0, wide / 2, wide};

    lv_obj_t *label = lv_label_create(parent);
    lv_label_set_text(label, str);
    lv_obj_set_style_text_font(label, font, 0);
    lv_obj_set_style_text_color(label, color, 0);
    if (align != ALIGN_LEFT) {
        lv_obj_set_width(label, wide);
        lv_obj_set_style_text_align(label, text_align[align], 0);
    }
    lv_obj_set_pos(label, x - box_left[align], baseline - (font->line_height - font->base_line));
    return label;
}

int32_t cap_center_baseline(const lv_font_t *font, int32_t height)
{
    lv_font_glyph_dsc_t glyph;
    lv_font_get_glyph_dsc(font, &glyph, 'H', 0);
    return (height + glyph.box_h + 1) / 2;
}

lv_obj_t *glass_card(lv_obj_t *parent, int32_t x, int32_t y, int32_t w, int32_t h)
{
    lv_obj_t *card = box(parent, x, y, w, h);
    glass(card, 45, 70);
    shadow(card, 6, 24, 6);
    lv_obj_set_style_radius(card, 30, 0);
    return card;
}

lv_obj_t *field_label(lv_obj_t *card, align_t align, int32_t x, int32_t baseline, const char *str)
{
    return text(card, &font_inter_22, COLOR_TEXT_2, align, x, baseline, str);
}

lv_obj_t *big_value(lv_obj_t *card, int32_t x, int32_t baseline, const char *str)
{
    return text(card, &font_inter_56, COLOR_TEXT, ALIGN_LEFT, x, baseline, str);
}

lv_obj_t *row_pill(lv_obj_t *parent, int32_t y, const char *label, const char *value)
{
    lv_obj_t *pill = glass_card(parent, 40, y, 300, 70);
    lv_obj_set_style_radius(pill, LV_RADIUS_CIRCLE, 0);
    text(pill, &font_inter_22, COLOR_TEXT_2, ALIGN_LEFT, 24, cap_center_baseline(&font_inter_22, 70), label);
    text(pill, &font_inter_32, COLOR_TEXT, ALIGN_RIGHT, 300 - 30, cap_center_baseline(&font_inter_32, 70), value);
    return pill;
}

void dot_meter(lv_obj_t *parent, int32_t x, int32_t cy, int pct)
{
    int filled = (pct + 5) / 10;
    for (int i = 0; i < 10; i++) {
        solid(parent, x + i * 14, cy - 4, 9, 9, i < filled ? COLOR_ICON : COLOR_DOT_OFF);
    }
}

/* The switch's children are: 0 the dark knob, 1 the "On" label, 2 the "Off" label. */
static void segmented_show(lv_obj_t *track, bool on)
{
    lv_obj_t *knob = lv_obj_get_child(track, 0);
    animate(knob, set_x, lv_obj_get_x(knob), on ? 0 : SEG_W / 2, 150, 0, lv_anim_path_ease_out);
    for (int i = 0; i < 2; i++) {
        lv_obj_t *label = lv_obj_get_child(track, 1 + i);
        bool selected = (i == 0) == on;
        lv_obj_set_style_text_font(label, selected ? &font_inter_semibold_24 : &font_inter_24, 0);
        lv_obj_set_style_text_color(label, selected ? lv_color_white() : COLOR_TEXT_3, 0);
    }
}

static void segmented_clicked(lv_event_t *e)
{
    lv_obj_t *track = lv_event_get_current_target_obj(e);
    bool *value = lv_event_get_user_data(e);
    lv_point_t finger;
    lv_area_t area;
    lv_indev_get_point(lv_indev_active(), &finger);
    lv_obj_get_coords(track, &area);

    bool on = finger.x < area.x1 + SEG_W / 2; /* the left half is "On" */
    if (on != *value) {
        *value = on;
        segmented_show(track, on);
        lv_obj_send_event(track, LV_EVENT_VALUE_CHANGED, NULL);
    }
}

lv_obj_t *segmented(lv_obj_t *parent, int32_t x, int32_t y, bool *value)
{
    lv_obj_t *track = box(parent, x, y, SEG_W, SEG_H);
    lv_obj_set_style_radius(track, LV_RADIUS_CIRCLE, 0);
    glass(track, 35, 70);
    lv_obj_set_clickable(track, true);
    lv_obj_add_event_cb(track, segmented_clicked, LV_EVENT_CLICKED, value);

    solid(track, *value ? 0 : SEG_W / 2, 0, SEG_W / 2, SEG_H, COLOR_INK);
    int32_t baseline = cap_center_baseline(&font_inter_24, SEG_H);
    text(track, &font_inter_24, COLOR_TEXT_3, ALIGN_CENTER, SEG_W / 4, baseline, "On");
    text(track, &font_inter_24, COLOR_TEXT_3, ALIGN_CENTER, SEG_W * 3 / 4, baseline, "Off");
    segmented_show(track, *value);
    return track;
}

/* The value in 0..1 under the finger on a BAR_W track whose marker is `marker` px wide. */
static float value_under_finger(lv_obj_t *track, int32_t marker)
{
    lv_point_t finger;
    lv_area_t area;
    lv_indev_get_point(lv_indev_active(), &finger);
    lv_obj_get_coords(track, &area);
    float v = (float)(finger.x - area.x1 - marker / 2) / (BAR_W - marker);
    return v < 0 ? 0 : v > 1 ? 1 : v;
}

static void brightness_dragged(lv_event_t *e)
{
    lv_obj_t *track = lv_event_get_current_target_obj(e);
    float *value = lv_event_get_user_data(e);
    *value = value_under_finger(track, 0);
    lv_obj_set_width(lv_obj_get_child(track, 0), (int32_t)(*value * BAR_W + 0.5f));
}

lv_obj_t *brightness_bar(lv_obj_t *parent, int32_t cx, int32_t y, float *value, bool on)
{
    lv_obj_t *track = solid(parent, cx - BAR_W / 2, y, BAR_W, 8, COLOR_TRACK);
    lv_obj_set_clickable(track, true);
    lv_obj_set_ext_click_area(track, 16);
    lv_obj_add_event_cb(track, brightness_dragged, LV_EVENT_PRESSING, value);
    return solid(track, 0, 0, (int32_t)(*value * BAR_W + 0.5f), 8, on ? COLOR_TEXT : COLOR_TRACK);
}

static void slider_dragged(lv_event_t *e)
{
    lv_obj_t *track = lv_event_get_current_target_obj(e);
    float *value = lv_event_get_user_data(e);
    *value = value_under_finger(track, KNOB);
    lv_obj_set_x(lv_obj_get_child(track, 0), (int32_t)(*value * (BAR_W - KNOB)));
}

lv_obj_t *color_slider(lv_obj_t *parent, int32_t cx, int32_t cy, float *value)
{
    lv_obj_t *track = solid(parent, cx - BAR_W / 2, cy - 3, BAR_W, 6, COLOR_TRACK);
    lv_obj_set_overflow_visible(track, true); /* the knob is taller than the track */
    lv_obj_set_clickable(track, true);
    lv_obj_set_ext_click_area(track, 16);
    lv_obj_add_event_cb(track, slider_dragged, LV_EVENT_PRESSING, value);
    solid(track, (int32_t)(*value * (BAR_W - KNOB)), (6 - KNOB) / 2, KNOB, KNOB, COLOR_TEXT);
    return track;
}

lv_obj_t *ink_button(lv_obj_t *parent, int32_t x, int32_t y, int32_t w, int32_t h, const char *str)
{
    lv_obj_t *button = solid(parent, x, y, w, h, COLOR_INK);
    lv_obj_set_clickable(button, true);
    lv_obj_set_style_bg_opa(button, PCT(75), LV_STATE_PRESSED);
    text(button, &font_inter_semibold_24, lv_color_white(), ALIGN_CENTER, w / 2,
         cap_center_baseline(&font_inter_semibold_24, h), str);
    return button;
}

void animate(void *obj, lv_anim_exec_xcb_t exec, int32_t from, int32_t to, uint32_t ms, uint32_t delay,
             lv_anim_path_cb_t path)
{
    lv_anim_t a;
    lv_anim_init(&a);
    lv_anim_set_var(&a, obj);
    lv_anim_set_exec_cb(&a, exec);
    lv_anim_set_values(&a, from, to);
    lv_anim_set_duration(&a, ms);
    lv_anim_set_delay(&a, delay);
    lv_anim_set_path_cb(&a, path ? path : lv_anim_path_linear);
    lv_anim_set_bezier3_param(&a, LV_BEZIER_VAL_FLOAT(0.4f), 0, LV_BEZIER_VAL_FLOAT(0.2f), LV_BEZIER_VAL_FLOAT(1.0f));
    lv_anim_set_early_apply(&a, true);
    lv_anim_start(&a);
}

void fade_out_and_delete(lv_obj_t *obj, uint32_t ms)
{
    animate(obj, set_opa, lv_obj_get_style_opa(obj, 0), LV_OPA_TRANSP, ms, 0, NULL);
    lv_obj_delete_delayed(obj, ms);
}

void set_x(void *obj, int32_t v)
{
    lv_obj_set_x(obj, v);
}

void set_opa(void *obj, int32_t v)
{
    lv_obj_set_style_opa(obj, (lv_opa_t)v, 0);
}

void set_text_opa(void *obj, int32_t v)
{
    lv_obj_set_style_text_opa(obj, (lv_opa_t)v, 0);
}

void set_translate_x(void *obj, int32_t v)
{
    lv_obj_set_style_translate_x(obj, v, 0);
}
