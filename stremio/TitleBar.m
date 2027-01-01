#import <AppKit/AppKit.h>

// Keep the native window, title string and all of the usual window actions.
// Stremio saves the frame of its main winit window under this name.
static BOOL isStremioMainWindow(NSWindow *window) {
    return [window.frameAutosaveName isEqualToString:@"StremioMainWindow"] &&
           (window.styleMask & NSWindowStyleMaskTitled) &&
           !(window.styleMask & NSWindowStyleMaskFullScreen) &&
           ![window isKindOfClass:NSPanel.class] && !window.sheetParent &&
           !window.parentWindow && window.level == NSNormalWindowLevel;
}

static void hideTitleBar(NSWindow *window) {
    if (!isStremioMainWindow(window)) return;

    if (!(window.styleMask & NSWindowStyleMaskFullSizeContentView)) {
        // AppKit preserves the old content height when the style changes.
        // Restore the tile so the content grows into the space we just freed.
        NSRect tile = window.frame;
        window.styleMask |= NSWindowStyleMaskFullSizeContentView;
        [window setFrame:tile display:YES];
    }
    window.titleVisibility = NSWindowTitleHidden;
    window.titlebarAppearsTransparent = YES;
    window.titlebarSeparatorStyle = NSTitlebarSeparatorStyleNone;
    [window standardWindowButton:NSWindowCloseButton].hidden = YES;
    [window standardWindowButton:NSWindowMiniaturizeButton].hidden = YES;
    [window standardWindowButton:NSWindowZoomButton].hidden = YES;
}

static void observeStremioWindows(void) {
    NSNotificationCenter *center = NSNotificationCenter.defaultCenter;
    __block NSWindow *pending = nil;
    for (NSNotificationName name in @[NSWindowDidBecomeMainNotification,
                                      NSWindowDidBecomeKeyNotification,
                                      NSWindowDidExitFullScreenNotification,
                                      NSWindowDidDeminiaturizeNotification]) {
        [center addObserverForName:name object:nil queue:NSOperationQueue.mainQueue
                        usingBlock:^(NSNotification *note) {
            // Becoming key and main often happen together. Wait for winit once.
            NSWindow *window = note.object;
            if (window == pending) return;
            pending = window;
            dispatch_async(dispatch_get_main_queue(), ^{
                if (pending == window) pending = nil;
                hideTitleBar(window);
            });
        }];
    }
    for (NSWindow *window in NSApp.windows) hideTitleBar(window);
}

#ifndef STREMIO_WINDOW_TEST
__attribute__((constructor)) static void startStremioTitleBar(void) {
    // Do not pass the customization on to Stremio's streaming server or tools.
    unsetenv("DYLD_INSERT_LIBRARIES");
    dispatch_async(dispatch_get_main_queue(), ^{
        NSBundle *app = NSBundle.mainBundle;
        if ([app.bundleIdentifier isEqualToString:@"com.westbridge.stremio5-mac"] &&
            [app.bundlePath isEqualToString:@"/Applications/Stremio.app"]) {
            observeStremioWindows();
        }
    });
}
#endif
