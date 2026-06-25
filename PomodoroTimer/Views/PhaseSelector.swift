import SwiftUI

struct PhaseSelector: View {
    @Bindable var viewModel: PomodoroViewModel

    var body: some View {
        HStack(spacing: 4) {
            ForEach(TimerPhase.allCases, id: \.self) { phase in
                Button(action: { viewModel.selectPhase(phase) }) {
                    Text(phase.rawValue)
                        .font(.subheadline.weight(.medium))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            viewModel.phase == phase
                                ? viewModel.phaseColor.opacity(0.2)
                                : Color.clear
                        )
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .disabled(viewModel.isRunning)
            }
        }
    }
}
