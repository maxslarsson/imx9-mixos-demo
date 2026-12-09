# make LVGL_DIR=... INTER_TTC=... LUCIDE_TTF=... [BACKEND=drm|sdl] [ASSET_DIR=...]
BACKEND ?= drm
BUILD ?= build
PREFIX ?= /usr/local
HOUSE_DIR ?= $(CURDIR)/house
ASSET_DIR ?= $(HOUSE_DIR)
PKG_CONFIG ?= pkg-config
PYTHON ?= python3

ifeq ($(BACKEND),drm)
  BACKEND_PKGS := libdrm
  BACKEND_DEFS := -DLV_USE_LINUX_DRM=1 -DLV_USE_EVDEV=1
else ifeq ($(BACKEND),sdl)
  BACKEND_PKGS := sdl2
  BACKEND_DEFS := -DLV_USE_SDL=1
else
  $(error BACKEND must be drm or sdl)
endif

CFLAGS ?= -O2 -g
CFLAGS += -Wall -pthread -DLV_CONF_INCLUDE_SIMPLE -DLV_LVGL_H_INCLUDE_SIMPLE $(BACKEND_DEFS)
CFLAGS += -I. -I$(LVGL_DIR) -I$(BUILD) -I$(BUILD)/fonts $(shell $(PKG_CONFIG) --cflags $(BACKEND_PKGS))
CFLAGS += -DASSET_DIR='"$(ASSET_DIR)"'
LDLIBS += $(shell $(PKG_CONFIG) --libs $(BACKEND_PKGS)) -pthread -lm

FONTS := inter_18 inter_22 inter_24 inter_semibold_24 inter_32 inter_40 inter_56 icons_32 icons_56 icons_18 icons_16
FONT_SRCS := $(FONTS:%=$(BUILD)/fonts/font_%.c)
LVGL_SRCS := $(sort $(shell cd $(LVGL_DIR) && find src -name '*.c'))
APP_SRCS := $(wildcard src/*.c)

LVGL_OBJS := $(LVGL_SRCS:%.c=$(BUILD)/lvgl/%.o)
APP_OBJS := $(APP_SRCS:%.c=$(BUILD)/%.o)
FONT_OBJS := $(FONT_SRCS:.c=.o)

$(BUILD)/touchscreen-lvgl: $(APP_OBJS) $(FONT_OBJS) $(LVGL_OBJS)
	$(CC) $(LDFLAGS) -o $@ $^ $(LDLIBS)

$(BUILD)/fonts/fonts.h $(FONT_SRCS) &: tools/fonts.py
	$(PYTHON) tools/fonts.py $(INTER_TTC) $(LUCIDE_TTF) $(BUILD)/fonts

# HOUSE_HOTSPOT_<PAGE> expands to the circle centre's x, y fractions of the render frame.
$(BUILD)/house.h: $(HOUSE_DIR)/hotspots.json
	@mkdir -p $(@D)
	$(PYTHON) -c 'import json, sys; [print(f"#define HOUSE_HOTSPOT_{k.upper()} {x}f, {y}f") for k, (x, y) in json.load(sys.stdin).items()]' < $< > $@

$(BUILD)/lvgl/%.o: $(LVGL_DIR)/%.c lv_conf.h
	@mkdir -p $(@D)
	$(CC) $(CFLAGS) -w -c -o $@ $<

$(BUILD)/fonts/%.o: $(BUILD)/fonts/%.c
	$(CC) $(CFLAGS) -c -o $@ $<

$(BUILD)/src/%.o: src/%.c lv_conf.h $(BUILD)/fonts/fonts.h $(BUILD)/house.h
	@mkdir -p $(@D)
	$(CC) $(CFLAGS) -MMD -MP -c -o $@ $<

install: $(BUILD)/touchscreen-lvgl
	install -Dm755 $< $(DESTDIR)$(PREFIX)/bin/touchscreen-lvgl
	install -d $(DESTDIR)$(PREFIX)/share/touchscreen-lvgl
	install -m644 $(HOUSE_DIR)/*.png $(DESTDIR)$(PREFIX)/share/touchscreen-lvgl

clean:
	rm -rf $(BUILD)

.PHONY: install clean
-include $(APP_OBJS:.o=.d)
