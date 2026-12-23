import DesignSystem
import Foundation
import SwiftUI
import Testing

@testable import Components

@MainActor
@Suite("ThemeProgressViewStyle")
struct ThemeProgressViewStyleTests {

    @Test("clamps out-of-range and non-finite fractions")
    func clampsFractions() {
        #expect(ThemeProgressMetrics.clamped(-0.5) == 0)
        #expect(ThemeProgressMetrics.clamped(0.25) == 0.25)
        #expect(ThemeProgressMetrics.clamped(1.5) == 1)
        #expect(ThemeProgressMetrics.clamped(.nan) == 0)
    }

    @Test("indeterminate segment starts off the leading edge and ends past the trailing edge")
    func sweepOffsetSpansTrack() {
        #expect(ThemeProgressMetrics.sweepOffset(trackWidth: 100, phase: 0) == -30)
        #expect(ThemeProgressMetrics.sweepOffset(trackWidth: 100, phase: 1) == 100)
    }

    @Test("under Reduce Motion the indeterminate segment is centered and pulses, never leading-aligned")
    func reducedMotionSegmentIsNotAFraction() {
        let segments = [0, 0.25, 0.5, 0.75].map {
            ThemeProgressMetrics.indeterminateSegment(trackWidth: 100, phase: $0, reducingMotion: true)
        }
        for segment in segments {
            #expect(segment.width == 30)
            #expect(segment.offset == 35)
        }
        #expect(segments[0].opacity == ThemeProgressMetrics.minimumPulseOpacity)
        #expect(segments[2].opacity == 1)
        #expect(segments[1].opacity > segments[0].opacity)
    }

    @Test("with motion the indeterminate segment sweeps at full opacity")
    func movingSegment() {
        let segment = ThemeProgressMetrics.indeterminateSegment(trackWidth: 100, phase: 0, reducingMotion: false)
        #expect(segment == ThemeProgressSegment(width: 30, offset: -30))
    }

    @Test("sweep phase stays within one period")
    func phaseIsBounded() {
        let phase = ThemeProgressMetrics.phase(at: Date(timeIntervalSinceReferenceDate: 12_345.6))
        #expect(phase >= 0)
        #expect(phase < 1)
    }

    @Test(arguments: [ColorScheme.light, ColorScheme.dark])
    func progressTrackUsesTheThickStrokeInsteadOfSpacing(colorScheme: ColorScheme) {
        let stroke = DefaultStroke(thick: 7)
        let progress = ProgressView(value: 0.5)
            .progressViewStyle(ThemeProgressViewStyle())
            .designTheme(DefaultTheme(spacing: DefaultSpacing(halfUnit: 12), stroke: stroke))
            .environment(\.colorScheme, colorScheme)
        let renderer = ImageRenderer(content: progress)
        renderer.proposedSize = ProposedViewSize(width: 160, height: nil)

        var height: CGFloat?
        renderer.render { size, _ in height = size.height }
        #expect(height == stroke.thick)
    }

    @Test("renders determinate, labelled, and indeterminate progress")
    func rendersVariants() {
        renderForCoverage(
            VStack {
                ProgressView(value: 0.4)
                ProgressView("Uploading", value: 2, total: 4)
                ProgressView(value: 0.75) {
                    Text("Syncing")
                } currentValueLabel: {
                    Text("3 of 4")
                }
                ProgressView()
            }
            .progressViewStyle(ThemeProgressViewStyle())
        )
        renderForCoverage(ProgressView(value: 0.5).progressViewStyle(ThemeProgressViewStyle(tint: .green)))
    }
}
