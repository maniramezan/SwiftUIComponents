import SwiftUI
import TestCommonsUI
import Testing

@testable import Components

@MainActor
@Suite("ThemeToggleStyle", .serialized)
struct ThemeToggleStyleTests {
    @Test("a mixed toggle turns everything on, as the system toggle does")
    func activation() {
        #expect(ThemeToggleState(isOn: false, isMixed: false).valueAfterActivation)
        #expect(!ThemeToggleState(isOn: true, isMixed: false).valueAfterActivation)
        #expect(ThemeToggleState(isOn: false, isMixed: true).valueAfterActivation)
        #expect(ThemeToggleState(isOn: true, isMixed: true).valueAfterActivation)
    }

    @Test("the thumb sits in the middle when mixed")
    func thumbPosition() {
        #expect(ThemeToggleState(isOn: false, isMixed: false).thumbAlignment == .leading)
        #expect(ThemeToggleState(isOn: true, isMixed: false).thumbAlignment == .trailing)
        #expect(ThemeToggleState(isOn: false, isMixed: true).thumbAlignment == .center)
    }

    #if canImport(AppKit)
        @MainActor
        @Observable
        final class Model {
            var values: [Bool]

            init(_ values: [Bool]) {
                self.values = values
            }
        }

        private struct Host: View {
            @Bindable var model: Model

            var body: some View {
                Toggle(sources: $model.values, isOn: \.self) { Text("All") }
                    .toggleStyle(ThemeToggleStyle())
                    .padding(8)
            }
        }

        private static let size = CGSize(width: 240, height: 60)

        private func host(_ values: [Bool]) -> (Model, HostedView<Host>) {
            let model = Model(values)
            let host = HostedView(Host(model: model), size: Self.size)
            _ = host.waitForStableRender(minimumFrames: 3, requiredStableFrames: 2)
            return (model, host)
        }

        @Test("mixed is drawn differently from both on and off")
        func drawsMixed() throws {
            let renders = try [[true, false], [true, true], [false, false]].map { values in
                let (_, host) = host(values)
                defer { host.close() }
                return try #require(host.renderPNG())
            }
            #expect(Set(renders).count == 3)
        }

        @Test("activating a mixed toggle turns every source on")
        func activatesMixed() throws {
            let (model, host) = host([true, false])
            defer { host.close() }
            try click(at: CGPoint(x: 210, y: 30), in: host.window)
            #expect(model.values == [true, true])
        }
    #endif
}
