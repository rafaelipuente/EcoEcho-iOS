import SwiftUI
#if !targetEnvironment(simulator)
import RealityKit
import ARKit
#endif

struct SimulateView: View {
    @EnvironmentObject var viewModel: HabitatViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showFormula = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        StepProgressView()
                        scoreHeader
                        interventionCard
                        breakdownSection
                        explanationSection
                        arSection
                        formulaSection
                    }
                    .padding()
                    .padding(.bottom, 8)
                }
                .ecoPage()

                Divider().opacity(0.5)

                continueButton
                    .padding(.horizontal)
                    .padding(.vertical, 10)
                    .background(.ultraThinMaterial)
            }
            .navigationTitle("Simulate")
        }
        .onChange(of: viewModel.trees) { _ in
            viewModel.registerInterventionChangeIfNeeded()
        }
        .onChange(of: viewModel.nativesPct) { _ in
            viewModel.registerInterventionChangeIfNeeded()
        }
        .onChange(of: viewModel.pollinatorStrip) { _ in
            viewModel.registerInterventionChangeIfNeeded()
        }
        .onChange(of: viewModel.reduceImperviousPct) { _ in
            viewModel.registerInterventionChangeIfNeeded()
        }
    }

    // MARK: - Score Header

    private var scoreHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Biodiversity Potential")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)

            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Group {
                    if reduceMotion {
                        Text("\(Int(viewModel.finalScore))")
                            .font(.system(size: 56, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(viewModel.scoreColor)
                    } else {
                        Text("\(Int(viewModel.finalScore))")
                            .font(.system(size: 56, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(viewModel.scoreColor)
                            .contentTransition(.numericText())
                    }
                }

                Text("/ 100")
                    .font(.title3.weight(.medium))
                    .foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Biodiversity Potential Score")
            .accessibilityValue("\(Int(viewModel.finalScore)) out of 100")

            if viewModel.deltaScore != 0 {
                HStack(spacing: 4) {
                    Image(systemName: viewModel.deltaScore > 0 ? "arrow.up.right" : "arrow.down.right")
                        .font(.caption.weight(.bold))
                    Text(String(format: "%+.0f from base", viewModel.deltaScore))
                        .font(.subheadline.weight(.semibold))
                }
                .foregroundStyle(viewModel.deltaScore > 0 ? .green : .orange)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(
                    (viewModel.deltaScore > 0 ? Color.green : Color.orange).opacity(0.12),
                    in: Capsule()
                )
                .accessibilityLabel("Score change: \(String(format: "%+.0f", viewModel.deltaScore)) points from base")
            }

            Text("Adjust the controls below to see how greening actions raise the score.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.top, 2)

            HStack(spacing: 4) {
                Image(systemName: "clock")
                    .font(.caption2)
                Text(viewModel.lastScanText)
                    .font(.caption)
            }
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(viewModel.scoreColor.opacity(0.08))
                )
        }
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(viewModel.scoreColor.opacity(0.25), lineWidth: 0.5)
        )
    }

    // MARK: - Intervention Card

    private var interventionCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("Greening Interventions", systemImage: "leaf.arrow.triangle.circlepath")
                .font(.headline)

            interventionRow(
                icon: "tree.fill",
                iconColor: .green,
                title: "Add trees",
                value: "\(viewModel.trees)"
            ) {
                Slider(
                    value: Binding(
                        get: { Double(viewModel.trees) },
                        set: { viewModel.trees = Int($0.rounded()) }
                    ),
                    in: 0 ... 5,
                    step: 1
                )
                .accessibilityLabel("Tree count")
                .accessibilityValue("\(viewModel.trees) trees")
            }

            Divider().opacity(0.5)

            interventionRow(
                icon: "camera.macro",
                iconColor: .purple,
                title: "Native plants",
                value: "\(Int(viewModel.nativesPct))%"
            ) {
                Slider(value: $viewModel.nativesPct, in: 0 ... 50, step: 5)
                    .accessibilityLabel("Native plant percentage")
                    .accessibilityValue("\(Int(viewModel.nativesPct)) percent")
            }

            Divider().opacity(0.5)

            HStack(spacing: 10) {
                Image(systemName: "ladybug.fill")
                    .font(.body)
                    .foregroundStyle(.orange)
                    .frame(width: 24, alignment: .center)
                Toggle("Pollinator strip", isOn: $viewModel.pollinatorStrip)
                    .font(.subheadline)
                    .accessibilityLabel("Pollinator strip")
                    .accessibilityValue(viewModel.pollinatorStrip ? "On" : "Off")
            }

            Divider().opacity(0.5)

            interventionRow(
                icon: "drop.triangle.fill",
                iconColor: .blue,
                title: "Reduce impervious",
                value: "\(Int(viewModel.reduceImperviousPct))%"
            ) {
                Slider(value: $viewModel.reduceImperviousPct, in: 0 ... 30, step: 5)
                    .accessibilityLabel("Reduce impervious surface percentage")
                    .accessibilityValue("\(Int(viewModel.reduceImperviousPct)) percent")
            }
        }
        .glassCard(cornerRadius: 14)
    }

    private func interventionRow<C: View>(
        icon: String,
        iconColor: Color,
        title: String,
        value: String,
        @ViewBuilder control: () -> C
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.body)
                    .foregroundStyle(iconColor)
                    .frame(width: 24, alignment: .center)
                Text(title)
                    .font(.subheadline)
                Spacer()
                Text(value)
                    .font(.subheadline.weight(.semibold).monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            control()
        }
    }

    // MARK: - Score Breakdown

    private var breakdownSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Score Breakdown", systemImage: "chart.bar.xaxis")
                .font(.headline)

            ForEach(viewModel.boostBreakdown) { item in
                HStack(alignment: .top, spacing: 10) {
                    Text(item.formattedPoints)
                        .font(.subheadline.weight(.bold).monospacedDigit())
                        .foregroundStyle(item.points > 0 ? .green : .secondary)
                        .frame(width: 36, alignment: .trailing)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.label)
                            .font(.subheadline.weight(.medium))
                        Text(item.reason)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(item.label): \(item.formattedPoints) points. \(item.reason)")
            }
        }
        .glassCard(cornerRadius: 14, material: .thinMaterial)
    }

    // MARK: - Explanation

    private var explanationSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("What This Means", systemImage: "text.quote")
                .font(.headline)

            Text(viewModel.explanation)
                .font(.body)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .glassCard(cornerRadius: 14)
        .accessibilityElement(children: .combine)
    }

    // MARK: - AR Section

    @ViewBuilder
    private var arSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("AR Preview", systemImage: "arkit")
                .font(.headline)

            #if !targetEnvironment(simulator)
            if ARWorldTrackingConfiguration.isSupported {
                ARViewContainer()
                    .frame(height: 200)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .accessibilityLabel("Augmented reality preview of your habitat interventions.")
            } else {
                arFallbackGradient
            }
            #else
            arFallbackGradient
            #endif
        }
        .glassCard(cornerRadius: 14)
    }

    private var arFallbackGradient: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [.green.opacity(0.3), .green.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(height: 200)

            VStack(spacing: 8) {
                Image(systemName: "arkit")
                    .font(.largeTitle)
                    .foregroundStyle(.green.opacity(0.6))
                Text("AR Preview")
                    .font(.headline)
                    .foregroundStyle(.green.opacity(0.8))
                Text("Available on supported devices")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("AR Preview placeholder. Available on supported devices.")
    }

    // MARK: - Formula Disclosure

    private var formulaSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            DisclosureGroup(isExpanded: $showFormula) {
                VStack(alignment: .leading, spacing: 10) {
                    formulaRow(label: "Base", formula: "0.6 * vegetation + 0.4 * (100 - impervious)")
                    formulaRow(label: "Boost", formula: "trees*8 + natives*0.4 + pollinator(6) + permeability*0.5")
                    formulaRow(label: "Final", formula: "clamp(Base + Boost, 0 ... 100)")

                    Divider()

                    HStack(spacing: 16) {
                        liveValue(label: "Base", value: viewModel.baseScore)
                        liveValue(label: "Boost", value: viewModel.interventionBoost)
                        liveValue(label: "Final", value: viewModel.finalScore)
                    }
                }
                .padding(.top, 8)
            } label: {
                Label("How the score works", systemImage: "function")
                    .font(.subheadline.weight(.medium))
            }
        }
        .glassCard(cornerRadius: 12, material: .thinMaterial)
        .accessibilityHint("Expand to see scoring formula and live values.")
    }

    private func formulaRow(label: String, formula: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Text(formula)
                .font(.caption.monospaced())
        }
    }

    private func liveValue(label: String, value: Double) -> some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.caption2.weight(.medium))
                .foregroundStyle(.secondary)
            Text(String(format: "%.1f", value))
                .font(.subheadline.weight(.semibold).monospacedDigit())
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(label): \(String(format: "%.1f", value))")
    }

    // MARK: - Continue Button

    private var continueButton: some View {
        Button {
            viewModel.goToLearnStep()
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "book.closed.fill")
                    .font(.title3)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Continue to Learn")
                        .font(.headline)
                    Text("Step 3: Understand why it matters")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.8))
                }
                Spacer()
                Image(systemName: "arrow.right")
                    .font(.body.weight(.semibold))
            }
            .padding()
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .tint(.green)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .disabled(!viewModel.hasChangedFirstIntervention)
        .accessibilityLabel("Continue to Learn tab")
        .accessibilityHint(
            viewModel.hasChangedFirstIntervention
                ? "Moves to the Learn tab."
                : "Adjust at least one intervention first."
        )
    }
}

// MARK: - AR View Container

#if !targetEnvironment(simulator)
/// UIViewRepresentable wrapping RealityKit's ARView for an augmented reality preview.
private struct ARViewContainer: UIViewRepresentable {
    func makeUIView(context: Context) -> ARView {
        ARView(frame: .zero)
    }

    func updateUIView(_ uiView: ARView, context: Context) {}
}
#endif

// MARK: - Preview

#Preview {
    let vm = HabitatViewModel()
    vm.vegetationPct = 42
    vm.imperviousPct = 50
    vm.trees = 2
    vm.nativesPct = 20
    vm.pollinatorStrip = true
    vm.reduceImperviousPct = 10
    return SimulateView()
        .environmentObject(vm)
}
