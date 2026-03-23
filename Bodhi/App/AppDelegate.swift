import SwiftUI
import AppKit

@MainActor
class AppDelegate: NSObject, NSApplicationDelegate, ObservableObject {
    var floatingPanel: FloatingPanel!
    let viewModel = TaskDisplayViewModel()
    @Published var isWidgetVisible = true

    private let windowFrameKey = "BodhiWindowFrame"

    func applicationDidFinishLaunching(_ notification: Notification) {
        let savedFrame = UserDefaults.standard.string(forKey: windowFrameKey)
            .flatMap { NSRectFromString($0) as NSRect? }
        let defaultFrame = NSRect(x: 100, y: 100, width: 360, height: 60)
        let frame = savedFrame ?? defaultFrame

        floatingPanel = FloatingPanel(contentRect: frame)

        let hostingView = NSHostingView(
            rootView: TaskDisplayView()
                .environmentObject(viewModel)
        )
        hostingView.translatesAutoresizingMaskIntoConstraints = false

        floatingPanel.contentView = hostingView
        floatingPanel.setFrame(frame, display: true)
        floatingPanel.orderFront(nil)

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(windowDidMove),
            name: NSWindow.didMoveNotification,
            object: floatingPanel
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(windowDidResize),
            name: NSWindow.didResizeNotification,
            object: floatingPanel
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleWidgetSizeChanged),
            name: .widgetSizeChanged,
            object: nil
        )

        Task { @MainActor in
            await viewModel.initialize()
        }
    }

    @objc private func windowDidMove(_ notification: Notification) {
        saveWindowFrame()
    }

    @objc private func windowDidResize(_ notification: Notification) {
        saveWindowFrame()
    }

    private func saveWindowFrame() {
        let frame = floatingPanel.frame
        UserDefaults.standard.set(NSStringFromRect(frame), forKey: windowFrameKey)
    }

    func toggleWidget() {
        if floatingPanel.isVisible {
            floatingPanel.orderOut(nil)
            isWidgetVisible = false
        } else {
            floatingPanel.orderFront(nil)
            isWidgetVisible = true
        }
    }

    @objc private func handleWidgetSizeChanged(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let width = userInfo["width"] as? Double,
              let height = userInfo["height"] as? Double else { return }
        resizeWidget(width: CGFloat(width), height: CGFloat(height))
    }

    @objc func closeWidget() {
        floatingPanel.orderOut(nil)
        isWidgetVisible = false
    }

    func resizeWidget(width: CGFloat, height: CGFloat) {
        var frame = floatingPanel.frame
        frame.size = NSSize(width: width, height: height)
        floatingPanel.setFrame(frame, display: true, animate: true)
        saveWindowFrame()
    }

    func showTaskPicker() {
        let pickerView = TaskPickerView()
            .environmentObject(viewModel)

        let hostingController = NSHostingController(rootView: pickerView)
        let window = NSWindow(contentViewController: hostingController)
        window.title = "Pick a Task"
        window.setContentSize(NSSize(width: 400, height: 500))
        window.styleMask = [.titled, .closable, .resizable]
        window.center()
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}
