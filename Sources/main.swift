import AppKit
import ServiceManagement

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
if CommandLine.arguments.contains("--enable-login") {
    let service = SMAppService.mainApp
    if [.notRegistered, .notFound].contains(service.status) {
        do { try service.register() } catch { print(error); exit(1) }
    }
    let status = service.status
    print("Open at Login enabled", status == .enabled, "approval needed", status == .requiresApproval)
    if status != .enabled { exit(1) }
} else {
    let companion = Companion()
    app.delegate = companion
    withExtendedLifetime(companion) { app.run() }
}
