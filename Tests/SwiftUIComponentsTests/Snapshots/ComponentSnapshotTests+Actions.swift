@testable import Components
import SwiftUI
import Testing

extension ComponentSnapshotTests {

    // MARK: - Buttons

    @Test
    @MainActor func designButtons() {
        let view = VStack(spacing: 12) {
            ThemeButton("Primary") {}
            ThemeButton("Secondary", variant: .secondary) {}
            ThemeButton("Tertiary", variant: .tertiary) {}
            ThemeButton("Delete", variant: .destructive) {}
            ThemeButton("Loading", isLoading: true) {}
        }
        .padding()
        .frame(width: 320)

        assertComponentSnapshot(view, size: CGSize(width: 320, height: 340))
    }
}
