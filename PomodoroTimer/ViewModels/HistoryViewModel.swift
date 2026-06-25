import Foundation
import SwiftData

@Observable
@MainActor
final class HistoryViewModel {
    var sessions: [PomodoroSession] = []
    var tasks: [TaskItem] = []

    private let context = PersistenceController.shared.container.mainContext

    func fetchSessions() {
        let descriptor = FetchDescriptor<PomodoroSession>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        sessions = (try? context.fetch(descriptor)) ?? []
    }

    func fetchTasks() {
        let descriptor = FetchDescriptor<TaskItem>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        tasks = (try? context.fetch(descriptor)) ?? []
    }

    func addTask(name: String) {
        let task = TaskItem(name: name)
        context.insert(task)
        try? context.save()
        fetchTasks()
    }

    func deleteTask(_ task: TaskItem) {
        context.delete(task)
        try? context.save()
        fetchTasks()
    }

    func toggleTask(_ task: TaskItem) {
        task.isCompleted.toggle()
        try? context.save()
        fetchTasks()
    }

    // MARK: - Stats

    var todayPomodoros: Int {
        let calendar = Calendar.current
        return sessions.filter { calendar.isDateInToday($0.date) && $0.phase == .work }.count
    }

    var weekPomodoros: Int {
        let calendar = Calendar.current
        let now = Date()
        guard let weekAgo = calendar.date(byAdding: .day, value: -7, to: now) else { return 0 }
        return sessions.filter { $0.date >= weekAgo && $0.phase == .work }.count
    }

    var monthPomodoros: Int {
        let calendar = Calendar.current
        let now = Date()
        guard let monthAgo = calendar.date(byAdding: .month, value: -1, to: now) else { return 0 }
        return sessions.filter { $0.date >= monthAgo && $0.phase == .work }.count
    }

    var totalFocusMinutes: Int {
        sessions.filter { $0.phase == .work }.reduce(0) { $0 + $1.duration } / 60
    }

    func dailyPomodoros(last days: Int = 7) -> [(date: Date, count: Int)] {
        let calendar = Calendar.current
        let now = Date()
        var result: [(Date, Int)] = []

        for i in (0..<days).reversed() {
            guard let date = calendar.date(byAdding: .day, value: -i, to: calendar.startOfDay(for: now)) else { continue }
            let count = sessions.filter {
                calendar.isDate($0.date, inSameDayAs: date) && $0.phase == .work
            }.count
            result.append((date, count))
        }
        return result
    }
}
