import Foundation
import SwiftUI

@MainActor
final class HabitatViewModel: ObservableObject {
    enum AppTab: Int {
        case scan = 0
        case simulate = 1
        case learn = 2
    }

    @Published var vegetationPct: Double = 30
    @Published var imperviousPct: Double = 60
    @Published var lastScanDate: Date?

    @Published var trees: Int = 0
    @Published var nativesPct: Double = 0
    @Published var pollinatorStrip: Bool = false
    @Published var reduceImperviousPct: Double = 0

    @Published var selectedTab: AppTab = .scan
    @Published var guidedStep: Int = 1
    @Published var hasCapturedScan = false
    @Published var hasChangedFirstIntervention = false
    @Published var hasVisitedLearn = false
    @Published var currentScenarioName: String = ""

    var baseScore: Double {
        let rawScore = 0.6 * clampedVegetation + 0.4 * (100 - clampedImpervious)
        return rawScore.clamped(to: 0 ... 100)
    }

    var interventionBoost: Double {
        let treeBoost = Double(clampedTrees) * 8
        let nativeBoost = clampedNativesPct * 0.4
        let pollinatorBoost = pollinatorStrip ? 6.0 : 0.0
        let imperviousReductionBoost = clampedReduceImperviousPct * 0.5
        return treeBoost + nativeBoost + pollinatorBoost + imperviousReductionBoost
    }

    var finalScore: Double {
        (baseScore + interventionBoost).clamped(to: 0 ... 100)
    }

    var deltaScore: Double {
        finalScore - baseScore
    }

    var scoreBreakdownText: String {
        "Base \(baseScore.formattedRounded) plus intervention boost \(interventionBoost.formattedRounded) equals final \(finalScore.formattedRounded)."
    }

    var explanation: String {
        var details: [String] = []

        if clampedTrees > 0 {
            details.append("\(clampedTrees) tree\(clampedTrees == 1 ? "" : "s") add canopy and habitat.")
        }
        if clampedNativesPct > 0 {
            details.append("\(Int(clampedNativesPct)) percent native planting supports local species.")
        }
        if pollinatorStrip {
            details.append("A pollinator strip increases food and shelter for insects.")
        }
        if clampedReduceImperviousPct > 0 {
            details.append("Reducing impervious surfaces improves water absorption.")
        }

        if details.isEmpty {
            return "No interventions yet. Add trees, native plants, pollinator habitat, or reduce impervious area to raise biodiversity potential."
        }

        return details.joined(separator: " ")
    }

    var baseExplanation: String {
        "Base score uses 60 percent vegetation and 40 percent low-impervious balance."
    }

    struct BoostItem: Identifiable {
        let id: String
        let label: String
        let points: Double
        let reason: String
        var formattedPoints: String {
            points == 0 ? "+0" : String(format: "+%.0f", points)
        }
    }

    var boostBreakdown: [BoostItem] {
        [
            BoostItem(
                id: "trees",
                label: "Trees",
                points: Double(clampedTrees) * 8,
                reason: clampedTrees > 0
                    ? "\(clampedTrees) tree\(clampedTrees == 1 ? "" : "s") add canopy and habitat"
                    : "Add up to 5 trees for canopy cover"
            ),
            BoostItem(
                id: "natives",
                label: "Natives",
                points: clampedNativesPct * 0.4,
                reason: clampedNativesPct > 0
                    ? "\(Int(clampedNativesPct))% native planting supports local species"
                    : "Replace lawn with native plants"
            ),
            BoostItem(
                id: "pollinator",
                label: "Pollinator",
                points: pollinatorStrip ? 6 : 0,
                reason: pollinatorStrip
                    ? "Strip provides nectar and insect shelter"
                    : "Toggle on for pollinator habitat"
            ),
            BoostItem(
                id: "impervious",
                label: "Permeable",
                points: clampedReduceImperviousPct * 0.5,
                reason: clampedReduceImperviousPct > 0
                    ? "Reducing \(Int(clampedReduceImperviousPct))% impervious improves water absorption"
                    : "Remove pavement for permeable ground"
            )
        ]
    }

    var scoreColor: Color {
        switch finalScore {
        case 0 ..< 30: return .red
        case 30 ..< 55: return .orange
        case 55 ..< 75: return .yellow
        default: return .green
        }
    }

    var lastScanText: String {
        guard let lastScanDate else {
            return "Not scanned yet"
        }
        return Self.scanTimeFormatter.string(from: lastScanDate)
    }

    var hasAnyIntervention: Bool {
        trees > 0 || nativesPct > 0 || pollinatorStrip || reduceImperviousPct > 0
    }

    /// Top 2 intervention contributors by boost points (non-zero), sorted descending.
    var topTwoContributors: [(label: String, points: Double)] {
        boostBreakdown
            .filter { $0.points > 0 }
            .sorted { $0.points > $1.points }
            .prefix(2)
            .map { ($0.label, $0.points) }
    }

    /// 1–2 personalized recommendations based on which interventions were or weren't used.
    var personalizedRecommendations: [String] {
        var recs: [String] = []

        // Positive reinforcement for what they DID
        if trees > 0 {
            recs.append("Trees were your biggest lever — each adds +8 points of canopy habitat.")
        }
        if nativesPct > 0 && recs.count < 2 {
            recs.append("Native plants at \(Int(nativesPct))% support local pollinators year-round.")
        }
        if pollinatorStrip && recs.count < 2 {
            recs.append("Your pollinator strip creates a vital corridor for bees and butterflies.")
        }
        if reduceImperviousPct > 0 && recs.count < 2 {
            recs.append("Removing \(Int(reduceImperviousPct))% pavement lets rainwater nourish soil biology.")
        }

        // Gentle nudge for what they DIDN'T try
        if recs.count < 2 && trees == 0 {
            recs.append("Next step: try adding trees — each contributes the biggest single boost (+8).")
        }
        if recs.count < 2 && nativesPct == 0 {
            recs.append("Next step: replace some lawn with natives to triple butterfly visits.")
        }
        if recs.count < 2 && !pollinatorStrip {
            recs.append("Next step: a pollinator strip adds +6 points and bridges green patches.")
        }
        if recs.count < 2 && reduceImperviousPct == 0 {
            recs.append("Next step: reduce impervious area to improve water absorption and soil life.")
        }

        return Array(recs.prefix(2))
    }

    func mockAnalyze() {
        let preset = presets[presetIndex]
        vegetationPct = preset.vegetation
        imperviousPct = preset.impervious
        lastScanDate = Date()
        currentScenarioName = scenarioNames[presetIndex]

        trees = 0
        nativesPct = 0
        pollinatorStrip = false
        reduceImperviousPct = 0

        hasCapturedScan = true
        hasChangedFirstIntervention = false
        guidedStep = 2

        presetIndex = (presetIndex + 1) % presets.count
    }

    func goToSimulateStep() {
        selectedTab = .simulate
    }

    func registerInterventionChangeIfNeeded() {
        guard hasCapturedScan else { return }
        guard hasAnyIntervention else { return }
        guard !hasChangedFirstIntervention else { return }

        hasChangedFirstIntervention = true
        guidedStep = 3
    }

    func goToLearnStep() {
        selectedTab = .learn
        hasVisitedLearn = true
    }

    private var clampedVegetation: Double {
        vegetationPct.clamped(to: 0 ... 100)
    }

    private var clampedImpervious: Double {
        imperviousPct.clamped(to: 0 ... 100)
    }

    private var clampedTrees: Int {
        min(max(trees, 0), 5)
    }

    private var clampedNativesPct: Double {
        nativesPct.clamped(to: 0 ... 50)
    }

    private var clampedReduceImperviousPct: Double {
        reduceImperviousPct.clamped(to: 0 ... 30)
    }

    private var presetIndex = 0

    private let presets: [(vegetation: Double, impervious: Double)] = [
        (vegetation: 22, impervious: 70),
        (vegetation: 44, impervious: 48),
        (vegetation: 58, impervious: 30)
    ]

    private let scenarioNames = ["Concrete Lot", "Suburban Lawn", "Park Edge"]

    private static let scanTimeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        return formatter
    }()
}

private extension Double {
    func clamped(to range: ClosedRange<Double>) -> Double {
        min(max(self, range.lowerBound), range.upperBound)
    }

    var formattedRounded: String {
        String(format: "%.0f", self)
    }
}
