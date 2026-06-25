import Foundation
import SwiftUI
import SwiftData
import UserNotifications

@Observable
final class PomodoroViewModel {
    var phase: TimerPhase = .work
    var isRunning = false
    var elapsedSeconds = 0
    var completedPomodoros = 0
    var selectedTask: TaskItem?

    private var timer: Timer?
    private let settings = PomodoroSettings()

    var totalSeconds: Int {
        settings.duration(for: phase)
    }

    var remainingSeconds: Int {
        max(0, totalSeconds - elapsedSeconds)
    }

    var progress: Double {
        guard totalSeconds > 0 else { return 0 }
        return Double(elapsedSeconds) / Double(totalSeconds)
    }

    var timeDisplay: String {
        let m = remainingSeconds / 60
        let s = remainingSeconds % 60
        return String(format: "%02d:%02d", m, s)
    }

    var phaseColor: Color {
        switch phase {
        case .work: return .red
        case .shortBreak: return .green
        case .longBreak: return .blue
        }
    }

    func start() {
        guard !isRunning else { return }
        isRunning = true
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
    }

    func pause() {
        isRunning = false
        timer?.invalidate()
        timer = nil
    }

    func reset() {
        pause()
        elapsedSeconds = 0
    }

    func skip() {
        pause()
        moveToNextPhase()
    }

    func selectPhase(_ newPhase: TimerPhase) {
        guard !isRunning else { return }
        phase = newPhase
        elapsedSeconds = 0
    }

    private func tick() {
        elapsedSeconds += 1
        if elapsedSeconds >= totalSeconds {
            phaseCompleted()
        }
    }

    private func phaseCompleted() {
        pause()
        SoundPlayer.shared.play()
        sendNotification()

        if phase == .work {
            completedPomodoros += 1
            recordSession()
            selectedTask?.completedPomodoros += 1
        }

        if settings.autoStartNext {
            moveToNextPhase()
            start()
        } else {
            moveToNextPhase()
        }
    }

    private func moveToNextPhase() {
        elapsedSeconds = 0
        switch phase {
        case .work:
            if completedPomodoros % settings.longBreakInterval == 0 && completedPomodoros > 0 {
                phase = .longBreak
            } else {
                phase = .shortBreak
            }
        case .shortBreak, .longBreak:
            phase = .work
        }
    }

    private func recordSession() {
        let session = PomodoroSession(
            phase: .work,
            duration: totalSeconds,
            taskName: selectedTask?.name
        )
        MainActor.assumeIsolated {
            PersistenceController.shared.save(session)
        }
    }

    private func sendNotification() {
        let content = UNMutableNotificationContent()
        content.title = phase == .work ? "专注完成！" : "休息结束！"
        content.body = phase == .work ? "辛苦了，休息一下吧 ☕" : "准备开始下一轮专注 💪"
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )
        try? UNUserNotificationCenter.current().add(request)
    }
}
