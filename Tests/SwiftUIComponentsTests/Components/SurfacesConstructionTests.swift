@testable import Components
import SwiftUI
import Testing

@Test("Surfaces components are constructible")
@MainActor
func surfacesComponentsAreConstructible() {
    _ = Text("Error")
        .designTextStyle(.error)
        .designCardSurface()
    _ = Text("Adaptive").designAdaptiveSurface()
    _ = Text("Adaptive Tinted").designAdaptiveSurface(tint: .blue.opacity(0.2))
    _ = Text("Selectable").designSelectableCardSurface(isSelected: false)
    _ = Text("Selectable On").designSelectableCardSurface(isSelected: true)
    _ = FlipCard {
        Text("Front")
    } back: {
        Text("Back")
    }
    _ = FlipCard(initiallyFaceUp: false, axis: .vertical) {
        Text("Front")
    } back: {
        Text("Back")
    }
    _ = FlipCard(isFaceUp: .constant(true)) {
        Text("Front")
    } back: {
        Text("Back")
    }
}
