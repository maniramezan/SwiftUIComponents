@testable import Components
import SwiftUI
import Testing

extension ComponentSnapshotTests {

    // MARK: - Pill Chip

    @Test
    @MainActor func designPillChips() {
        let view = HStack(spacing: 8) {
            PillChip("All", isSelected: true) {}
            PillChip("Active", isSelected: false) {}
            PillChip("Archived", isSelected: false) {}
        }
        .padding()

        assertComponentSnapshot(view, size: CGSize(width: 320, height: 60))
    }
}
