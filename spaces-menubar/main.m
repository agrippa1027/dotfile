#import <Cocoa/Cocoa.h>
#import <signal.h>

static NSString *const RefreshNotification = @"local.spaces-menubar.refresh";

// Run off the UI thread. A stalled yabai never blocks the menu bar indefinitely.
static NSData *Yabai(NSArray<NSString *> *arguments) {
    NSTask *task = [NSTask new];
    task.executableURL = [NSURL fileURLWithPath:@"/opt/homebrew/bin/yabai"];
    task.arguments = [@[@"-m"] arrayByAddingObjectsFromArray:arguments];
    // A temporary file avoids pipe backpressure for large window inventories.
    char path[] = "/tmp/spaces-menubar.XXXXXX";
    int fd = mkstemp(path);
    if (fd < 0) return nil;
    unlink(path);
    NSFileHandle *output = [[NSFileHandle alloc] initWithFileDescriptor:fd closeOnDealloc:YES];
    task.standardOutput = output;
    task.standardError = [NSFileHandle fileHandleWithNullDevice];
    dispatch_semaphore_t done = dispatch_semaphore_create(0);
    task.terminationHandler = ^(NSTask *finished) { dispatch_semaphore_signal(done); };
    if (![task launchAndReturnError:nil]) return nil;
    if (dispatch_semaphore_wait(done, dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC))) {
        kill(task.processIdentifier, SIGKILL);
        return nil;
    }
    if (task.terminationStatus != 0) return nil;
    [output seekToFileOffset:0];
    return [output readDataUpToLength:2 * 1024 * 1024 error:nil];
}

@interface SpacesBar : NSObject <NSApplicationDelegate, NSMenuDelegate>
@property NSStatusItem *item;
@property BOOL queued;
@property BOOL busy;
@property BOOL dirty;
@end

@implementation SpacesBar
- (void)applicationDidFinishLaunching:(NSNotification *)notification {
    self.item = [NSStatusBar.systemStatusBar statusItemWithLength:NSVariableStatusItemLength];
    self.item.autosaveName = @"Spaces";
    self.item.button.title = @"Spaces…";
    self.item.menu = [NSMenu new];
    self.item.menu.delegate = self;
    NSNotificationCenter *center = NSWorkspace.sharedWorkspace.notificationCenter;
    for (NSString *name in @[NSWorkspaceActiveSpaceDidChangeNotification,
                            NSWorkspaceDidActivateApplicationNotification,
                            NSWorkspaceDidLaunchApplicationNotification,
                            NSWorkspaceDidTerminateApplicationNotification,
                            NSWorkspaceDidHideApplicationNotification,
                            NSWorkspaceDidUnhideApplicationNotification,
                            NSWorkspaceDidWakeNotification]) {
        [center addObserver:self selector:@selector(changed:) name:name object:nil];
    }
    [NSDistributedNotificationCenter.defaultCenter addObserver:self selector:@selector(changed:)
        name:RefreshNotification object:nil suspensionBehavior:NSNotificationSuspensionBehaviorDeliverImmediately];
    [self changed:nil];
}
- (void)menuWillOpen:(NSMenu *)menu { [self changed:nil]; }
- (void)changed:(NSNotification *)notification {
    if (![NSThread isMainThread]) {
        dispatch_async(dispatch_get_main_queue(), ^{ [self changed:nil]; });
        return;
    }
    if (self.busy) { self.dirty = YES; return; }
    if (self.queued) return;
    self.queued = YES;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 100 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
        self.queued = NO;
        self.busy = YES;
        dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{
            @autoreleasepool {
                NSData *spacesData = Yabai(@[@"query", @"--spaces"]);
                NSData *windowsData = Yabai(@[@"query", @"--windows"]);
                id spaces = spacesData ? [NSJSONSerialization JSONObjectWithData:spacesData options:0 error:nil] : nil;
                id windows = windowsData ? [NSJSONSerialization JSONObjectWithData:windowsData options:0 error:nil] : nil;
                dispatch_async(dispatch_get_main_queue(), ^{
                    if ([spaces isKindOfClass:NSArray.class] && [windows isKindOfClass:NSArray.class]) {
                        [self render:spaces windows:windows];
                    } else {
                        self.item.button.title = @"Spaces !";
                        self.item.button.toolTip = @"Cannot query yabai. Check that its service is running.";
                        [self.item.menu removeAllItems];
                        [self.item.menu addItemWithTitle:@"yabai unavailable — click again to retry" action:nil keyEquivalent:@""];
                    }
                    self.busy = NO;
                    if (self.dirty) { self.dirty = NO; [self changed:nil]; }
                });
            }
        });
    });
}
- (void)render:(NSArray *)spaces windows:(NSArray *)windows {
    NSArray *order = @[@"1", @"2", @"3", @"4", @"5", @"6", @"7", @"8", @"9", @"0", @"a"];
    NSMutableArray *titles = [NSMutableArray new];
    NSMutableArray *details = [NSMutableArray new];
    [self.item.menu removeAllItems];
    for (NSString *key in order) {
        NSString *label = [@"ws-" stringByAppendingString:key];
        for (NSDictionary *space in spaces) {
            if (![space[@"label"] isEqual:label] || [space[@"is-native-fullscreen"] boolValue]) continue;
            NSMutableOrderedSet *apps = [NSMutableOrderedSet new];
            for (NSDictionary *window in windows) {
                if ([window[@"space"] isEqual:space[@"index"]] && [window[@"app"] length]) [apps addObject:window[@"app"]];
            }
            BOOL focused = [space[@"has-focus"] boolValue];
            [titles addObject:focused ? [NSString stringWithFormat:@"[%@]", key] : key];
            NSString *description = [NSString stringWithFormat:@"%@ · Display %@ · %@ · %@", key,
                space[@"display"], space[@"type"], apps.count ? [apps.array componentsJoinedByString:@", "] : @"Empty"];
            [details addObject:description];
            NSMenuItem *entry = [[NSMenuItem alloc] initWithTitle:description action:@selector(focus:) keyEquivalent:@""];
            entry.target = self;
            entry.representedObject = label;
            entry.state = focused ? NSControlStateValueOn : NSControlStateValueOff;
            [self.item.menu addItem:entry];
        }
    }
    self.item.button.title = titles.count ? [titles componentsJoinedByString:@" "] : @"Spaces ?";
    self.item.button.toolTip = details.count ? [details componentsJoinedByString:@"\n"] : @"No ws-* labels found. Run yabai/setup-spaces.sh after repairing the scripting addition.";
    [self.item.menu addItem:NSMenuItem.separatorItem];
    NSMenuItem *quit = [self.item.menu addItemWithTitle:@"Quit Spaces" action:@selector(terminate:) keyEquivalent:@""];
    quit.target = NSApp;
}
- (void)focus:(NSMenuItem *)sender {
    NSString *label = sender.representedObject;
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        BOOL success = Yabai(@[@"space", @"--focus", label]) != nil;
        dispatch_async(dispatch_get_main_queue(), ^{
            if (!success) {
                NSAlert *alert = [NSAlert new];
                alert.messageText = @"Could not switch workspace";
                alert.informativeText = @"Check yabai’s scripting addition. Run sudo bash ~/.config/yabai/setup-scripting-addition.sh in Terminal.";
                [alert runModal];
            }
            [self changed:nil];
        });
    });
}
@end

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        if (argc == 2 && strcmp(argv[1], "--refresh") == 0) {
            [NSDistributedNotificationCenter.defaultCenter postNotificationName:RefreshNotification object:nil userInfo:nil deliverImmediately:YES];
            return 0;
        }
        NSApplication *app = NSApplication.sharedApplication;
        [app setActivationPolicy:NSApplicationActivationPolicyAccessory];
        SpacesBar *delegate = [SpacesBar new];
        app.delegate = delegate;
        [app run];
    }
    return 0;
}
