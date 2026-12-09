/* LVGL 9.6 settings that differ from lv_conf_internal.h; the Makefile picks the backend with -D. */
#ifndef LV_CONF_H
#define LV_CONF_H

#define LV_COLOR_FORMAT_DEFAULT LV_COLOR_FORMAT_XRGB8888

#define LV_USE_STDLIB_MALLOC LV_STDLIB_CLIB
#define LV_USE_STDLIB_STRING LV_STDLIB_CLIB
#define LV_USE_STDLIB_SPRINTF LV_STDLIB_CLIB

/* Two render threads match the A55's two cores. */
#define LV_USE_OS LV_OS_PTHREAD
#define LV_DRAW_SW_DRAW_UNIT_CNT 2

#define LV_DEF_REFR_PERIOD 16
#define LV_USE_FLOAT 1
#define LV_USE_MATRIX 1
#define LV_DRAW_LAYER_SIMPLE_BUF_SIZE (256 * 1024)
#define LV_DRAW_SW_SHADOW_CACHE_SIZE 64
#define LV_DRAW_SW_CIRCLE_CACHE_SIZE 16

#if defined(__aarch64__) && defined(__linux__)
#define LV_USE_DRAW_SW_ASM LV_DRAW_SW_ASM_NEON
#endif

#define LV_USE_THEME_DEFAULT 0
#define LV_USE_LOG 1
#define LV_LOG_LEVEL LV_LOG_LEVEL_WARN
#define LV_USE_SNAPSHOT 1

#define LV_USE_FS_POSIX 1
#define LV_FS_POSIX_LETTER 'A'
#define LV_USE_LODEPNG 1

/* tools/fonts.py generates the fonts; Montserrat is not linked. */
#define LV_FONT_MONTSERRAT_14 0
#define LV_FONT_CUSTOM_DECLARE LV_FONT_DECLARE(font_inter_22)
#define LV_FONT_DEFAULT &font_inter_22

#define LV_USE_SYSMON 1
#define LV_USE_PERF_MONITOR 1
#define LV_USE_PERF_MONITOR_LOG_MODE 1

#endif
