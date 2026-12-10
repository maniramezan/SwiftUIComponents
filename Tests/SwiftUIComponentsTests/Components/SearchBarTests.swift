import SwiftUI
import Testing

@testable import Components

@MainActor
@Suite("Search bar field identifier")
struct SearchBarTests {
    @Test("the field identifier defaults to nil")
    func defaultsToNil() {
        #expect(SearchBar(text: .constant("")).fieldIdentifier == nil)
    }

    @Test("the builder sets and clears the field identifier")
    func builderSetsAndClears() {
        let identified = SearchBar(text: .constant("")).fieldAccessibilityIdentifier("search.field")
        #expect(identified.fieldIdentifier == "search.field")
        #expect(identified.fieldAccessibilityIdentifier(nil).fieldIdentifier == nil)
    }
}
