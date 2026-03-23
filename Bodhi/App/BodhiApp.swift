import SwiftUI

@main
struct BodhiApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        MenuBarExtra("Bodhi", systemImage: "leaf.fill") {
            MenuBarView()
                .environmentObject(appDelegate.viewModel)
                .environmentObject(appDelegate)
        }

        Settings {
            SettingsView()
                .environmentObject(appDelegate.viewModel)
        }
    }
}

struct MenuBarView: View {
    @EnvironmentObject var viewModel: TaskDisplayViewModel
    @EnvironmentObject var appDelegate: AppDelegate

    var body: some View {
        Button(appDelegate.isWidgetVisible ? "Hide Widget" : "Show Widget") {
            appDelegate.toggleWidget()
        }
        .keyboardShortcut("w")

        Divider()

        Button("Random Task") {
            viewModel.selectRandomTask()
        }
        .keyboardShortcut("r")
        .disabled(viewModel.allTasks.isEmpty)

        Button("Pick Task...") {
            appDelegate.showTaskPicker()
        }
        .keyboardShortcut("p")

        Divider()

        Button("Refresh") {
            Task { await viewModel.loadTasks() }
        }
        .keyboardShortcut("f")

        Divider()

        SettingsLink {
            Text("Settings...")
        }

        Divider()

        Button("Quit Bodhi") {
            NSApplication.shared.terminate(nil)
        }
        .keyboardShortcut("q")
    }
}
