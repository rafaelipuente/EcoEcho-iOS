import SwiftUI

// MARK: - Eco Background

/// A full-screen organic aurora background with blurred blobs.
/// Automatically falls back to a solid fill when Reduce Transparency is on.
struct EcoBackground: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some View {
        if reduceTransparency {
            solidFallback
        } else {
            ZStack {
                auroraGradient
                blobLayer
            }
            .ignoresSafeArea()
        }
    }

    // MARK: - Aurora Gradient

    private var auroraGradient: some View {
        LinearGradient(
            colors: colorScheme == .dark ? darkColors : lightColors,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }

    private var lightColors: [Color] {
        [
            Color(red: 0.89, green: 0.96, blue: 0.90),   // mint cream
            Color(red: 0.85, green: 0.94, blue: 0.88),   // soft sage
            Color(red: 0.93, green: 0.95, blue: 0.87),   // pale lime
            Color(red: 0.88, green: 0.93, blue: 0.96)    // powder blue
        ]
    }

    private var darkColors: [Color] {
        [
            Color(red: 0.06, green: 0.12, blue: 0.09),   // deep forest
            Color(red: 0.08, green: 0.14, blue: 0.12),   // dark teal
            Color(red: 0.10, green: 0.13, blue: 0.08),   // mossy dark
            Color(red: 0.07, green: 0.11, blue: 0.14)    // night sea
        ]
    }

    // MARK: - Blob Layer

    private var blobLayer: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                blob(color: blobGreen, size: w * 0.7, x: w * 0.15, y: h * 0.10)
                blob(color: blobTeal,  size: w * 0.55, x: w * 0.70, y: h * 0.30)
                blob(color: blobLime,  size: w * 0.6,  x: w * 0.25, y: h * 0.65)
                blob(color: blobBlue,  size: w * 0.5,  x: w * 0.80, y: h * 0.80)
            }
        }
        .ignoresSafeArea()
    }

    private func blob(color: Color, size: CGFloat, x: CGFloat, y: CGFloat) -> some View {
        Circle()
            .fill(color)
            .frame(width: size, height: size)
            .blur(radius: size * 0.45)
            .position(x: x, y: y)
    }

    private var blobGreen: Color {
        colorScheme == .dark
            ? Color.green.opacity(0.10)
            : Color.green.opacity(0.15)
    }

    private var blobTeal: Color {
        colorScheme == .dark
            ? Color.teal.opacity(0.08)
            : Color.teal.opacity(0.12)
    }

    private var blobLime: Color {
        colorScheme == .dark
            ? Color.mint.opacity(0.09)
            : Color.mint.opacity(0.14)
    }

    private var blobBlue: Color {
        colorScheme == .dark
            ? Color.blue.opacity(0.07)
            : Color.blue.opacity(0.10)
    }

    // MARK: - Solid Fallback

    private var solidFallback: some View {
        Color(uiColor: .systemBackground)
            .ignoresSafeArea()
    }
}

// MARK: - Glass Card Modifier

/// Applies a frosted-glass card style: material background, rounded corners, subtle border.
/// Falls back to an opaque secondary background when Reduce Transparency is on.
struct GlassCard: ViewModifier {
    var cornerRadius: CGFloat = 16
    var material: Material = .ultraThinMaterial

    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    func body(content: Content) -> some View {
        content
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(backgroundLayer)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(borderLayer)
    }

    @ViewBuilder
    private var backgroundLayer: some View {
        if reduceTransparency {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(Color(uiColor: .secondarySystemBackground))
        } else {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(material)
        }
    }

    private var borderLayer: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .strokeBorder(Color.white.opacity(reduceTransparency ? 0 : 0.18), lineWidth: 0.5)
    }
}

extension View {
    func glassCard(cornerRadius: CGFloat = 16, material: Material = .ultraThinMaterial) -> some View {
        modifier(GlassCard(cornerRadius: cornerRadius, material: material))
    }
}

// MARK: - Eco Page Modifier

/// Convenience: lays an EcoBackground behind the view and makes the scroll area transparent.
struct EcoPage: ViewModifier {
    func body(content: Content) -> some View {
        content
            .scrollContentBackground(.hidden)
            .background { EcoBackground() }
    }
}

extension View {
    func ecoPage() -> some View {
        modifier(EcoPage())
    }
}

// MARK: - Preview

#Preview("Light") {
    ScrollView {
        VStack(spacing: 16) {
            Text("Glass Card Demo")
                .font(.headline)
                .glassCard()

            Text("Another card with thin material")
                .font(.body)
                .glassCard(material: .thinMaterial)
        }
        .padding()
    }
    .ecoPage()
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    ScrollView {
        VStack(spacing: 16) {
            Text("Glass Card Demo")
                .font(.headline)
                .glassCard()

            Text("Another card with thin material")
                .font(.body)
                .glassCard(material: .thinMaterial)
        }
        .padding()
    }
    .ecoPage()
    .preferredColorScheme(.dark)
}
