import SwiftUI

struct StatsView: View {
    @Bindable var historyVM: HistoryViewModel

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Summary cards
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 16) {
                    StatCard(title: "今日", value: "\(historyVM.todayPomodoros)", unit: "个番茄", icon: "sun.max.fill", color: .orange)
                    StatCard(title: "本周", value: "\(historyVM.weekPomodoros)", unit: "个番茄", icon: "calendar", color: .blue)
                    StatCard(title: "本月", value: "\(historyVM.monthPomodoros)", unit: "个番茄", icon: "calendar.circle.fill", color: .purple)
                    StatCard(title: "总计", value: "\(historyVM.totalFocusMinutes)", unit: "分钟", icon: "clock.fill", color: .green)
                }
                .padding(.horizontal)

                // Weekly chart
                VStack(alignment: .leading, spacing: 12) {
                    Text("近 7 天")
                        .font(.headline)
                        .padding(.horizontal)

                    let data = historyVM.dailyPomodoros(last: 7)
                    let maxCount = data.map(\.count).max() ?? 1

                    HStack(alignment: .bottom, spacing: 8) {
                        ForEach(data, id: \.date) { item in
                            VStack(spacing: 4) {
                                Text(item.count > 0 ? "\(item.count)" : "")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)

                                RoundedRectangle(cornerRadius: 4)
                                    .fill(item.count > 0 ? Color.red.opacity(0.7) : Color.gray.opacity(0.15))
                                    .frame(height: max(4, CGFloat(item.count) / CGFloat(maxCount) * 100))

                                Text(dayLabel(item.date))
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    .padding(.horizontal)
                    .frame(height: 140)
                }

                // Recent sessions
                VStack(alignment: .leading, spacing: 12) {
                    Text("最近记录")
                        .font(.headline)
                        .padding(.horizontal)

                    if historyVM.sessions.isEmpty {
                        Text("暂无记录")
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding()
                    } else {
                        ForEach(historyVM.sessions.prefix(10), id: \.id) { session in
                            HStack {
                                Image(systemName: session.phase.systemImage)
                                    .foregroundStyle(colorForPhase(session.phase))
                                    .frame(width: 24)

                                VStack(alignment: .leading) {
                                    Text(session.phase.rawValue)
                                        .font(.subheadline.weight(.medium))
                                    if let task = session.taskName {
                                        Text(task)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }

                                Spacer()

                                Text("\(session.duration / 60) 分钟")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)

                                Text(session.date, style: .relative)
                                    .font(.caption)
                                    .foregroundStyle(.tertiary)
                            }
                            .padding(.horizontal)
                            .padding(.vertical, 6)
                        }
                    }
                }

                Spacer()
            }
            .padding(.vertical)
        }
        .frame(minWidth: 360, minHeight: 400)
        .onAppear { historyVM.fetchSessions() }
    }

    private func dayLabel(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        if Calendar.current.isDateInToday(date) {
            return "今"
        }
        formatter.dateFormat = "E"
        return formatter.string(from: date)
    }

    private func colorForPhase(_ phase: TimerPhase) -> Color {
        switch phase {
        case .work: return .red
        case .shortBreak: return .green
        case .longBreak: return .blue
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let unit: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(color)
                Text(title)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                Text(unit)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(color.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
