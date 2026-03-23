import EventKit
import Combine

@MainActor
class RemindersService: ObservableObject {
    private let eventStore = EKEventStore()
    @Published var reminders: [ReminderTask] = []
    @Published var isAuthorized = false

    private var changeObserver: NSObjectProtocol?

    init() {
        checkAuthorization()
        observeChanges()
    }

    deinit {
        if let observer = changeObserver {
            NotificationCenter.default.removeObserver(observer)
        }
    }

    private func checkAuthorization() {
        let status = EKEventStore.authorizationStatus(for: .reminder)
        isAuthorized = (status == .fullAccess)
    }

    func requestAccess() async -> Bool {
        do {
            let granted = try await eventStore.requestFullAccessToReminders()
            isAuthorized = granted
            return granted
        } catch {
            print("Reminders access error: \(error)")
            isAuthorized = false
            return false
        }
    }

    func fetchReminders(fromCalendars calendarNames: Set<String>? = nil) async -> [ReminderTask] {
        guard isAuthorized else { return [] }

        let calendars: [EKCalendar]?
        if let names = calendarNames, !names.isEmpty {
            calendars = eventStore.calendars(for: .reminder).filter { names.contains($0.title) }
        } else {
            calendars = nil
        }

        let predicate = eventStore.predicateForIncompleteReminders(
            withDueDateStarting: nil,
            ending: nil,
            calendars: calendars
        )

        return await withCheckedContinuation { continuation in
            eventStore.fetchReminders(matching: predicate) { ekReminders in
                let tasks = (ekReminders ?? []).map { reminder in
                    ReminderTask(
                        id: reminder.calendarItemIdentifier,
                        title: reminder.title ?? "Untitled",
                        notes: reminder.notes,
                        calendarName: reminder.calendar?.title ?? "Unknown",
                        priority: reminder.priority,
                        dueDate: reminder.dueDateComponents?.date
                    )
                }
                continuation.resume(returning: tasks)
            }
        }
    }

    func getAvailableCalendars() -> [String] {
        eventStore.calendars(for: .reminder).map(\.title)
    }

    private func observeChanges() {
        changeObserver = NotificationCenter.default.addObserver(
            forName: .EKEventStoreChanged,
            object: eventStore,
            queue: .main
        ) { [weak self] _ in
            guard let self else { return }
            Task { @MainActor in
                let tasks = await self.fetchReminders()
                self.reminders = tasks
            }
        }
    }
}
