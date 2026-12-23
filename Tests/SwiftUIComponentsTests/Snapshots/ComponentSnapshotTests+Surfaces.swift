@testable import Components
import SwiftUI
import Testing

extension ComponentSnapshotTests {

    // MARK: - Surfaces

    @Test
    @MainActor func designCardSurface() {
        let view = Text("Card Surface")
            .padding()
            .designCardSurface()
            .padding()

        assertComponentSnapshot(view, size: CGSize(width: 320, height: 100))
    }

    @Test
    @MainActor func designCapsuleSurface() {
        let view = HStack(spacing: 12) {
            Text("Default")
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .designCapsuleSurface()
            Text("Selected")
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .designCapsuleSurface(isSelected: true)
        }
        .padding()

        assertComponentSnapshot(view, size: CGSize(width: 320, height: 80))
    }

    @Test
    @MainActor func designInputSurface() {
        let view = Text("Input field")
            .padding()
            .designInputSurface()
            .padding()

        assertComponentSnapshot(view, size: CGSize(width: 320, height: 100))
    }

    // MARK: - Adaptive Surfaces

    @Test
    @MainActor func designAdaptiveSurface() {
        let view = VStack(spacing: 16) {
            Text("Default")
                .padding()
                .designAdaptiveSurface()
            Text("With Tint")
                .padding()
                .designAdaptiveSurface(tint: .blue.opacity(0.2))
            Text("Selected")
                .padding()
                .designSelectableCardSurface(isSelected: true)
            Text("Unselected")
                .padding()
                .designSelectableCardSurface(isSelected: false)
        }
        .padding()
        .frame(width: 320)
        .background(Color.teal.opacity(0.3))

        assertComponentSnapshot(view, size: CGSize(width: 320, height: 280))
    }
}
