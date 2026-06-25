import SwiftUI

struct ControlView: View {
    @Bindable var viewModel: PomodoroViewModel

    var body: some View {
        HStack(spacing: 24) {
            Button(action: { viewModel.reset() }) {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 20))
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .help("重置")

            Button(action: {
                viewModel.isRunning ? viewModel.pause() : viewModel.start()
            }) {
                Image(systemName: viewModel.isRunning ? "pause.fill" : "play.fill")
                    .font(.system(size: 28))
                    .frame(width: 64, height: 64)
                    .background(viewModel.phaseColor.opacity(0.15))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .keyboardShortcut(.space, modifiers: [])
            .help(viewModel.isRunning ? "暂停" : "开始")

            Button(action: { viewModel.skip() }) {
                Image(systemName: "forward.end")
                    .font(.system(size: 20))
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .help("跳过")
        }
    }
}
