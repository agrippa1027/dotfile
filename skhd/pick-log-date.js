ObjC.import("AppKit");
ObjC.import("WebKit");

function run(argv) {
  const app = $.NSApplication.sharedApplication;
  app.setActivationPolicy($.NSApplicationActivationPolicyAccessory);
  const configuration = $.WKWebViewConfiguration.alloc.init;
  const background = $.NSColor.colorWithSRGBRedGreenBlueAlpha(28 / 255, 28 / 255, 28 / 255, 1);
  let opening = false;

  ObjC.registerSubclass({
    name: "LogDatePickerWindow",
    superclass: "NSWindow",
    methods: {
      canBecomeKeyWindow: { types: ["BOOL", []], implementation: () => true },
      "cancelOperation:": {
        types: ["void", ["id"]],
        implementation: () => { if (!opening) app.stopModal; },
      },
    },
  });

  ObjC.registerSubclass({
    name: "LogDatePickerHandler",
    superclass: "NSObject",
    methods: {
      "userContentController:didReceiveScriptMessage:": {
        types: ["void", ["id", "id"]],
        implementation: (_controller, message) => {
          const value = ObjC.unwrap(message.body);
          if (opening || typeof value !== "string") return;
          if (value === "") {
            app.stopModal;
          } else if (/^\d{4}-\d{2}-\d{2}$/.test(value)) {
            opening = true;
            // The launcher keeps this window alive until it has focused Log.
            const data = $(value + "\n").dataUsingEncoding($.NSUTF8StringEncoding);
            $.NSFileHandle.fileHandleWithStandardOutput.writeData(data);
          }
        },
      },
    },
  });

  const frame = $.NSMakeRect(0, 0, 348, 348);
  const window = $.LogDatePickerWindow.alloc.initWithContentRectStyleMaskBackingDefer(
    frame, $.NSWindowStyleMaskBorderless, $.NSBackingStoreBuffered, false,
  );
  window.title = "Open Day";
  window.backgroundColor = background;
  window.hasShadow = true;

  const handler = $.LogDatePickerHandler.alloc.init;
  configuration.userContentController.addScriptMessageHandlerName(handler, "datePicker");
  const view = $.WKWebView.alloc.initWithFrameConfiguration(frame, configuration);
  view.underPageBackgroundColor = background;
  window.contentView = view;
  window.initialFirstResponder = view;
  const page = $.NSURL.fileURLWithPath(argv[0]);
  view.loadFileURLAllowingReadAccessToURL(page, page);

  window.center;
  app.activateIgnoringOtherApps(true);
  app.runModalForWindow(window);
  window.orderOut(null);
  configuration.userContentController.removeScriptMessageHandlerForName("datePicker");
}
