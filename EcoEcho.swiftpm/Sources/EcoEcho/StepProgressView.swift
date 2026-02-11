import SwiftUI

/// A lightweight, non-interactive progress indicator showing Scan → Simulate → Learn.
/// Reflects the active tab and completion state for each step.
struct StepProgressView: View {
    @EnvironmentObject private var viewModel: HabitatViewModel

    var body: some View {
        HStack(spacing: 0) {
            node("Scan",
                 complete: viewModel.hasCapturedScan,
                 active: viewModel.selectedTab == .scan)
            bar(filled: viewModel.hasCapturedScan)
            node("Simulate",
                 complete: viewModel.hasChangedFirstIntervention,
                 active: viewModel.selectedTab == .simulate)
            bar(filled: viewModel.hasChangedFirstIntervention)
            node("Learn",
                 complete: viewModel.hasVisitedLearn,
                 active: viewModel.selectedTab == .learn)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(progressLabel)
    }

    // MARK: - Node

    private func node(_ title: String, complete: Bool, active: Bool) -> some View {
        VStack(spacing: 3) {
            ZStack {
                Circle()
                    .fill(complete ? Color.green : (active ? Color.green.opacity(0.15) : Color.clear))
                Circle()
                    .strokeBorder(
                        complete || active ? Color.green : Color.secondary.opacity(0.3),
                        lineWidth: 1.5
                    )
                if complete {
                    Image(systemName: "checkmark")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(.white)
                }
            }
            .frame(width: 20, height: 20)

            Text(title)
                .font(.system(size: 10, weight: active ? .semibold : .regular))
                .foregroundStyle(complete || active ? .primary : .secondary)
                .fixedSize()
        }
    }

    // MARK: - Connector Bar

    private func bar(filled: Bool) -> some View {
        Capsule()
            .fill(filled ? Color.green.opacity(0.5) : Color.secondary.opacity(0.15))
            .frame(height: 2)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 2)
            .padding(.bottom, 15) // align with dot center (offset past the label height)
    }

    // MARK: - Accessibility

    private var progressLabel: String {
        let s = viewModel.hasCapturedScan ? "complete" : "pending"
        let sim = viewModel.hasChangedFirstIntervention ? "complete" : "pending"
        let l = viewModel.hasVisitedLearn ? "complete" : "pending"
        return "Progress: Scan \(s), Simulate \(sim), Learn \(l)"
    }
}

// MARK: - Preview

#Preview {
    let vm = HabitatViewModel()
    vm.hasCapturedScan = true
    vm.hasChangedFirstIntervention = false
    vm.selectedTab = .simulate
    return StepProgressView()
        .padding()
        .environmentObject(vm)
}
