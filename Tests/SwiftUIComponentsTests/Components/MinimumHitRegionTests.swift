import SwiftUI
import Testing

@testable import Components

@Suite("Minimum hit region")
struct MinimumHitRegionTests {
    private func bounds(of size: CGSize) -> CGRect {
        MinimumHitRegion(shape: Rectangle(), minimum: 44)
            .path(in: CGRect(origin: .zero, size: size))
            .boundingRect
    }

    @Test("Only the sides shorter than the minimum grow, evenly")
    func growsShortSides() {
        #expect(bounds(of: CGSize(width: 100, height: 32)) == CGRect(x: 0, y: -6, width: 100, height: 44))
        #expect(bounds(of: CGSize(width: 24, height: 60)) == CGRect(x: -10, y: 0, width: 44, height: 60))
    }

    @Test("A shape at or above the minimum keeps its bounds")
    func keepsLargeShapes() {
        #expect(bounds(of: CGSize(width: 44, height: 44)) == CGRect(x: 0, y: 0, width: 44, height: 44))
    }
}
