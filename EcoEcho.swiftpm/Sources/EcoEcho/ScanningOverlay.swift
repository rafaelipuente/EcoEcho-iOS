import SwiftUI

/// Full-width overlay shown during "Capture & Analyze."
/// Displays a progress bar + status text for ~1.2 s, then fires `onComplete`.
/// Falls back to a simple spinner when Reduce Motion is enabled.
struct ScanOverlayView: View {
    var onComplete: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progress: CGFloat = 0

    private let duration: TimeInterval = 1.2

    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .accessibilityHidden(true)

            VStack(spacing: 16) {
                Image(systemName: "viewfinder")
                    .font(.system(size: 32))
                    .foregroundStyle(.green)
                    .accessibilityHidden(true)

                Text("Analyzing vegetation vs impervious surfaces…")
                    .font(.headline)
                    .multilineTextAlignment(.center)
                    .accessibilityLabel("Analyzing vegetation versus impervious surfaces")

                if reduceMotion {
                    ProgressView()
                        .scaleEffect(1.2)
                        .accessibilityLabel("Analysis in progress")
                } else {
                    progressBar
                }

                Text("Estimating biodiversity potential…")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 32)
            .frame(maxWidth: .infinity)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .padding(.horizontal, 20)
        }
        .onAppear(perform: startScan)
    }

    // MARK: - Progress Bar

    private var progressBar: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.green.opacity(0.2))
                    .frame(height: 6)
                Capsule()
                    .fill(Color.green)
                    .frame(width: geo.size.width * progress, height: 6)
            }
        }
        .frame(height: 6)
        .clipShape(Capsule())
        .accessibilityLabel("Scan progress")
        .accessibilityValue("\(Int(progress * 100)) percent")
    }

    // MARK: - Lifecycle

    private func startScan() {
        if !reduceMotion {
            withAnimation(.easeInOut(duration: duration)) {
                progress = 1.0
            }
        }
        Task {
            try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
            await MainActor.run { onComplete() }
        }
    }
}

// MARK: - Preview

#Preview {
    ScanOverlayView(onComplete: {})
}
