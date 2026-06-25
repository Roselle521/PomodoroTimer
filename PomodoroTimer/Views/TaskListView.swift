import SwiftUI

struct TaskListView: View {
    @Bindable var historyVM: HistoryViewModel
    @Bindable var viewModel: PomodoroViewModel
    @State private var newTaskName = ""

    var body: some View {
        VStack(spacing: 0) {
            // Add task bar
            HStack {
                TextField("添加新任务...", text: $newTaskName)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit { addTask() }

                Button(action: addTask) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                }
                .buttonStyle(.plain)
                .disabled(newTaskName.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .padding()

            Divider()

            // Task list
            if historyVM.tasks.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "tray")
                        .font(.system(size: 40))
                        .foregroundStyle(.secondary)
                    Text("还没有任务")
                        .foregroundStyle(.secondary)
                    Text("添加一个任务开始专注吧")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(historyVM.tasks, id: \.id) { task in
                        HStack {
                            Button(action: { historyVM.toggleTask(task) }) {
                                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(task.isCompleted ? .green : .secondary)
                            }
                            .buttonStyle(.plain)

                            VStack(alignment: .leading) {
                                Text(task.name)
                                    .strikethrough(task.isCompleted)
                                    .foregroundStyle(task.isCompleted ? .secondary : .primary)

                                Text("完成 \(task.completedPomodoros) 个番茄")
                                    .font(.caption)
                                    .foregroundStyle(.tertiary)
                            }

                            Spacer()

                            if !task.isCompleted {
                                Button(action: { viewModel.selectedTask = task }) {
                                    Image(systemName: viewModel.selectedTask?.id == task.id ? "target" : "circle.dashed")
                                        .foregroundStyle(viewModel.selectedTask?.id == task.id ? .red : .secondary)
                                }
                                .buttonStyle(.plain)
                                .help("设为当前任务")
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .onDelete { indexSet in
                        indexSet.forEach { historyVM.deleteTask(historyVM.tasks[$0]) }
                    }
                }
            }
        }
        .frame(minWidth: 360, minHeight: 400)
        .onAppear { historyVM.fetchTasks() }
    }

    private func addTask() {
        let name = newTaskName.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return }
        historyVM.addTask(name: name)
        newTaskName = ""
    }
}
