#define STREMIO_WINDOW_TEST
#import "TitleBar.m"
#include <assert.h>

@interface TestWindow : NSWindow
@property NSUInteger titleUpdates;
@end
@implementation TestWindow
- (NSString *)frameAutosaveName { return @"StremioMainWindow"; }
- (void)setTitleVisibility:(NSWindowTitleVisibility)value {
    self.titleUpdates++;
    [super setTitleVisibility:value];
}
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

static void drainMainQueue(void) {
    dispatch_async(dispatch_get_main_queue(), ^{ CFRunLoopStop(CFRunLoopGetMain()); });
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 1, false);
}

int main(void) {
    @autoreleasepool {
        [[NSApplication sharedApplication] setActivationPolicy:NSApplicationActivationPolicyProhibited];
        TestWindow *window = (TestWindow *)sample(TestWindow.class);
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
        NSNotificationCenter *center = NSNotificationCenter.defaultCenter;
        [center postNotificationName:NSWindowDidExitFullScreenNotification object:window];
        drainMainQueue();
        assert([window standardWindowButton:NSWindowCloseButton].hidden);

        window.titleUpdates = 0;
        [center postNotificationName:NSWindowDidBecomeMainNotification object:window];
        [center postNotificationName:NSWindowDidBecomeKeyNotification object:window];
        drainMainQueue();
        assert(window.titleUpdates == 1);
        puts("Stremio window checks passed.");
    }
}
