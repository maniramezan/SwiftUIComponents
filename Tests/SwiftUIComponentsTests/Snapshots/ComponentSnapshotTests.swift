import SnapshotTesting
import SwiftUI
import Testing

#if canImport(UIKit)
    import UIKit
#elseif canImport(AppKit)
    import AppKit
#endif

/// Snapshot tests that generate DocC documentation images.
///
/// These tests **always run in record mode** — they write PNGs into the
/// `__Snapshots__` directory and never perform pixel-level comparison. The
/// written files are not committed to the repository; instead, the CI
/// docs workflow picks them up via `Scripts/copy-snapshots-to-docc.sh`
/// and injects them into the DocC resource bundle before building the
/// documentation archive.
///
/// ## Generating images locally
///
/// ```bash
/// # Render images and copy them into DocC Resources (for local preview):
/// ./Scripts/render-docc-snapshots.sh
/// ./Scripts/copy-snapshots-to-docc.sh
///
/// # Then preview the docs:
/// swift package --disable-sandbox preview-documentation --target Components
/// ```
@Suite("Component Snapshots")
struct ComponentSnapshotTests {}

// MARK: - Helpers

extension ComponentSnapshotTests {

    /// The path that names the `__Snapshots__/ComponentSnapshotTests` directory for every
    /// family extension, which the DocC snapshot scripts read.
    static var snapshotFile: StaticString { #filePath }

    /// Renders `view` at `size` and writes it to the `__Snapshots__` directory.
    ///
    /// This helper always uses `record: .all` — it never compares against a
    /// previously stored baseline. The goal is image generation, not regression
    /// detection. Pixel-level regression tests live in the main test suite using
    /// standard `assertSnapshot` calls with stored baselines.
    @MainActor
    func assertComponentSnapshot<V: View>(
        _ view: V,
        size: CGSize,
        file: StaticString = snapshotFile,
        function: String = #function,
        line: UInt = #line
    ) {
        withSnapshotTesting(record: .all) {
            #if canImport(UIKit)
                assertSnapshot(
                    of: view,
                    as: .image(layout: .fixed(width: size.width, height: size.height)),
                    file: file,
                    testName: function,
                    line: line
                )
            #elseif canImport(AppKit)
                let hostingView = NSHostingController(rootView: view)
                hostingView.view.frame = CGRect(origin: .zero, size: size)
                assertSnapshot(
                    of: hostingView.view,
                    as: .image(size: size),
                    file: file,
                    testName: function,
                    line: line
                )
            #endif
        }
    }
}
