@testable import Components
import DesignSystem
import Foundation
import SwiftUI
import Testing

@Test("Display components are constructible")
@MainActor
func displayComponentsAreConstructible() {
    _ = Container {
        Text("Content")
    }
    _ = Badge("Beta")
    _ = DesignText("Localized label", slot: .headlineSemibold)
    _ = DesignText(verbatim: "Verbatim label", slot: .captionSemibold)
        .foregroundStyle(Color.secondary)
    _ = FlowLayout(spacing: 8, lineSpacing: 8) {
        Text("A")
        Text("B")
    }
    _ = SectionHeader(title: "Recent")
    _ = SectionHeader(title: "Recent Items", actionLabel: "See All") {}
    _ = AttributedString(markdownOrPlainText: "**Bold** text")
    _ = AttributedString(markdownOrPlainText: "Plain text")
    _ = CachedAsyncImage(url: URL(string: "https://example.com/a.png")) { image in
        image
    } placeholder: {
        Color.gray
    }
    .imageCache(StubCache())
}

private actor StubCache: ImageCacheStore {
    func imageData(for url: URL) async throws -> Data { Data() }
    func removeValue(for url: URL) async throws {}
}
