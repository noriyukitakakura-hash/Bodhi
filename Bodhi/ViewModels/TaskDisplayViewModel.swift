import SwiftUI
import Combine

@MainActor
class TaskDisplayViewModel: ObservableObject {
    @Published var currentTask: ReminderTask?
    @Published var allTasks: [ReminderTask] = []
    @Published var isAuthorized = false
    @Published var selectedCalendars: Set<String> = []
    @Published var availableCalendars: [String] = []

    let remindersService = RemindersService()
    private var refreshTimer: Timer?
    private var cancellables = Set<AnyCancellable>()

    @AppStorage("scrollSpeed") var scrollSpeed: Double = 30.0
    @AppStorage("widgetOpacity") var widgetOpacity: Double = 0.75
    @AppStorage("refreshInterval") var refreshInterval: Double = 300 // 5 minutes
    @AppStorage("titleFontSize") var titleFontSize: Double = 14.0
    @AppStorage("notesFontSize") var notesFontSize: Double = 11.0
    @AppStorage("widgetWidth") var widgetWidth: Double = 360
    @AppStorage("widgetHeight") var widgetHeight: Double = 60

    func initialize() async {
        let granted = await remindersService.requestAccess()
        isAuthorized = granted

        if granted {
            availableCalendars = remindersService.getAvailableCalendars()
            await loadTasks()
            startAutoRefresh()
        }

        remindersService.$reminders
            .receive(on: DispatchQueue.main)
            .sink { [weak self] tasks in
                guard let self else { return }
                self.allTasks = tasks
                if self.currentTask == nil || !tasks.contains(where: { $0.id == self.currentTask?.id }) {
                    self.selectRandomTask()
                }
            }
            .store(in: &cancellables)
    }

    func loadTasks() async {
        let calendars = selectedCalendars.isEmpty ? nil : selectedCalendars
        let tasks = await remindersService.fetchReminders(fromCalendars: calendars)
        allTasks = tasks

        if currentTask == nil || !tasks.contains(where: { $0.id == currentTask?.id }) {
            selectRandomTask()
        }
    }

    private var currentIndex: Int {
        guard let current = currentTask else { return -1 }
        return allTasks.firstIndex(where: { $0.id == current.id }) ?? -1
    }

    func selectNextTask() {
        guard !allTasks.isEmpty else { currentTask = nil; return }
        let next = (currentIndex + 1) % allTasks.count
        currentTask = allTasks[next]
    }

    func selectPreviousTask() {
        guard !allTasks.isEmpty else { currentTask = nil; return }
        let prev = currentIndex <= 0 ? allTasks.count - 1 : currentIndex - 1
        currentTask = allTasks[prev]
    }

    func selectRandomTask() {
        guard !allTasks.isEmpty else {
            currentTask = nil
            return
        }
        let filtered = allTasks.filter { $0.id != currentTask?.id }
        currentTask = (filtered.isEmpty ? allTasks : filtered).randomElement()
    }

    func selectTask(_ task: ReminderTask) {
        currentTask = task
    }

    private func startAutoRefresh() {
        refreshTimer?.invalidate()
        refreshTimer = Timer.scheduledTimer(withTimeInterval: refreshInterval, repeats: true) { [weak self] _ in
            guard let self else { return }
            Task { @MainActor in
                await self.loadTasks()
            }
        }
    }
}
