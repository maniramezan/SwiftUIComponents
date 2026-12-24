import DesignSystem
import SwiftUI
import TestCommonsUI
import Testing

@testable import Components

#if canImport(AppKit)
    import AppKit
#endif

@MainActor
struct FlipCardTests {
    // MARK: - Construction

    @Test("Self-managing FlipCard is constructible with defaults")
    func selfManagingDefaults() {
        _ = FlipCard {
            Text("Front")
        } back: {
            Text("Back")
        }
    }

    @Test(
        "Self-managing FlipCard is constructible for each starting face and axis",
        arguments: [true, false], [FlipAxis.horizontal, .vertical]
    )
    func selfManagingVariants(initiallyFaceUp: Bool, axis: FlipAxis) {
        _ = FlipCard(initiallyFaceUp: initiallyFaceUp, axis: axis) {
            Text("Front")
        } back: {
            Text("Back")
        }
    }

    @Test("Controlled FlipCard is constructible for each axis", arguments: [FlipAxis.horizontal, .vertical])
    func controlledVariants(axis: FlipAxis) {
        _ = FlipCard(isFaceUp: .constant(true), axis: axis) {
            Text("Front")
        } back: {
            Text("Back")
        }
    }

    @Test("FlipCard accepts a custom flip animation override")
    func customAnimationOverride() {
        _ = FlipCard(animation: .spring(duration: 0.5)) {
            Text("Front")
        } back: {
            Text("Back")
        }

        _ = FlipCard(isFaceUp: .constant(true), axis: .vertical, animation: .easeInOut(duration: 1)) {
            Text("Front")
        } back: {
            Text("Back")
        }
    }

    @Test("Faces accept heterogeneous content types")
    func heterogeneousFaces() {
        _ = FlipCard {
            Image(systemName: "star")
        } back: {
            VStack {
                Text("Title")
                Text("Subtitle")
            }
        }
    }

    // MARK: - Animation

    @Test("Reduce Motion replaces the theme's flip and any override with the reduced animation")
    func reducedMotionAnimation() {
        let motion = DefaultMotion(
            standardAnimation: .linear(duration: 1), reducedMotionAnimation: .linear(duration: 2))
        let override = Animation.spring(duration: 3)

        for candidate in [override, nil] {
            let reduced = FlipCard<Text, Text>.flipAnimation(override: candidate, motion: motion, reducingMotion: true)
            #expect(reduced == motion.reducedMotionAnimation)
        }
        #expect(
            FlipCard<Text, Text>.flipAnimation(override: nil, motion: motion, reducingMotion: false)
                == .linear(duration: 1))
        #expect(
            FlipCard<Text, Text>.flipAnimation(override: override, motion: motion, reducingMotion: false) == override)
    }

    // MARK: - FlipAxis

    @Test("FlipAxis is equatable and distinct per orientation")
    func flipAxisEquatable() {
        #expect(FlipAxis.horizontal != FlipAxis.vertical)
        #expect(FlipAxis.horizontal == .horizontal)
        #expect(FlipAxis.vertical == .vertical)
    }

    @Test("FlipAxis is hashable and orientations hash distinctly")
    func flipAxisHashable() {
        let axes: Set<FlipAxis> = [.horizontal, .vertical, .horizontal]
        #expect(axes == [.horizontal, .vertical])
    }

    // MARK: - Rendering (exercises FlipCardFace)

    @Test("Face-up card renders both faces via FlipCardFace")
    func faceUpRenders() {
        renderForCoverage(
            FlipCard(isFaceUp: .constant(true)) {
                Text("Front")
            } back: {
                Text("Back")
            }
        )
    }

    @Test("Face-down card renders both faces via FlipCardFace")
    func faceDownRenders() {
        renderForCoverage(
            FlipCard(isFaceUp: .constant(false)) {
                Text("Front")
            } back: {
                Text("Back")
            }
        )
    }
}

#if canImport(AppKit)
    @MainActor
    @Suite("FlipCard interaction", .serialized)
    struct FlipCardInteractionTests {
        @MainActor
        @Observable
        final class Model {
            var isFaceUp = true
            var text = ""
            var controlHasFocus = false
        }

        private struct Host<Front: View>: View {
            @Bindable var model: Model
            let front: (Bindable<Model>) -> Front

            var body: some View {
                FlipCard(isFaceUp: $model.isFaceUp, animation: .linear(duration: 0.01)) {
                    front($model)
                } back: {
                    Color.blue.frame(height: 60)
                }
            }
        }

        private static let size = CGSize(width: 300, height: 160)

        private func host<Front: View>(
            _ model: Model, @ViewBuilder front: @escaping (Bindable<Model>) -> Front
        ) -> HostedView<Host<Front>> {
            let hosted = HostedView(Host(model: model, front: front), size: Self.size)
            _ = hosted.waitForStableRender()
            return hosted
        }

        private func press(_ characters: String, keyCode: UInt16, in window: NSWindow) throws {
            for type in [NSEvent.EventType.keyDown, .keyUp] {
                let event = try #require(
                    NSEvent.keyEvent(
                        with: type, location: .zero, modifierFlags: [],
                        timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
                        context: nil, characters: characters, charactersIgnoringModifiers: characters,
                        isARepeat: false, keyCode: keyCode
                    ))
                window.sendEvent(event)
                RunLoop.current.run(until: Date().addingTimeInterval(0.05))
            }
        }

        @Test("Clicking the card flips the bound face, there and back")
        func clickTogglesBinding() throws {
            let model = Model()
            let hosted = host(model) { _ in Color.red.frame(height: 60) }
            defer { hosted.close() }

            try click(at: CGPoint(x: 150, y: 80), in: hosted.window)
            #expect(!model.isFaceUp)
            try click(at: CGPoint(x: 150, y: 80), in: hosted.window)
            #expect(model.isFaceUp)
        }

        @Test("Changing the binding from outside shows the other face")
        func externalChange() throws {
            let model = Model()
            let hosted = host(model) { _ in Color.red.frame(height: 60) }
            defer { hosted.close() }
            func isBlue() throws -> Bool {
                let png = try #require(hosted.renderPNG())
                let bitmap = try #require(NSBitmapImageRep(data: png))
                let color = try #require(bitmap.colorAt(x: bitmap.pixelsWide / 2, y: bitmap.pixelsHigh / 2))
                return color.blueComponent > color.redComponent
            }

            #expect(try !isBlue())
            model.isFaceUp = false
            _ = hosted.waitForStableRender()
            #expect(try isBlue())
        }

        @Test("Space typed into a text field on a face reaches the field and does not flip the card")
        func textFieldKeepsSpace() throws {
            let model = Model()
            let hosted = host(model) { TextField("Answer", text: $0.text) }
            defer { hosted.close() }
            let field = try #require(editableTextField(in: hosted.hosting))
            hosted.window.makeFirstResponder(field)
            RunLoop.current.run(until: Date().addingTimeInterval(0.05))

            try press(" ", keyCode: 49, in: hosted.window)
            #expect(model.text == " ")
            #expect(model.isFaceUp)
            try press("\r", keyCode: 36, in: hosted.window)
            #expect(model.isFaceUp)
        }

        private struct FocusedControl: View {
            let model: Model
            @FocusState private var isFocused: Bool

            var body: some View {
                Text("Control")
                    .focusable()
                    .focused($isFocused)
                    .onAppear { isFocused = true }
                    .onChange(of: isFocused) { model.controlHasFocus = isFocused }
            }
        }

        @Test("Space and Return do not flip the card while a control on a face has focus")
        func focusedControlKeepsKeys() throws {
            let model = Model()
            let hosted = host(model) { _ in FocusedControl(model: model) }
            defer { hosted.close() }
            try #require(model.controlHasFocus)

            try press(" ", keyCode: 49, in: hosted.window)
            #expect(model.isFaceUp)
            try press("\r", keyCode: 36, in: hosted.window)
            #expect(model.isFaceUp)
        }
    }
#endif
