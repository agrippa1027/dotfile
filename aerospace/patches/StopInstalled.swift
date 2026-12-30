import AppKit
import Foundation

// The original 0.22 build predates quit-server. Always request a normal quit.
let apps = NSRunningApplication.runningApplications(withBundleIdentifier: "bobko.aerospace")
    .filter { $0.bundleURL?.path == "/Applications/AeroSpace.app" }
if apps.isEmpty && CommandLine.arguments.contains("--allow-stopped") { exit(0) }
guard apps.count == 1, let app = apps.first, app.terminate() else {
    print("Could not safely quit the installed AeroSpace.")
    exit(1)
}
let deadline = Date().addingTimeInterval(10)
while !app.isTerminated && Date() < deadline {
    RunLoop.current.run(until: Date().addingTimeInterval(0.1))
}
guard app.isTerminated else {
    print("AeroSpace did not finish quitting.")
    exit(2)
}
