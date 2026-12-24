import DesignSystem
import SwiftUI

#if canImport(AppKit)
    import AppKit
    import Testing
#endif

/// Flat, easily told apart colors for tests that look at rendered pixels.
struct ProbeColors: ColorTheme {
    var containerSecondary = Color.black
    var primary = Color(.sRGB, red: 1, green: 0, blue: 0)
    var onPrimary = Color.black
    var textPrimary = Color.white
    let background = Color.black
    let container = Color.black
    let textSecondary = Color.white
    let textTertiary = Color.white
    let border = Color.clear
    let separator = Color.clear
    let error = Color.white
    let onError = Color.black
    let success = Color.white
    let warning = Color.white
    let disabled = Color.white
    let shadow = Color.clear
}

#if canImport(AppKit)
    extension NSBitmapImageRep {
        /// Counts the pixels in `columns` whose sRGB components satisfy `matches`.
        func pixelCount(
            columns: Range<Int>? = nil, where matches: (_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat) -> Bool
        ) throws -> Int {
            var count = 0
            for column in columns ?? 0..<pixelsWide {
                for row in 0..<pixelsHigh {
                    let color = try #require(colorAt(x: column, y: row)?.usingColorSpace(.sRGB))
                    if matches(color.redComponent, color.greenComponent, color.blueComponent) { count += 1 }
                }
            }
            return count
        }
    }
#endif
