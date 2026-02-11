// swift-tools-version: 5.9
import PackageDescription
import AppleProductTypes

let cameraPurpose = "EcoEcho uses the camera to scan urban spaces for habitat assessment."

let package = Package(
    name: "EcoEcho",
    platforms: [
        .iOS("16.0")
    ],
    products: [
        .iOSApplication(
            name: "EcoEcho",
            targets: ["EcoEcho"],
            teamIdentifier: "rafaelipuente@gmail.com",
            displayVersion: "1.0",
            bundleVersion: "1",
            supportedDeviceFamilies: [
                .phone,
                .pad
            ],
            supportedInterfaceOrientations: [
                .portrait,
                .landscapeLeft,
                .landscapeRight
            ],
            capabilities: [
                .camera(purposeString: cameraPurpose)
            ]
        )
    ],
    targets: [
        .executableTarget(
            name: "EcoEcho",
            path: "Sources/EcoEcho"
        )
    ]
)

// TODO: If your template includes a separate Info.plist, ensure
// NSCameraUsageDescription matches `cameraPurpose` exactly.
