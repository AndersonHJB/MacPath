import SwiftUI

@main
struct MacPathApp: App {
    var body: some Scene {
        Window("MacPath", id: "main") {
            SettingsView()
        }
        .windowResizability(.contentSize)
    }
}
