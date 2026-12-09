/* The shell: house and hotspots, status bar, music pill, and moving between screens. */
#include <stdio.h>

#include "house.h"
#include "lvgl_private.h" /* for lv_image_decoder_dsc_t */
#include "ui.h"

#define SERIAL "SN #0002"
#define DATE "September 23"
#define MUSIC_TITLE "Got It Bad"
#define MUSIC_PROGRESS 0.05f

/* The 750x740 render sits at x 268 on Home and moves 185 px right on detail screens. */
#define HOUSE_W 750
#define HOUSE_H 740
#define HOUSE_Y 32
#define HOUSE_X_HOME 268
#define HOUSE_X_DETAIL (HOUSE_X_HOME + 185)
#define HOTSPOT_SIZE 96
#define HOTSPOT_COUNT 5

/* Circle centres as fractions of the render, from house/hotspots.json. */
static const struct {
    const char *label;
    const char *icon;
    float fx, fy;
    screen_t opens;
} hotspots[HOTSPOT_COUNT] = {
    {"Air", ICON_WIND, HOUSE_HOTSPOT_AIR, SCREEN_AIR},
    {"Lights", ICON_LIGHTBULB, HOUSE_HOTSPOT_LIGHTS, SCREEN_LIGHTS},
    {"Water", ICON_DROPLET, HOUSE_HOTSPOT_WATER, SCREEN_WATER},
    {"Power", ICON_ZAP, HOUSE_HOTSPOT_POWER, SCREEN_POWER},
    {"Leveling", ICON_SCALE, HOUSE_HOTSPOT_LEVELING, SCREEN_LEVELING},
};

/* [main light][bath light] renders, decoded at start so switching is instant. */
static const char *const house_files[2][2] = {
    {"main-off_bath-off.png", "main-off_bath-on.png"},
    {"main-on_bath-off.png", "main-on_bath-on.png"},
};
static lv_draw_buf_t *house_renders[2][2];

static struct {
    screen_t screen;
    screen_t under_all_info;
    int clock_minutes; /* since midnight */
    lv_obj_t *root;
    lv_obj_t *title;
    lv_obj_t *clock;
    lv_obj_t *house;
    lv_obj_t *house_image;
    lv_obj_t *hotspot[HOTSPOT_COUNT];
    lv_obj_t *music;
    lv_obj_t *all_info_link;
    lv_obj_t *column;  /* the current detail screen's cards, or NULL on Home */
    lv_obj_t *overlay; /* All Info, or NULL */
} ui = {.clock_minutes = 12 * 60 + 22};

static lv_draw_buf_t *load_png(const char *name)
{
    char path[512];
    snprintf(path, sizeof path, "A:%s/%s", ASSET_DIR, name);
    lv_image_decoder_dsc_t dsc;
    if (lv_image_decoder_open(&dsc, path, NULL) != LV_RESULT_OK) {
        LV_LOG_ERROR("cannot decode %s", path);
        return NULL;
    }
    lv_draw_buf_t *buf = lv_draw_buf_dup(dsc.decoded);
    lv_image_decoder_close(&dsc);
    return buf;
}

void app_house_refresh(void)
{
    lv_image_set_src(ui.house_image, house_renders[state.main_light.on][state.bathroom_light.on]);
}

/* Frosted glass hotspots that turn dark while their screen is open. */
static void style_hotspot(lv_obj_t *obj, int fill_pct)
{
    static const lv_style_prop_t fading[] = {LV_STYLE_BG_COLOR, LV_STYLE_BG_OPA, LV_STYLE_TEXT_COLOR, 0};
    static const lv_style_transition_dsc_t fade = {.props = fading, .path_xcb = lv_anim_path_linear, .time = 150};

    glass(obj, fill_pct, 60);
    shadow(obj, 8, 14, 4);
    lv_obj_set_style_radius(obj, LV_RADIUS_CIRCLE, 0);
    lv_obj_set_style_blur_backdrop(obj, true, 0);
    lv_obj_set_style_blur_radius(obj, 14, 0);
    lv_obj_set_style_text_color(obj, COLOR_ICON, 0);
    lv_obj_set_style_transition(obj, &fade, 0);
    lv_obj_set_style_bg_opa(obj, PCT(50), LV_STATE_PRESSED);
    lv_obj_set_style_bg_color(obj, COLOR_SELECTED, LV_STATE_CHECKED);
    lv_obj_set_style_bg_opa(obj, PCT(88), LV_STATE_CHECKED);
    lv_obj_set_style_text_color(obj, lv_color_white(), LV_STATE_CHECKED);
}

static void hotspot_clicked(lv_event_t *e)
{
    screen_t opens = (screen_t)(intptr_t)lv_event_get_user_data(e);
    app_go(opens == ui.screen ? SCREEN_HOME : opens);
}

static void house_clicked(lv_event_t *e)
{
    LV_UNUSED(e);
    app_go(SCREEN_HOME);
}

static void house_create(void)
{
    for (int main_on = 0; main_on < 2; main_on++) {
        for (int bath_on = 0; bath_on < 2; bath_on++) {
            house_renders[main_on][bath_on] = load_png(house_files[main_on][bath_on]);
        }
    }
    ui.house = box(ui.root, HOUSE_X_HOME, HOUSE_Y, HOUSE_W, HOUSE_H);
    lv_obj_set_clickable(ui.house, true);
    lv_obj_add_event_cb(ui.house, house_clicked, LV_EVENT_CLICKED, NULL);
    ui.house_image = lv_image_create(ui.house);
    app_house_refresh();

    for (int h = 0; h < HOTSPOT_COUNT; h++) {
        void *opens = (void *)(intptr_t)hotspots[h].opens;
        int32_t cx = (int32_t)(hotspots[h].fx * HOUSE_W);
        int32_t cy = (int32_t)(hotspots[h].fy * HOUSE_H);

        lv_obj_t *circle = box(ui.house, cx - HOTSPOT_SIZE / 2, cy - HOTSPOT_SIZE / 2, HOTSPOT_SIZE, HOTSPOT_SIZE);
        style_hotspot(circle, 28);
        lv_obj_set_clickable(circle, true);
        lv_obj_add_event_cb(circle, hotspot_clicked, LV_EVENT_CLICKED, opens);
        lv_obj_t *icon = lv_label_create(circle);
        lv_label_set_text(icon, hotspots[h].icon);
        lv_obj_set_style_text_font(icon, &font_icons_32, 0);
        lv_obj_center(icon);
        ui.hotspot[h] = circle;

        /* Tinted more so the label reads over the dark render. */
        lv_obj_t *pill = box(ui.house, 0, 0, LV_SIZE_CONTENT, 44);
        style_hotspot(pill, 45);
        lv_obj_set_style_pad_hor(pill, 16, 0);
        lv_obj_set_clickable(pill, true);
        lv_obj_add_event_cb(pill, hotspot_clicked, LV_EVENT_CLICKED, opens);
        text(pill, &font_inter_24, COLOR_LABEL, ALIGN_LEFT, 0, cap_center_baseline(&font_inter_24, 44), hotspots[h].label);
        lv_obj_update_layout(pill); /* to learn its width */
        lv_obj_set_pos(pill, cx - lv_obj_get_width(pill) / 2, cy + 60);
    }
}

static void clock_tick(lv_timer_t *timer)
{
    if (timer) {
        ui.clock_minutes = (ui.clock_minutes + 1) % (24 * 60);
    }
    lv_label_set_text_fmt(ui.clock, DATE "  %02d:%02d", ui.clock_minutes / 60, ui.clock_minutes % 60);
}

/* An icon whose vertical centre is at y 45 and whose right edge is at `right`. */
static void status_icon(const lv_font_t *font, const char *icon, int32_t right)
{
    text(ui.root, font, COLOR_TEXT_2, ALIGN_RIGHT, right, 45 + font->line_height / 2 - font->base_line, icon);
}

/* Top right, right to left: moon, wifi, date and time. */
static void status_bar_create(void)
{
    status_icon(&font_icons_16, ICON_MOON, 1250);
    status_icon(&font_icons_18, ICON_WIFI, 1250 - 16 - 14);
    ui.clock = text(ui.root, &font_inter_24, COLOR_TEXT_2, ALIGN_RIGHT, 1250 - 16 - 14 - 18 - 14, 54, "");
    clock_tick(NULL);
    lv_timer_create(clock_tick, 60 * 1000, NULL);
}

/* Bottom left on Home: a now-playing pill with a static progress bar. */
static void music_create(void)
{
    ui.music = box(ui.root, 40, 699, 440, 56);
    lv_obj_set_style_radius(ui.music, LV_RADIUS_CIRCLE, 0);
    glass(ui.music, 35, 60);

    text(ui.music, &font_inter_24, COLOR_TEXT_2, ALIGN_LEFT, 27, cap_center_baseline(&font_inter_24, 56), "Music ›");
    lv_obj_t *title = text(ui.music, &font_inter_32, COLOR_LABEL, ALIGN_LEFT, 143,
                           cap_center_baseline(&font_inter_32, 56), MUSIC_TITLE);
    lv_obj_set_size(title, 150, font_inter_32.line_height);
    lv_label_set_long_mode(title, LV_LABEL_LONG_MODE_DOTS);

    int32_t knob_x = 308 + (int32_t)(MUSIC_PROGRESS * (120 - 12));
    solid(ui.music, 308, 25, 120, 6, COLOR_TRACK);
    solid(ui.music, 308, 25, knob_x - 308 + 6, 6, COLOR_TEXT);
    solid(ui.music, knob_x, 22, 12, 12, COLOR_TEXT);
}

static void all_info_clicked(lv_event_t *e)
{
    LV_UNUSED(e);
    app_go(SCREEN_ALL_INFO);
}

void app_create(void)
{
    ui.root = lv_screen_active();
    lv_obj_set_style_bg_color(ui.root, COLOR_BG, 0);
    lv_obj_set_style_bg_opa(ui.root, LV_OPA_COVER, 0);
    lv_obj_set_scrollable(ui.root, false);

    house_create();
    music_create();
    ui.title = text(ui.root, &font_inter_40, COLOR_TEXT, ALIGN_LEFT, 32, 60, SERIAL);
    lv_obj_set_style_text_opa(ui.title, PCT(85), 0);
    status_bar_create();

    /* Bottom right, shown only on detail screens. */
    ui.all_info_link = text(ui.root, &font_inter_22, COLOR_TEXT_2, ALIGN_LEFT, 0, 0, "All Info ›");
    lv_obj_align(ui.all_info_link, LV_ALIGN_BOTTOM_RIGHT, -32, -36);
    lv_obj_set_style_text_opa(ui.all_info_link, LV_OPA_TRANSP, 0);
    lv_obj_set_ext_click_area(ui.all_info_link, 16);
    lv_obj_add_event_cb(ui.all_info_link, all_info_clicked, LV_EVENT_CLICKED, NULL);
}

void app_go(screen_t next)
{
    if (next == ui.screen) {
        return;
    }

    if (next == SCREEN_ALL_INFO) {
        ui.under_all_info = ui.screen;
        ui.screen = next;
        ui.overlay = box(ui.root, 0, 0, 1280, 800);
        lv_obj_set_clickable(ui.overlay, true); /* swallows taps meant for what is underneath */
        lv_obj_set_style_bg_color(ui.overlay, COLOR_BG, 0);
        lv_obj_set_style_bg_opa(ui.overlay, LV_OPA_COVER, 0);
        screens[next].build(ui.overlay);
        animate(ui.overlay, set_opa, LV_OPA_TRANSP, LV_OPA_COVER, 250, 0, NULL);
        return;
    }
    if (ui.screen == SCREEN_ALL_INFO) {
        fade_out_and_delete(ui.overlay, 250);
        ui.overlay = NULL;
        ui.screen = ui.under_all_info;
        if (next == ui.screen) {
            return;
        }
    }

    bool was_home = ui.screen == SCREEN_HOME;
    bool home = next == SCREEN_HOME;
    ui.screen = next;

    lv_label_set_text(ui.title, home ? SERIAL : screens[next].title);
    for (int h = 0; h < HOTSPOT_COUNT; h++) {
        lv_obj_set_checked(ui.hotspot[h], hotspots[h].opens == next);
    }

    /* A new column slides in from the left only when coming from Home. */
    if (ui.column) {
        fade_out_and_delete(ui.column, 150);
        ui.column = NULL;
    }
    if (!home) {
        ui.column = box(ui.root, 0, 0, 420, 800);
        screens[next].build(ui.column);
        uint32_t delay = was_home ? 60 : 0;
        animate(ui.column, set_opa, LV_OPA_TRANSP, LV_OPA_COVER, 220, delay, lv_anim_path_ease_out);
        if (was_home) {
            animate(ui.column, set_translate_x, -24, 0, 220, delay, lv_anim_path_ease_out);
        }
    }

    /* The music pill and All Info link trade places as the house slides. */
    if (was_home != home) {
        animate(ui.house, set_x, lv_obj_get_x(ui.house), home ? HOUSE_X_HOME : HOUSE_X_DETAIL, 260, 0,
                lv_anim_path_custom_bezier3);
        animate(ui.music, set_opa, lv_obj_get_style_opa(ui.music, 0), home ? LV_OPA_COVER : LV_OPA_TRANSP, 150,
                home ? 110 : 0, NULL);
        animate(ui.all_info_link, set_text_opa, lv_obj_get_style_text_opa(ui.all_info_link, 0),
                home ? LV_OPA_TRANSP : LV_OPA_COVER, 200, home ? 0 : 60, NULL);
        lv_obj_set_clickable(ui.all_info_link, !home);
    }
}

void app_back(void)
{
    app_go(ui.under_all_info);
}
