import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var viewModel: TaskDisplayViewModel

    @AppStorage("scrollSpeed") private var scrollSpeed: Double = 30.0
    @AppStorage("widgetOpacity") private var widgetOpacity: Double = 0.75
    @AppStorage("refreshInterval") private var refreshInterval: Double = 300
    @AppStorage("titleFontSize") private var titleFontSize: Double = 14.0
    @AppStorage("notesFontSize") private var notesFontSize: Double = 11.0
    @AppStorage("widgetWidth") private var widgetWidth: Double = 360
    @AppStorage("widgetHeight") private var widgetHeight: Double = 60

    var body: some View {
        Form {
            Section("Font Size") {
                HStack {
                    Text("Title")
                    Slider(value: $titleFontSize, in: 10...36, step: 1) {
                        Text("Title Size")
                    }
                    Text("\(Int(titleFontSize))pt")
                        .frame(width: 40)
                        .monospacedDigit()
                }

                HStack {
                    Text("Notes")
                    Slider(value: $notesFontSize, in: 8...28, step: 1) {
                        Text("Notes Size")
                    }
                    Text("\(Int(notesFontSize))pt")
                        .frame(width: 40)
                        .monospacedDigit()
                }

                // Preview
                VStack(alignment: .leading, spacing: 4) {
                    Text("Preview Title Text")
                        .font(.system(size: titleFontSize, weight: .medium))
                        .foregroundColor(.white)
                    Text("Preview notes text")
                        .font(.system(size: notesFontSize))
                        .foregroundColor(.white.opacity(0.6))
                }
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.black.opacity(widgetOpacity))
                )
            }

            Section("Widget Size") {
                HStack {
                    Text("Width")
                    Slider(value: $widgetWidth, in: 150...800, step: 10) {
                        Text("Width")
                    }
                    Text("\(Int(widgetWidth))px")
                        .frame(width: 50)
                        .monospacedDigit()
                }

                HStack {
                    Text("Height")
                    Slider(value: $widgetHeight, in: 36...200, step: 5) {
                        Text("Height")
                    }
                    Text("\(Int(widgetHeight))px")
                        .frame(width: 50)
                        .monospacedDigit()
                }

                Button("Apply Size") {
                    NotificationCenter.default.post(
                        name: .widgetSizeChanged,
                        object: nil,
                        userInfo: ["width": widgetWidth, "height": widgetHeight]
                    )
                }
            }

            Section("Appearance") {
                HStack {
                    Text("Background Opacity")
                    Slider(value: $widgetOpacity, in: 0.3...1.0, step: 0.05) {
                        Text("Opacity")
                    }
                    Text("\(Int(widgetOpacity * 100))%")
                        .frame(width: 40)
                        .monospacedDigit()
                }

                HStack {
                    Text("Scroll Speed")
                    Slider(value: $scrollSpeed, in: 10...100, step: 5) {
                        Text("Speed")
                    }
                    Text("\(Int(scrollSpeed))")
                        .frame(width: 30)
                        .monospacedDigit()
                }
            }

            Section("Reminder Lists") {
                if viewModel.availableCalendars.isEmpty {
                    Text("No reminder lists found")
                        .foregroundColor(.secondary)
                } else {
                    Text("Select lists to show (empty = all)")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    ForEach(viewModel.availableCalendars, id: \.self) { calendar in
                        Toggle(calendar, isOn: Binding(
                            get: { viewModel.selectedCalendars.contains(calendar) },
                            set: { isOn in
                                if isOn {
                                    viewModel.selectedCalendars.insert(calendar)
                                } else {
                                    viewModel.selectedCalendars.remove(calendar)
                                }
                                Task { await viewModel.loadTasks() }
                            }
                        ))
                    }
                }
            }

            Section("Refresh") {
                Picker("Auto-refresh interval", selection: $refreshInterval) {
                    Text("1 minute").tag(60.0)
                    Text("5 minutes").tag(300.0)
                    Text("15 minutes").tag(900.0)
                    Text("30 minutes").tag(1800.0)
                }
            }
        }
        .formStyle(.grouped)
        .frame(width: 480, height: 580)
    }
}

extension Notification.Name {
    static let widgetSizeChanged = Notification.Name("widgetSizeChanged")
}
