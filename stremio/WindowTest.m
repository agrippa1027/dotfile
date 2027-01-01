#define STREMIO_WINDOW_TEST
#import "TitleBar.m"
#include <assert.h>

@interface TestWindow : NSWindow
@end
@implementation TestWindow
- (NSString *)frameAutosaveName { return @"StremioMainWindow"; }
@end

@interface TestPanel : NSPanel
@end
@implementation TestPanel
- (NSString *)frameAutosaveName { return @"StremioMainWindow"; }
@end

static NSWindow *sample(Class type) {
    NSWindowStyleMask style = NSWindowStyleMaskTitled | NSWindowStyleMaskClosable |
                              NSWindowStyleMaskMiniaturizable | NSWindowStyleMaskResizable;
    NSWindow *w = [[type alloc] initWithContentRect:NSMakeRect(0, 0, 800, 500)
                                        styleMask:style backing:NSBackingStoreBuffered defer:NO];
    w.title = @"Stremio";
    if (type == TestWindow.class) w.collectionBehavior = NSWindowCollectionBehaviorFullScreenPrimary;
    return w;
}

int main(void) {
    @autoreleasepool {
        [[NSApplication sharedApplication] setActivationPolicy:NSApplicationActivationPolicyProhibited];
        NSWindow *window = sample(TestWindow.class);
        NSWindow *other = sample(NSWindow.class);
        NSWindow *panel = sample(TestPanel.class);
        NSWindow *floating = sample(TestWindow.class);
        floating.level = NSFloatingWindowLevel;
        NSRect tile = window.frame;

        observeStremioWindows();
        hideTitleBar(window);
        hideTitleBar(window);
        assert(NSEqualRects(window.frame, tile));
        assert(NSEqualSizes(window.frame.size, window.contentView.frame.size));
        assert((window.styleMask & NSWindowStyleMaskResizable) && window.canBecomeKeyWindow);
        assert([window.title isEqualToString:@"Stremio"]);
        assert([window standardWindowButton:NSWindowCloseButton].hidden);
        assert([window standardWindowButton:NSWindowMiniaturizeButton].hidden);
        assert([window standardWindowButton:NSWindowZoomButton].hidden);
        assert([window accessibilityFullScreenButton] != nil);

        for (NSWindow *w in @[other, panel, floating]) {
            hideTitleBar(w);
            assert(!(w.styleMask & NSWindowStyleMaskFullSizeContentView));
            assert(![w standardWindowButton:NSWindowCloseButton].hidden);
        }

        [window standardWindowButton:NSWindowCloseButton].hidden = NO;
        [NSNotificationCenter.defaultCenter postNotificationName:NSWindowDidExitFullScreenNotification
                                                           object:window];
        [NSRunLoop.mainRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.12]];
        assert([window standardWindowButton:NSWindowCloseButton].hidden);
        puts("Stremio window checks passed.");
    }
}
