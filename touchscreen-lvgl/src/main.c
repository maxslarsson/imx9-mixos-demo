/* Runs on DRM with evdev touch, or in an SDL window on a Mac. */
#include <stdio.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

#include "ui.h"

#ifdef __linux__
#include <syslog.h>
#endif

#define WIDTH 1280
#define HEIGHT 800

static uint32_t monotonic_ms(void)
{
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (uint32_t)(ts.tv_sec * 1000 + ts.tv_nsec / 1000000);
}

static void log_print(lv_log_level_t level, const char *buf)
{
    /* Skip perf windows that drew no frame. */
    if (strstr(buf, "redraw_cnt: 0)")) {
        return;
    }
#ifdef __linux__
    syslog(level == LV_LOG_LEVEL_ERROR ? LOG_ERR : level == LV_LOG_LEVEL_WARN ? LOG_WARNING : LOG_INFO, "%s", buf);
#else
    LV_UNUSED(level);
    fputs(buf, stderr);
#endif
}

#if LV_USE_EVDEV
static void input_found(lv_indev_t *indev, lv_evdev_type_t type, void *user_data)
{
    LV_UNUSED(indev);
    LV_UNUSED(user_data);
    static const char *const kinds[] = {"mouse", "touch", "keys"};
    LV_LOG_USER("input: %s device added", kinds[type]);
}
#endif

int main(void)
{
#ifdef __linux__
    openlog("touchscreen-lvgl", LOG_PID, LOG_USER);
#endif
    lv_init();
    lv_log_register_print_cb(log_print);

    lv_tick_set_cb(monotonic_ms);
#if LV_USE_LINUX_DRM
    /* No display yet; exit and let runsv retry. */
    lv_display_t *disp = lv_linux_drm_create();
    char *card = lv_linux_drm_find_device_path();
    if (!card || lv_linux_drm_set_file(disp, card, -1) != LV_RESULT_OK) {
        LV_LOG_ERROR("no connected DRM display");
        return 1;
    }
    lv_free(card);
    if (lv_evdev_discovery_start(input_found, NULL) != LV_RESULT_OK) {
        LV_LOG_ERROR("cannot watch /dev/input");
    }
#elif LV_USE_SDL
    lv_display_t *disp = lv_sdl_window_create(WIDTH, HEIGHT);
    lv_sdl_mouse_create();
#endif
    if (lv_display_get_horizontal_resolution(disp) != WIDTH || lv_display_get_vertical_resolution(disp) != HEIGHT) {
        LV_LOG_WARN("the UI is laid out for %dx%d", WIDTH, HEIGHT);
    }
    app_create();

    for (;;) {
        uint32_t idle_ms = lv_timer_handler();
        usleep((idle_ms < 16 ? idle_ms : 16) * 1000);
    }
}
