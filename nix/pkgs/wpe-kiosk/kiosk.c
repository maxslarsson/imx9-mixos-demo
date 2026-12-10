// Run as `wpe-kiosk URI` with WPE_DISPLAY=drm: one web view filling the screen, no browser UI.
#include <stdlib.h>
#include <wpe/webkit.h>

// A crashed web process leaves the screen blank, so exit and let runsv start the kiosk again.
static void on_web_process_terminated(void) { exit(1); }

int main(int argc, char **argv) {
    // The page's console reaches the kiosk log.
    WebKitSettings *settings = webkit_settings_new_with_settings("enable-write-console-messages-to-stdout", TRUE, NULL);
    WebKitWebView *view = g_object_new(WEBKIT_TYPE_WEB_VIEW, "settings", settings, NULL);
    g_signal_connect(view, "web-process-terminated", G_CALLBACK(on_web_process_terminated), NULL);
    webkit_web_view_load_uri(view, argv[1]);
    g_main_loop_run(g_main_loop_new(NULL, FALSE));
}
