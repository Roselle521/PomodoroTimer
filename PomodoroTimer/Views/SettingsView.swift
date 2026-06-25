import SwiftUI

struct SettingsView: View {
    @State private var workMinutes: Double = 25
    @State private var shortBreakMinutes: Double = 5
    @State private var longBreakMinutes: Double = 15
    @State private var interval: Double = 4
    @State private var autoStart: Bool = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text("时间设置")
                    .font(.headline)

                settingsRow("专注时长", value: $workMinutes, range: 1...60)
                settingsRow("短休息", value: $shortBreakMinutes, range: 1...30)
                settingsRow("长休息", value: $longBreakMinutes, range: 1...60)

                HStack {
                    Text("长休息间隔")
                    Spacer()
                    Text("每 \(Int(interval)) 个番茄后")
                        .foregroundStyle(.secondary)
                    Stepper("", value: $interval, in: 2...8, step: 1)
                        .labelsHidden()
                }

                Divider()

                Toggle("自动开始下一轮", isOn: $autoStart)

                Spacer()
            }
            .padding(24)
        }
        .frame(minWidth: 360, minHeight: 400)
        .onAppear(perform: loadSettings)
        .onChange(of: workMinutes) { saveSettings() }
        .onChange(of: shortBreakMinutes) { saveSettings() }
        .onChange(of: longBreakMinutes) { saveSettings() }
        .onChange(of: interval) { saveSettings() }
        .onChange(of: autoStart) { saveSettings() }
    }

    private func settingsRow(_ label: String, value: Binding<Double>, range: ClosedRange<Double>) -> some View {
        HStack {
            Text(label)
            Spacer()
            Text("\(Int(value.wrappedValue)) 分钟")
                .foregroundStyle(.secondary)
                .frame(width: 60, alignment: .trailing)
            Slider(value: value, in: range, step: 1)
                .frame(width: 160)
        }
    }

    private func loadSettings() {
        let s = PomodoroSettings.shared
        workMinutes = Double(s.workDuration) / 60
        shortBreakMinutes = Double(s.shortBreakDuration) / 60
        longBreakMinutes = Double(s.longBreakDuration) / 60
        interval = Double(s.longBreakInterval)
        autoStart = s.autoStartNext
    }

    private func saveSettings() {
        let s = PomodoroSettings.shared
        s.workDuration = Int(workMinutes * 60)
        s.shortBreakDuration = Int(shortBreakMinutes * 60)
        s.longBreakDuration = Int(longBreakMinutes * 60)
        s.longBreakInterval = Int(interval)
        s.autoStartNext = autoStart
    }
}
