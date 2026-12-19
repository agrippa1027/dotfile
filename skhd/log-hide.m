// Only manage the dedicated Ghostty instance that launched this editor.
#import <AppKit/AppKit.h>
#import <ApplicationServices/ApplicationServices.h>
#import <libproc.h>
#import <unistd.h>

// AeroSpace reports a one-based index into NSScreen.screens.
static NSScreen *display(int index) {
    NSArray<NSScreen *> *screens = NSScreen.screens;
    if (index > 0 && (NSUInteger)index <= screens.count) return screens[index - 1];
    return NSScreen.mainScreen;
}

static NSRect availableFrame(NSScreen *screen) {
    NSRect visible = screen.visibleFrame;
    // Background apps may see the secondary display's full frame, including the menu bar.
    if (NSMaxY(visible) == NSMaxY(screen.frame)) {
        NSScreen *primary = NSScreen.screens.firstObject;
        visible.size.height -= NSMaxY(primary.frame) - NSMaxY(primary.visibleFrame);
    }
    return visible;
}

static NSRect logFrame(NSScreen *screen) {
    NSRect visible = availableFrame(screen);
    // The log profile renders at 100 × 30 cells on both Retina displays.
    CGFloat width = MIN(926, NSWidth(visible) - 20);
    CGFloat height = MIN(880, NSHeight(visible) - 20);
    return NSMakeRect(round(NSMidX(visible) - width / 2),
                      round(NSMidY(visible) - height / 2), width, height);
}

static id attribute(AXUIElementRef element, CFStringRef key) {
    CFTypeRef value = NULL;
    AXUIElementCopyAttributeValue(element, key, &value);
    return CFBridgingRelease(value);
}

static int centerLog(pid_t pid, NSScreen *screen) {
    if (!screen || !AXIsProcessTrusted()) return 1;
    NSRect frame = logFrame(screen);
    CGPoint target = CGPointMake(frame.origin.x, NSMaxY(NSScreen.screens.firstObject.frame) - NSMaxY(frame));
    CGSize size = frame.size;
    AXUIElementRef app = AXUIElementCreateApplication(pid);
    AXUIElementSetMessagingTimeout(app, 0.18);
    int result = 1;
    for (int attempt = 0; attempt < 5; attempt++) {
        if (attempt) usleep(45000);
        for (id value in attribute(app, kAXWindowsAttribute)) {
            AXUIElementRef window = (__bridge AXUIElementRef)value;
            if (![attribute(window, kAXTitleAttribute) isEqual:@"Daily Log"]) continue;
            CGPoint position;
            CGSize actual;
            id originValue = attribute(window, kAXPositionAttribute);
            id sizeValue = attribute(window, kAXSizeAttribute);
            if (!originValue || !sizeValue ||
                !AXValueGetValue((__bridge AXValueRef)originValue, kAXValueCGPointType, &position) ||
                !AXValueGetValue((__bridge AXValueRef)sizeValue, kAXValueCGSizeType, &actual)) continue;
            if (CGSizeEqualToSize(actual, size) && CGPointEqualToPoint(position, target)) {
                result = 0;
                break;
            }
            if (!CGSizeEqualToSize(actual, size)) {
                AXValueRef newSize = AXValueCreate(kAXValueCGSizeType, &size);
                AXUIElementSetAttributeValue(window, kAXSizeAttribute, newSize);
                CFRelease(newSize);
            }
            AXValueRef newPosition = AXValueCreate(kAXValueCGPointType, &target);
            AXUIElementSetAttributeValue(window, kAXPositionAttribute, newPosition);
            CFRelease(newPosition);
        }
        if (!result) break;
    }
    CFRelease(app);
    return result;
}

int main(int argc, char **argv) {
    @autoreleasepool {
        if (argc == 3 && strcmp(argv[1], "offset") == 0) {
            NSScreen *screen = display(atoi(argv[2]));
            if (!screen) return 1;
            NSRect frame = logFrame(screen);
            NSRect visible = availableFrame(screen);
            printf("%.0f %.0f\n", NSMinX(frame) - NSMinX(visible), NSMaxY(visible) - NSMaxY(frame));
            return 0;
        }
        if (argc < 2 || argc > 4) return 1;
        pid_t pid = atoi(argv[1]);
        NSRunningApplication *app = [NSRunningApplication runningApplicationWithProcessIdentifier:pid];
        if (![app.bundleIdentifier isEqualToString:@"com.mitchellh.ghostty"]) return 1;

        if (argc == 4 && strcmp(argv[2], "center") == 0) {
            return centerLog(pid, display(atoi(argv[3])));
        }

        if (argc == 2) {
            if (!app.hidden) [app hide];
            return 0;
        }

        // Ghostty can keep running after its final hidden surface closes.
        // Give it time to finish. Leave it alone if another shell is attached.
        if (argc != 3 || strcmp(argv[2], "finish") != 0) return 1;
        usleep(1200000);
        pid_t children[8];
        if (app.terminated || proc_listchildpids(pid, children, sizeof(children)) != 0) return 0;
        NSArray *windows = CFBridgingRelease(CGWindowListCopyWindowInfo(kCGWindowListOptionAll, kCGNullWindowID));
        for (NSDictionary *window in windows) {
            if ([window[@"kCGWindowOwnerPID"] intValue] == pid &&
                [window[@"kCGWindowLayer"] intValue] == 0 &&
                [window[@"kCGWindowIsOnscreen"] boolValue]) return 0;
        }
        [app terminate];
    }
    return 0;
}
