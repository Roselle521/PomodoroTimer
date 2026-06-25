import Foundation

final class PomodoroSettings {
    static let shared = PomodoroSettings()

    var workDuration: Int {
        get { UserDefaults.standard.integer(forKey: "workDuration").nonZero(default: 25 * 60) }
        set { UserDefaults.standard.set(newValue, forKey: "workDuration") }
    }

    var shortBreakDuration: Int {
        get { UserDefaults.standard.integer(forKey: "shortBreakDuration").nonZero(default: 5 * 60) }
        set { UserDefaults.standard.set(newValue, forKey: "shortBreakDuration") }
    }

    var longBreakDuration: Int {
        get { UserDefaults.standard.integer(forKey: "longBreakDuration").nonZero(default: 15 * 60) }
        set { UserDefaults.standard.set(newValue, forKey: "longBreakDuration") }
    }

    var longBreakInterval: Int {
        get { UserDefaults.standard.integer(forKey: "longBreakInterval").nonZero(default: 4) }
        set { UserDefaults.standard.set(newValue, forKey: "longBreakInterval") }
    }

    var autoStartNext: Bool {
        get { UserDefaults.standard.bool(forKey: "autoStartNext") }
        set { UserDefaults.standard.set(newValue, forKey: "autoStartNext") }
    }

    func duration(for phase: TimerPhase) -> Int {
        switch phase {
        case .work: return workDuration
        case .shortBreak: return shortBreakDuration
        case .longBreak: return longBreakDuration
        }
    }
}

private extension Int {
    func nonZero(default value: Int) -> Int {
        self == 0 ? value : self
    }
}
