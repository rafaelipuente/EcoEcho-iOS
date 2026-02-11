import SwiftUI

/// First-launch welcome overlay. Dismisses on "Get Started" by setting hasSeenWelcome to true.
struct WelcomeOverlay: View {
    @Binding var hasSeenWelcome: Bool

    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .accessibilityHidden(true)

            VStack(spacing: 24) {
                Text("EcoEcho")
                    .font(.largeTitle.weight(.bold))
                    .accessibilityAddTraits(.isHeader)

                Text("Scan a space, estimate habitat quality, and test greening changes—fully on-device.")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
                    .accessibilityLabel("Scan a space, estimate habitat quality, and test greening changes, fully on device.")

                HStack(spacing: 10) {
                    chip("Offline")
                    chip("Transparent Score")
                    chip("Local Action")
                }
                .padding(.vertical, 8)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Offline. Transparent Score. Local Action.")

                Button("Get Started") {
                    hasSeenWelcome = true
                }
                .buttonStyle(.borderedProminent)
                .tint(.green)
                .font(.headline)
                .padding(.top, 8)
                .accessibilityLabel("Get Started")
                .accessibilityHint("Dismisses welcome and opens the app.")
            }
            .padding(32)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .padding(24)
        }
    }

    private func chip(_ title: String) -> some View {
        Text(title)
            .font(.subheadline.weight(.medium))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.green.opacity(0.2), in: Capsule())
    }
}

#Preview {
    WelcomeOverlay(hasSeenWelcome: .constant(false))
}
