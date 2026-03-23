import SwiftUI

struct TaskPickerView: View {
    @EnvironmentObject var viewModel: TaskDisplayViewModel
    @Environment(\.dismiss) var dismiss

    @State private var searchText = ""

    private var groupedTasks: [String: [ReminderTask]] {
        Dictionary(grouping: filteredTasks, by: \.calendarName)
    }

    private var filteredTasks: [ReminderTask] {
        if searchText.isEmpty {
            return viewModel.allTasks
        }
        return viewModel.allTasks.filter {
            $0.title.localizedCaseInsensitiveContains(searchText) ||
            ($0.notes ?? "").localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Search bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                TextField("Search tasks...", text: $searchText)
                    .textFieldStyle(.plain)
            }
            .padding(10)
            .background(Color(nsColor: .controlBackgroundColor))

            Divider()

            // Task list
            if groupedTasks.isEmpty {
                VStack {
                    Spacer()
                    Text("No tasks found")
                        .foregroundColor(.secondary)
                    Spacer()
                }
            } else {
                List {
                    ForEach(groupedTasks.keys.sorted(), id: \.self) { calendarName in
                        Section(calendarName) {
                            ForEach(groupedTasks[calendarName] ?? []) { task in
                                TaskRow(task: task, isSelected: viewModel.currentTask?.id == task.id)
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        viewModel.selectTask(task)
                                    }
                            }
                        }
                    }
                }
            }
        }
        .frame(minWidth: 350, minHeight: 400)
    }
}

struct TaskRow: View {
    let task: ReminderTask
    let isSelected: Bool

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .fontWeight(isSelected ? .bold : .regular)

                if let notes = task.notes, !notes.isEmpty {
                    Text(notes)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer()

            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.accentColor)
            }

            if let due = task.dueDate {
                Text(due.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 2)
    }
}
