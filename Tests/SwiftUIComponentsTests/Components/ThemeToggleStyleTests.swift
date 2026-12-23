import DesignSystem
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

        @Test("the thumb stands out from the track in every state of a dark theme", arguments: [false, true])
        func thumbContrast(isOn: Bool) throws {
            // Dark text on a bright accent, and an off track as dark as that text.
            let theme = DefaultTheme(colors: ProbeColors())
            let host = HostedView(
                Toggle(isOn: .constant(isOn)) { EmptyView() }
                    .toggleStyle(ThemeToggleStyle())
                    .background(Color.black)
                    .designTheme(theme),
                size: CGSize(width: 100, height: 32), scale: 1
            )
            defer { host.close() }
            _ = host.waitForStableRender()
            let png = try #require(host.renderPNG())
            let bitmap = try #require(NSBitmapImageRep(data: png))
            // The thumb is a 24-point circle at one end of the 52-point track.
            let thumb = try #require(bitmap.colorAt(x: isOn ? 84 : 64, y: 16)?.usingColorSpace(.sRGB))
            let track = try #require(bitmap.colorAt(x: isOn ? 64 : 84, y: 16)?.usingColorSpace(.sRGB))
            #expect(abs(thumb.redComponent - track.redComponent) > 0.5)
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
