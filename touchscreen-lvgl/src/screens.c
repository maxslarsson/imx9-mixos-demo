/* Each screen's cards. Values are mock data; only switches and sliders change state. */
#include "ui.h"

#define COL_X 40
#define COL_W 300
#define PAD 28
#define MID (COL_W / 2)

state_t state = {
    .solar_charging_on = true,
    .main_light = {.on = true, .brightness = 1.0f, .color = 0.7f},
    .bathroom_light = {.on = true, .brightness = 1.0f, .color = 0.5f},
    .pump_on = true,
};

/* Two labelled values; meter_pct < 0 omits the dot meter. */
static void values_card(lv_obj_t *col, const char *label_1, const char *value_1, int meter_pct, const char *label_2,
                        const char *value_2)
{
    lv_obj_t *card = glass_card(col, COL_X, 85, COL_W, 290);
    field_label(card, ALIGN_LEFT, PAD, 52, label_1);
    big_value(card, PAD, 112, value_1);
    if (meter_pct >= 0) {
        dot_meter(card, PAD, 133, meter_pct);
    }
    field_label(card, ALIGN_LEFT, PAD, 187, label_2);
    big_value(card, PAD, 248, value_2);
}

/* A card with a label over an On | Off switch. */
static void toggle_card(lv_obj_t *col, int32_t y, int32_t h, const char *label, bool *value)
{
    lv_obj_t *card = glass_card(col, COL_X, y, COL_W, h);
    field_label(card, ALIGN_LEFT, PAD, 54, label);
    segmented(card, PAD, 80, value);
}

static void build_air(lv_obj_t *col)
{
    lv_obj_t *card = glass_card(col, COL_X, 85, COL_W, 385);
    field_label(card, ALIGN_LEFT, PAD, 54, "HVAC");
    segmented(card, PAD, 80, &state.hvac_on);
    field_label(card, ALIGN_LEFT, PAD, 166, "Temperature");
    big_value(card, PAD, 227, "65°F");
    field_label(card, ALIGN_LEFT, PAD, 280, "Humidity");
    big_value(card, PAD, 345, "46%");
    row_pill(col, 488, "VOC", "0");
    row_pill(col, 575, "CO2", "431");
}

static void build_power(lv_obj_t *col)
{
    values_card(col, "Battery", "66%", 66, "Source", "Solar");
    toggle_card(col, 390, 170, "Stove & Outlets", &state.stove_outlets_on);
    toggle_card(col, 575, 175, "Solar Charging", &state.solar_charging_on);
}

/* Kept so turning a light off can grey out its fill. */
static lv_obj_t *brightness_fill[2];

static void light_switched(lv_event_t *e)
{
    LV_UNUSED(e);
    lv_obj_set_style_bg_color(brightness_fill[0], state.main_light.on ? COLOR_TEXT : COLOR_TRACK, 0);
    lv_obj_set_style_bg_color(brightness_fill[1], state.bathroom_light.on ? COLOR_TEXT : COLOR_TRACK, 0);
    app_house_refresh();
}

static void light_card(lv_obj_t *col, int32_t y, int32_t h, const char *name, light_t *light, int index)
{
    lv_obj_t *card = glass_card(col, COL_X, y, COL_W, h);
    field_label(card, ALIGN_CENTER, MID, 52, name);
    lv_obj_t *on_off = segmented(card, MID - 86, 72, &light->on);
    lv_obj_add_event_cb(on_off, light_switched, LV_EVENT_VALUE_CHANGED, NULL);
    field_label(card, ALIGN_CENTER, MID, 165, "Brightness");
    brightness_fill[index] = brightness_bar(card, MID, 183, &light->brightness, light->on);
    field_label(card, ALIGN_CENTER, MID, 228, "Color");
    color_slider(card, MID, 250, &light->color);
}

static void build_lights(lv_obj_t *col)
{
    light_card(col, 85, 285, "Main", &state.main_light, 0);
    light_card(col, 385, 305, "Bathroom", &state.bathroom_light, 1);
}

static void build_water(lv_obj_t *col)
{
    values_card(col, "Fresh Tank", "78%", 78, "Grey Tank", "22%");
    lv_obj_t *card = glass_card(col, COL_X, 391, COL_W, 250);
    field_label(card, ALIGN_LEFT, PAD, 54, "Pump");
    segmented(card, PAD, 80, &state.pump_on);
    field_label(card, ALIGN_LEFT, PAD, 160, "Water Heater");
    segmented(card, PAD, 186, &state.heater_on);
    row_pill(col, 657, "Flow", "0.0 gpm");
}

static void build_leveling(lv_obj_t *col)
{
    values_card(col, "Pitch", "0.2°", -1, "Roll", "-0.4°");
    row_pill(col, 391, "Status", "Level");
    ink_button(col, COL_X + (COL_W - 210) / 2, 481, 210, 60, "Auto Level");
}

/* All Info: five telemetry cards, each a title over label / value rows `pitch` px apart. */
static const struct {
    const char *title;
    int32_t x, y, h, pitch;
    const char *rows[6][2];
} info_cards[] = {
    {"Summary", 40, 90, 340, 40,
     {{"Current In", "7.7 A"},
      {"Current Out", "23.9 A"},
      {"Net Current", "-16.2 A"},
      {"Power In", "204 W"},
      {"Power Out", "635 W"},
      {"Net Power", "-430 W"}}},
    {"Battery", 40, 445, 330, 44,
     {{"State of Charge", "66%"},
      {"Voltage", "26.6 V"},
      {"Current", "-16.2 A"},
      {"Min Cell Voltage", "3.32 V"},
      {"Max Cell Voltage", "3.32 V"}}},
    {"Solar Charger", 447, 90, 340, 40,
     {{"Output", "Connected"},
      {"Input Voltage", "135.5 V"},
      {"Input Power", "207 W"},
      {"Charge Current", "7.7 A"},
      {"State", "Bulk"},
      {"Yield Today", "1.2 kWh"}}},
    {"Grid Charger", 447, 445, 195, 44, {{"Output Voltage", "26.6 V"}, {"Charge Current", "0.0 A"}}},
    {"Inverter", 854, 90, 215, 40, {{"Input Voltage", "26.5 V"}, {"Output Voltage", "110 V"}, {"Load", "0 W"}}},
};

#define INFO_W 386

static void back_clicked(lv_event_t *e)
{
    LV_UNUSED(e);
    app_back();
}

static void build_all_info(lv_obj_t *overlay)
{
    for (size_t c = 0; c < sizeof info_cards / sizeof info_cards[0]; c++) {
        lv_obj_t *card = glass_card(overlay, info_cards[c].x, info_cards[c].y, INFO_W, info_cards[c].h);
        text(card, &font_inter_24, COLOR_TEXT_2, ALIGN_CENTER, INFO_W / 2, 50, info_cards[c].title);
        for (int r = 0; r < 6 && info_cards[c].rows[r][0]; r++) {
            int32_t baseline = 98 + r * info_cards[c].pitch;
            text(card, &font_inter_22, COLOR_TEXT_2, ALIGN_LEFT, 30, baseline, info_cards[c].rows[r][0]);
            text(card, &font_inter_22, COLOR_TEXT, ALIGN_RIGHT, INFO_W - 40, baseline, info_cards[c].rows[r][1]);
        }
    }

    lv_obj_t *compute = glass_card(overlay, 854, 320, INFO_W, 410);
    text(compute, &font_inter_24, COLOR_TEXT_2, ALIGN_CENTER, INFO_W / 2, 55, "Compute");
    lv_obj_t *note = text(compute, &font_inter_18, COLOR_TEXT_2, ALIGN_CENTER, INFO_W / 2, 98,
                          "Latch the computer's power so the body controller can't switch it off");
    lv_obj_set_x(note, 30);
    lv_obj_set_width(note, INFO_W - 60);
    lv_obj_set_style_text_line_space(note, 9, 0);
    lv_label_set_long_mode(note, LV_LABEL_LONG_MODE_WRAP);
    ink_button(compute, (INFO_W - 210) / 2, 193, 210, 60, "Latch Power");
    ink_button(compute, (INFO_W - 210) / 2, 302, 210, 60, "Reboot Device");

    /* Top left: "‹ All Info", tappable as one back button. */
    lv_obj_t *back = box(overlay, 16, 20, 240, 64);
    lv_obj_set_clickable(back, true);
    lv_obj_add_event_cb(back, back_clicked, LV_EVENT_CLICKED, NULL);
    lv_obj_set_style_text_opa(back, PCT(85), 0);
    const lv_font_t *icons = &font_icons_56;
    text(back, icons, COLOR_TEXT, ALIGN_LEFT, 2, 35 + icons->line_height / 2 - icons->base_line, ICON_CHEVRON_LEFT);
    text(back, &font_inter_40, COLOR_TEXT, ALIGN_LEFT, 54, 46, "All Info");
}

const screen_desc_t screens[SCREEN_COUNT] = {
    [SCREEN_HOME] = {NULL, NULL},
    [SCREEN_AIR] = {"Air", build_air},
    [SCREEN_POWER] = {"Power", build_power},
    [SCREEN_LIGHTS] = {"Lights", build_lights},
    [SCREEN_WATER] = {"Water", build_water},
    [SCREEN_LEVELING] = {"Leveling", build_leveling},
    [SCREEN_ALL_INFO] = {"All Info", build_all_info},
};
