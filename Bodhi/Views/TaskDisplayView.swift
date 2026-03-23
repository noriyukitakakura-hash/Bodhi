import SwiftUI

struct TaskDisplayView: View {
    @EnvironmentObject var viewModel: TaskDisplayViewModel

    @State private var isHovering = false

    private var currentPositionLabel: String {
        guard let task = viewModel.currentTask,
              let idx = viewModel.allTasks.firstIndex(where: { $0.id == task.id }) else {
            return ""
        }
        return "\(idx + 1)/\(viewModel.allTasks.count)"
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            // Main content
            VStack(alignment: .leading, spacing: 2) {
                if !viewModel.isAuthorized {
                    Text("Reminders access required")
                        .font(.system(size: viewModel.titleFontSize, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                } else if let task = viewModel.currentTask {
                    MarqueeText(
                        text: task.title,
                        font: .system(size: viewModel.titleFontSize, weight: .medium),
                        speed: viewModel.scrollSpeed
                    )
                    .foregroundColor(.white)
                    .frame(height: viewModel.titleFontSize + 6)

                    if let notes = task.notes, !notes.isEmpty {
                        MarqueeText(
                            text: notes,
                            font: .system(size: viewModel.notesFontSize),
                            speed: viewModel.scrollSpeed * 0.8
                        )
                        .foregroundColor(.white.opacity(0.6))
                        .frame(height: viewModel.notesFontSize + 5)
                    }
                } else {
                    Text("No tasks")
                        .font(.system(size: viewModel.titleFontSize))
                        .foregroundColor(.white.opacity(0.5))
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)

            // Close button (visible on hover)
            if isHovering {
                Button(action: {
                    NSApp.sendAction(#selector(AppDelegate.closeWidget), to: nil, from: nil)
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.6))
                }
                .buttonStyle(.plain)
                .padding(6)
                .onHover { hovering in
                    if hovering {
                        NSCursor.arrow.push()
                    } else {
                        NSCursor.pop()
                    }
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.black.opacity(viewModel.widgetOpacity))
        )
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.2)) {
                isHovering = hovering
            }
        }
        .onTapGesture {
            viewModel.selectNextTask()
        }
        .contextMenu {
            Button("Next Task") {
                viewModel.selectNextTask()
            }
            Button("Previous Task") {
                viewModel.selectPreviousTask()
            }

            Divider()

            Button("Random Task") {
                viewModel.selectRandomTask()
            }

            Divider()

            if let task = viewModel.currentTask {
                Text("\(currentPositionLabel) - \(task.calendarName)")
                if let due = task.dueDate {
                    Text("Due: \(due.formatted(date: .abbreviated, time: .shortened))")
                }
            }
        }
    }
}
