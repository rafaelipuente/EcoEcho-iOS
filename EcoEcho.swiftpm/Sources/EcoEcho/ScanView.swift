import SwiftUI
import AVFoundation

struct ScanView: View {
    @EnvironmentObject var viewModel: HabitatViewModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showFormula = false
    @State private var showScanningOverlay = false
    @State private var cameraAuthStatus = AVCaptureDevice.authorizationStatus(for: .video)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    StepProgressView()
                    cameraArea
                    scoreHeader
                    metricsGrid
                    formulaSection
                    captureButton
                }
                .padding()
            }
            .ecoPage()
            .navigationTitle("Scan")
            .overlay {
                if showScanningOverlay {
                    ScanOverlayView(onComplete: {
                        viewModel.mockAnalyze()
                        viewModel.goToSimulateStep()
                        showScanningOverlay = false
                    })
                }
            }
        }
    }

    // MARK: - Camera Area

    @ViewBuilder
    private var cameraArea: some View {
        switch cameraAuthStatus {
        case .authorized:
            CameraPreviewContainer()
                .frame(height: 200)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        case .notDetermined:
            cameraRequestView
        case .denied, .restricted:
            cameraDeniedView
        @unknown default:
            ViewfinderPlaceholder()
        }
    }

    private var cameraRequestView: some View {
        VStack(spacing: 12) {
            Image(systemName: "camera.fill")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
            Text("Camera access is needed to scan your space.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button("Allow Camera Access") {
                AVCaptureDevice.requestAccess(for: .video) { granted in
                    Task { @MainActor in
                        cameraAuthStatus = AVCaptureDevice.authorizationStatus(for: .video)
                    }
                }
            }
            .buttonStyle(.borderedProminent)
            .tint(.green)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 200)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(white: 0.16))
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Camera access required. Tap Allow Camera Access to grant permission.")
    }

    private var cameraDeniedView: some View {
        VStack(spacing: 12) {
            Image(systemName: "camera.slash.fill")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
            Text("Camera access was denied.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text("Open Settings → Privacy → Camera to enable access for EcoEcho.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 200)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(white: 0.16))
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Camera access denied. Open Settings, Privacy, Camera to enable access for EcoEcho.")
    }

    // MARK: - Score Header

    private var scoreHeader: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Biodiversity Potential")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)

            HStack(alignment: .firstTextBaseline, spacing: 6) {
                scoreNumberText

                Text("/ 100")
                    .font(.title3.weight(.medium))
                    .foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Biodiversity Potential Score")
            .accessibilityValue("\(Int(viewModel.finalScore)) out of 100")

            HStack(spacing: 4) {
                Image(systemName: "clock")
                    .font(.caption2)
                Text(viewModel.lastScanText)
                    .font(.caption)
            }
            .foregroundStyle(.secondary)
            .accessibilityLabel("Last scanned: \(viewModel.lastScanText)")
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

    @ViewBuilder
    private var scoreNumberText: some View {
        let text = Text("\(Int(viewModel.finalScore))")
            .font(.system(size: 56, weight: .bold, design: .rounded))
            .monospacedDigit()
            .foregroundStyle(viewModel.scoreColor)
        if reduceMotion {
            text
        } else {
            text.contentTransition(.numericText())
        }
    }

    // MARK: - Metrics Grid

    private var metricsGrid: some View {
        HStack(spacing: 12) {
            metricTile(
                icon: "leaf.fill",
                iconColor: .green,
                title: "Vegetation",
                value: "\(Int(viewModel.vegetationPct))%"
            )
            metricTile(
                icon: "square.grid.3x3.fill",
                iconColor: .gray,
                title: "Impervious",
                value: "\(Int(viewModel.imperviousPct))%"
            )
        }
    }

    private func metricTile(icon: String, iconColor: Color, title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundStyle(iconColor)
                Text(title)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
            }
            Text(value)
                .font(.title2.weight(.semibold).monospacedDigit())
        }
        .glassCard(cornerRadius: 12)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title): \(value)")
    }

    // MARK: - Formula Section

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

    // MARK: - Capture Button

    private var captureButton: some View {
        Button {
            showScanningOverlay = true
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "camera.viewfinder")
                    .font(.title3)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Capture & Analyze")
                        .font(.headline)
                    Text("Step 1: Scan your space")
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
        .accessibilityLabel("Capture and analyze habitat")
        .accessibilityHint("Runs a sample analysis and moves to the Simulate tab.")
    }
}

// MARK: - Camera Manager

/// Owns the AVCaptureSession and drives its lifecycle on a dedicated serial queue.
/// Publishes status changes on the main thread for SwiftUI observation.
private final class CameraManager: ObservableObject {
    enum Status: Equatable {
        case idle     // Not yet started
        case running  // Session active — live preview visible
        case failed   // Camera unavailable (simulator, no device, config error)
        case stopped  // Explicitly stopped (view disappeared or app backgrounded)
    }

    @Published private(set) var status: Status = .idle
    let session = AVCaptureSession()

    private let queue = DispatchQueue(label: "eco.camera", qos: .userInitiated)
    private var isConfigured = false

    /// Start (or restart) the capture session. No-op if already running.
    func start() {
        queue.async { [self] in
            guard !session.isRunning else { return }

            if !isConfigured {
                configure()
            } else {
                session.startRunning()
                DispatchQueue.main.async { self.status = .running }
            }
        }
    }

    /// Stop the capture session. No-op if not running.
    func stop() {
        queue.async { [self] in
            guard session.isRunning else { return }
            session.stopRunning()
            DispatchQueue.main.async { self.status = .stopped }
        }
    }

    /// One-time configuration: add video input, then start running.
    private func configure() {
        session.beginConfiguration()
        session.sessionPreset = .medium

        guard let device = AVCaptureDevice.default(for: .video),
              let input = try? AVCaptureDeviceInput(device: device),
              session.canAddInput(input)
        else {
            session.commitConfiguration()
            DispatchQueue.main.async { self.status = .failed }
            return
        }

        session.addInput(input)
        session.commitConfiguration()
        isConfigured = true

        session.startRunning()
        DispatchQueue.main.async { self.status = .running }
    }
}

// MARK: - Camera Preview Container

/// Layered view: ViewfinderPlaceholder is always the base layer (no black rectangle),
/// and the live camera preview fades in on top once the session is running.
/// Handles appear/disappear and scene-phase lifecycle automatically.
private struct CameraPreviewContainer: View {
    @StateObject private var manager = CameraManager()
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack {
            // Base layer — always visible, prevents any black frame
            ViewfinderPlaceholder()

            // Live preview overlays when session is running
            if manager.status == .running {
                CameraPreviewRepresentable(session: manager.session)
            }
        }
        .animation(.easeIn(duration: 0.3), value: manager.status)
        .onAppear { manager.start() }
        .onDisappear { manager.stop() }
        .onChange(of: scenePhase) { phase in
            if phase == .active { manager.start() }
            else { manager.stop() }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            manager.status == .running
                ? "Live camera preview. Point at a street corner or yard."
                : "Camera viewfinder. Point at a street corner or yard, then tap Capture to analyze."
        )
    }
}

// MARK: - Camera Preview (UIViewRepresentable)

/// Hosts an AVCaptureVideoPreviewLayer whose backing layer auto-resizes with the view.
private struct CameraPreviewRepresentable: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> CameraPreviewUIView {
        let view = CameraPreviewUIView()
        view.previewLayer.session = session
        view.previewLayer.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ uiView: CameraPreviewUIView, context: Context) {
        uiView.previewLayer.session = session
    }
}

/// UIView whose root layer is an AVCaptureVideoPreviewLayer (auto-layout friendly).
private final class CameraPreviewUIView: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
    var previewLayer: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
}

// MARK: - Viewfinder Placeholder

/// Decorative dark-gradient placeholder with grid lines and corner brackets.
/// Used as the fallback when the camera is unavailable and as the base layer
/// while the live preview starts, so the user never sees a black rectangle.
private struct ViewfinderPlaceholder: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = w * 0.75

            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(white: 0.22),
                                Color(white: 0.16)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(gridOverlay)
                    .overlay(cornerBrackets)
                    .frame(height: h)

                VStack(spacing: 6) {
                    Text("Point at a street corner / yard")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.white.opacity(0.9))
                    Text("Tap Capture to analyze.")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                }
                .padding(.bottom, 16)
            }
            .frame(height: h)
        }
        .frame(height: 200)
    }

    private var gridOverlay: some View {
        GeometryReader { g in
            let spacing: CGFloat = 24
            Path { path in
                var x: CGFloat = 0
                while x <= g.size.width {
                    path.move(to: CGPoint(x: x, y: 0))
                    path.addLine(to: CGPoint(x: x, y: g.size.height))
                    x += spacing
                }
                var y: CGFloat = 0
                while y <= g.size.height {
                    path.move(to: CGPoint(x: 0, y: y))
                    path.addLine(to: CGPoint(x: g.size.width, y: y))
                    y += spacing
                }
            }
            .stroke(Color.white.opacity(0.08), lineWidth: 0.5)
        }
    }

    private var cornerBrackets: some View {
        GeometryReader { g in
            let len: CGFloat = 28
            let stroke: CGFloat = 2.5
            let color = Color.green.opacity(0.6)

            ZStack(alignment: .topLeading) {
                bracketPath(len: len, stroke: stroke, corner: .topLeft)
                    .stroke(color, lineWidth: stroke)
                    .frame(width: len, height: len)
                    .position(x: len / 2 + 12, y: len / 2 + 12)

                bracketPath(len: len, stroke: stroke, corner: .topRight)
                    .stroke(color, lineWidth: stroke)
                    .frame(width: len, height: len)
                    .position(x: g.size.width - len / 2 - 12, y: len / 2 + 12)

                bracketPath(len: len, stroke: stroke, corner: .bottomLeft)
                    .stroke(color, lineWidth: stroke)
                    .frame(width: len, height: len)
                    .position(x: len / 2 + 12, y: g.size.height - len / 2 - 12)

                bracketPath(len: len, stroke: stroke, corner: .bottomRight)
                    .stroke(color, lineWidth: stroke)
                    .frame(width: len, height: len)
                    .position(x: g.size.width - len / 2 - 12, y: g.size.height - len / 2 - 12)
            }
        }
    }
}

private enum ViewfinderCorner {
    case topLeft, topRight, bottomLeft, bottomRight
}

private func bracketPath(len: CGFloat, stroke: CGFloat, corner: ViewfinderCorner) -> Path {
    let inset = stroke / 2
    var path = Path()
    switch corner {
    case .topLeft:
        path.move(to: CGPoint(x: inset, y: len))
        path.addLine(to: CGPoint(x: inset, y: inset))
        path.addLine(to: CGPoint(x: len, y: inset))
    case .topRight:
        path.move(to: CGPoint(x: 0, y: inset))
        path.addLine(to: CGPoint(x: len - inset, y: inset))
        path.addLine(to: CGPoint(x: len - inset, y: len))
    case .bottomLeft:
        path.move(to: CGPoint(x: inset, y: 0))
        path.addLine(to: CGPoint(x: inset, y: len - inset))
        path.addLine(to: CGPoint(x: len, y: len - inset))
    case .bottomRight:
        path.move(to: CGPoint(x: len - inset, y: len - inset))
        path.addLine(to: CGPoint(x: len - inset, y: 0))
        path.addLine(to: CGPoint(x: 0, y: 0))
    }
    return path
}

// MARK: - Preview

#Preview {
    let vm = HabitatViewModel()
    vm.vegetationPct = 35
    vm.imperviousPct = 55
    return ScanView()
        .environmentObject(vm)
}
