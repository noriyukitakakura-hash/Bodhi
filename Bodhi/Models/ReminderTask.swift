import Foundation

struct ReminderTask: Identifiable, Hashable {
    let id: String
    let title: String
    let notes: String?
    let calendarName: String
    let priority: Int
    let dueDate: Date?
}
