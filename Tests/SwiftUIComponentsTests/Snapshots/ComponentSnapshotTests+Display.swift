@testable import Components
import SwiftUI
import Testing

extension ComponentSnapshotTests {

    // MARK: - Badge

    @Test
    @MainActor func designBadges() {
        let view = HStack(spacing: 8) {
            Badge("Beta")
            Badge("New", isProminent: true)
        }
        .padding()

        assertComponentSnapshot(view, size: CGSize(width: 200, height: 60))
    }

    // MARK: - Text Styles

    @Test
    @MainActor func designTextStyles() {
        let view = VStack(alignment: .leading, spacing: 8) {
            Text("Title").designTextStyle(.title)
            Text("Headline").designTextStyle(.headline)
            Text("Body").designTextStyle(.body)
            Text("Secondary").designTextStyle(.secondary)
            Text("Caption").designTextStyle(.caption)
            Text("Error").designTextStyle(.error)
        }
        .padding()

        assertComponentSnapshot(view, size: CGSize(width: 320, height: 260))
    }

    // MARK: - Containers

    @Test
    @MainActor func designContainers() {
        let view = VStack(spacing: 12) {
            Container(style: .card) { Text("Card container") }
            Container(style: .elevated) { Text("Elevated container") }
            Container(style: .outlined) { Text("Outlined container") }
        }
        .padding()

        assertComponentSnapshot(view, size: CGSize(width: 320, height: 260))
    }
}
