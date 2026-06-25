import Foundation

enum TimerPhase: String, CaseIterable, Codable {
    case work = "专注"
    case shortBreak = "短休息"
    case longBreak = "长休息"

    var color: String {
        switch self {
        case .work: return "TimerRed"
        case .shortBreak: return "TimerGreen"
        case .longBreak: return "TimerBlue"
        }
    }

    var systemImage: String {
        switch self {
        case .work: return "brain.head.profile"
        case .shortBreak: return "cup.and.saucer.fill"
        case .longBreak: return "bed.double.fill"
        }
    }
}
