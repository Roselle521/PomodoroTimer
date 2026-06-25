import Foundation
import SwiftData

@Model
final class PomodoroSession {
    var id: UUID
    var date: Date
    var phaseRaw: String
    var duration: Int // seconds
    var taskName: String?

    var phase: TimerPhase {
        TimerPhase(rawValue: phaseRaw) ?? .work
    }

    init(date: Date = .now, phase: TimerPhase = .work, duration: Int, taskName: String? = nil) {
        self.id = UUID()
        self.date = date
        self.phaseRaw = phase.rawValue
        self.duration = duration
        self.taskName = taskName
    }
}

@Model
final class TaskItem {
    var id: UUID
    var name: String
    var createdAt: Date
    var completedPomodoros: Int
    var isCompleted: Bool

    init(name: String) {
        self.id = UUID()
        self.name = name
        self.createdAt = .now
        self.completedPomodoros = 0
        self.isCompleted = false
    }
}
