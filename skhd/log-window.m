// Only manage the dedicated Ghostty instance that launched this editor.
#import <AppKit/AppKit.h>
#import <ApplicationServices/ApplicationServices.h>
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

static NSRect logFrame(NSRect visible) {
    // Match the log profile while leaving a margin on smaller screens.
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
    NSRect frame = logFrame(availableFrame(screen));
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
            // Ghostty can round the requested size. Retry only on AX errors.
            BOOL resize = !CGSizeEqualToSize(actual, size);
            AXError resized = kAXErrorSuccess, moved = kAXErrorSuccess;
            if (resize) {
                AXValueRef newSize = AXValueCreate(kAXValueCGSizeType, &size);
                resized = AXUIElementSetAttributeValue(window, kAXSizeAttribute, newSize);
                CFRelease(newSize);
            }
            if (resize || !CGPointEqualToPoint(position, target)) {
                AXValueRef newPosition = AXValueCreate(kAXValueCGPointType, &target);
                moved = AXUIElementSetAttributeValue(window, kAXPositionAttribute, newPosition);
                CFRelease(newPosition);
            }
            if (resized == kAXErrorSuccess && moved == kAXErrorSuccess) {
                result = 0;
                break;
            }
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
            NSRect visible = availableFrame(screen);
            NSRect frame = logFrame(visible);
            printf("%.0f %.0f\n", NSMinX(frame) - NSMinX(visible), NSMaxY(visible) - NSMaxY(frame));
            return 0;
        }
        if (argc != 4 || strcmp(argv[2], "center") != 0) return 1;
        pid_t pid = atoi(argv[1]);
        NSRunningApplication *app = [NSRunningApplication runningApplicationWithProcessIdentifier:pid];
        if (![app.bundleIdentifier isEqualToString:@"com.mitchellh.ghostty"]) return 1;
        return centerLog(pid, display(atoi(argv[3])));
    }
}
