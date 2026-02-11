import SwiftUI

struct LearnView: View {
    @EnvironmentObject var viewModel: HabitatViewModel

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    StepProgressView()
                    resultSummaryCard

                    LearnCard(
                        icon: "tree.fill",
                        iconColor: .green,
                        title: "Why Trees Matter",
                        descriptionText: "Tree canopy cools urban heat islands by up to 5 degrees Celsius, creates shelter and nesting sites for birds, and supports hundreds of insect species that form the base of the food web.",
                        isHighlighted: viewModel.trees > 0
                    )
                    LearnCard(
                        icon: "camera.macro",
                        iconColor: .purple,
                        title: "Native Plants",
                        descriptionText: "Native species co-evolved with local pollinators and wildlife. Replacing just 30 percent of lawn with natives can triple the number of butterfly species visiting your space.",
                        isHighlighted: viewModel.nativesPct > 0
                    )
                    LearnCard(
                        icon: "ladybug.fill",
                        iconColor: .orange,
                        title: "Pollinator Strips",
                        descriptionText: "A narrow strip of wildflowers provides nectar, pollen, and overwintering habitat. Pollinator strips act as corridors connecting fragmented green spaces across urban areas.",
                        isHighlighted: viewModel.pollinatorStrip
                    )
                    LearnCard(
                        icon: "drop.triangle.fill",
                        iconColor: .blue,
                        title: "Reduce Impervious Surfaces",
                        descriptionText: "Impervious surfaces like concrete prevent water absorption, increase flooding, and raise temperatures. Permeable alternatives let rain soak in, recharging groundwater and filtering pollutants.",
                        isHighlighted: viewModel.reduceImperviousPct > 0
                    )
                }
                .padding()
            }
            .ecoPage()
            .navigationTitle("Learn")
            .onAppear {
                if viewModel.hasCapturedScan {
                    viewModel.hasVisitedLearn = true
                }
            }
        }
    }

    // MARK: - Result Summary Card

    private var resultSummaryCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(resultSummaryTitle)
                .font(.headline)
                .accessibilityAddTraits(.isHeader)

            Text("You improved Biodiversity Potential from \(Int(viewModel.baseScore)) to \(Int(viewModel.finalScore)) (\(deltaFormatted)).")
                .font(.body)
                .accessibilityLabel("You improved Biodiversity Potential from \(Int(viewModel.baseScore)) to \(Int(viewModel.finalScore)), \(deltaFormatted).")

            if !viewModel.topTwoContributors.isEmpty {
                HStack(spacing: 8) {
                    ForEach(Array(viewModel.topTwoContributors.enumerated()), id: \.offset) { _, pair in
                        Text("\(pair.label): +\(Int(pair.points))")
                            .font(.caption.weight(.medium))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.green.opacity(0.15), in: Capsule())
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Top contributors: \(viewModel.topTwoContributors.map { "\($0.label) plus \(Int($0.points))" }.joined(separator: ", "))")
            }

            // Personalized recommendations
            if !viewModel.personalizedRecommendations.isEmpty {
                Divider().opacity(0.4)

                VStack(alignment: .leading, spacing: 6) {
                    ForEach(Array(viewModel.personalizedRecommendations.enumerated()), id: \.offset) { _, rec in
                        HStack(alignment: .top, spacing: 6) {
                            Image(systemName: "lightbulb.fill")
                                .font(.caption)
                                .foregroundStyle(.yellow)
                            Text(rec)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Recommendations: \(viewModel.personalizedRecommendations.joined(separator: ". "))")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(viewModel.scoreColor.opacity(0.08))
                )
        }
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(viewModel.scoreColor.opacity(0.25), lineWidth: 0.5)
        )
    }

    private var resultSummaryTitle: String {
        if viewModel.currentScenarioName.isEmpty {
            return "Your Result"
        }
        return "Result for \(viewModel.currentScenarioName)"
    }

    private var deltaFormatted: String {
        let d = viewModel.deltaScore
        if d >= 0 {
            return "+\(Int(d))"
        }
        return "\(Int(d))"
    }
}

// MARK: - Learn Card

private struct LearnCard: View {
    let icon: String
    let iconColor: Color
    let title: String
    let descriptionText: String
    var isHighlighted: Bool = false

    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(iconColor)
                Text(title)
                    .font(.headline)
                if isHighlighted {
                    Spacer()
                    Text("You did this")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.green)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.green.opacity(0.15), in: Capsule())
                        .accessibilityLabel("You did this")
                }
            }
            .accessibilityElement(children: .combine)

            Text(descriptionText)
                .font(.body)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(backgroundView)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(borderOverlay)
    }

    @ViewBuilder
    private var backgroundView: some View {
        if reduceTransparency {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(uiColor: .secondarySystemBackground))
        } else {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(.ultraThinMaterial)
        }
    }

    @ViewBuilder
    private var borderOverlay: some View {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .strokeBorder(
                isHighlighted ? Color.green.opacity(0.5) : Color.white.opacity(0.18),
                lineWidth: isHighlighted ? 1.5 : 0.5
            )
    }
}

// MARK: - Preview

#Preview {
    let vm = HabitatViewModel()
    vm.hasCapturedScan = true
    vm.currentScenarioName = "Concrete Lot"
    vm.trees = 3
    vm.pollinatorStrip = true
    return LearnView()
        .environmentObject(vm)
}
