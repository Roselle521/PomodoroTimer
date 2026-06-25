import SwiftUI
import UserNotifications

struct ContentView: View {
    @State private var viewModel = PomodoroViewModel()
    @State private var historyVM = HistoryViewModel()
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            // Timer tab
            VStack(spacing: 16) {
                PhaseSelector(viewModel: viewModel)

                TimerView(
                    progress: viewModel.progress,
                    timeDisplay: viewModel.timeDisplay,
                    phase: viewModel.phase,
                    phaseColor: viewModel.phaseColor
                )

                ControlView(viewModel: viewModel)

                if let task = viewModel.selectedTask {
                    HStack {
                        Image(systemName: "target")
                            .foregroundStyle(.secondary)
                        Text(task.name)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Button(action: { viewModel.selectedTask = nil }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(32)
            .frame(minWidth: 360, minHeight: 440)
            .tabItem {
                Label("计时器", systemImage: "timer")
            }
            .tag(0)

            // Tasks tab
            TaskListView(historyVM: historyVM, viewModel: viewModel)
                .tabItem {
                    Label("任务", systemImage: "checklist")
                }
                .tag(1)

            // Stats tab
            StatsView(historyVM: historyVM)
                .tabItem {
                    Label("统计", systemImage: "chart.bar")
                }
                .tag(2)

            // Settings tab
            SettingsView()
                .tabItem {
                    Label("设置", systemImage: "gear")
                }
                .tag(3)
        }
        .frame(minWidth: 400, minHeight: 500)
        .onAppear {
            UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
            historyVM.fetchSessions()
            historyVM.fetchTasks()
        }
    }
}
