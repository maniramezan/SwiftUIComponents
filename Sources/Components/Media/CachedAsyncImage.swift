import DesignSystem
import ImageIO
import OSLog
import SwiftUI

#if canImport(UIKit)
    import UIKit
#elseif canImport(AppKit)
    import AppKit
#endif

/// Loads an image from a URL through the environment's `ImageCacheStore`, decodes it once
/// off the main actor, and re-uses the decoded result across re-renders.
///
/// Inject the store with `.imageCache(_:)`, once near the root or around a single view.
/// Without one, a view with a URL logs a fault and keeps its placeholder.
///
/// The store owns caching policy. The view retains only its current decoded
/// image; it never shares decoded results between stores. A request consists of the
/// URL and the store's reference identity. Replacing either restarts loading.
///
/// While the URL is still being fetched the `placeholder` view is shown.
/// Passing a `nil` URL keeps the placeholder visible without scheduling any
/// load.
///
/// ```swift
/// ContentView()
///     .imageCache(MyAppImageCache.shared)
///
/// // Then in any descendant view:
/// CachedAsyncImage(url: profile.avatarURL) { image in
///     image.resizable().scaledToFill()
/// } placeholder: {
///     Color.gray.opacity(0.2)
/// }
/// ```
@MainActor
public struct CachedAsyncImage<Content: View, Placeholder: View>: View {

    private let url: URL?
    @ViewBuilder private let content: (Image) -> Content
    @ViewBuilder private let placeholder: () -> Placeholder

    @State private var loader = CachedImageLoader()
    @Environment(\.imageCache) private var cache

    /// Creates a cached async image view that loads through the environment's cache.
    ///
    /// - Parameters:
    ///   - url: The image URL. Pass `nil` to leave the placeholder showing
    ///     without starting a load.
    ///   - content: Builder invoked with the decoded `Image` once available.
    ///     Apply `resizable()`, `scaledToFill()`, and any other styling here.
    ///   - placeholder: Builder invoked while the image is unavailable
    ///     (either still loading, or the URL was `nil`).
    public init(
        url: URL?,
        @ViewBuilder content: @escaping (Image) -> Content,
        @ViewBuilder placeholder: @escaping () -> Placeholder
    ) {
        self.url = url
        self.content = content
        self.placeholder = placeholder
    }

    /// Displays the current request's decoded image or its placeholder.
    public var body: some View {
        let request = CachedImageRequest(url: url, cache: cache)
        Group {
            if loader.request == request, let image = loader.image {
                content(image)
            } else {
                placeholder()
            }
        }
        .task(id: request) {
            await loader.load(url: url, cache: cache)
        }
    }
}

struct CachedImageRequest: Equatable {
    let url: URL?
    let storeID: ObjectIdentifier?

    init(url: URL?, cache: (any ImageCacheStore)?) {
        self.url = url
        self.storeID = cache.map(ObjectIdentifier.init)
    }
}

@MainActor
@Observable
final class CachedImageLoader {
    private(set) var image: Image?
    private(set) var request: CachedImageRequest?
    private var store: (any ImageCacheStore)?
    private static let logger = Logger(subsystem: "com.swiftuicomponents", category: "CachedAsyncImage")

    func load(url: URL?, cache: (any ImageCacheStore)?) async {
        let incoming = CachedImageRequest(url: url, cache: cache)
        if request == incoming, image != nil { return }
        request = incoming
        store = cache
        image = nil
        guard let url else { return }
        guard let cache else {
            Self.logger.fault("CachedAsyncImage has a URL but no image cache; apply imageCache(_:) above it")
            return
        }
        do {
            let data = try await cache.imageData(for: url)
            guard !Task.isCancelled, request == incoming else { return }
            let decoded = await CachedImageDecoder.decode(data)
            guard !Task.isCancelled, request == incoming else { return }
            guard let decoded else {
                try? await cache.removeValue(for: url)
                Self.logger.error("Cached image data could not decode")
                return
            }
            image = decoded
        } catch is CancellationError {
            return
        } catch {
            guard !Task.isCancelled, request == incoming else { return }
            Self.logger.error("Failed to load cached image: \(error.localizedDescription, privacy: .public)")
        }
    }
}

// MARK: - Decoding

/// Turns image bytes into a ready-to-draw `Image` away from the main actor, so a large image
/// doesn't stall scrolling when it arrives.
enum CachedImageDecoder {
    /// Decodes `data`, or returns `nil` when it isn't an image.
    ///
    /// - Parameters:
    ///   - data: The encoded image bytes.
    ///   - onDecode: Called on the thread that decoded, for tests.
    nonisolated static func decode(_ data: Data, onDecode: @Sendable () -> Void = {}) async -> Image? {
        #if canImport(UIKit)
            guard let image = UIImage(data: data) else { return nil }
            // `UIImage(data:)` defers decoding to the first draw, which happens on the main thread.
            let prepared = await image.byPreparingForDisplay() ?? image
            onDecode()
            return Image(uiImage: prepared)
        #else
            guard let image = nsImage(from: data) else { return nil }
            onDecode()
            return Image(nsImage: image)
        #endif
    }

    #if !canImport(UIKit)
        /// The image in `data`, with its pixels already decoded when it is a bitmap. Vector
        /// formats such as PDF keep their own representation, which stays sharp at any size.
        nonisolated static func nsImage(from data: Data) -> NSImage? {
            guard let image = NSImage(data: data) else { return nil }
            guard image.representations.allSatisfy({ $0 is NSBitmapImageRep }) else { return image }
            return decodedImage(from: data, matching: image) ?? image
        }

        /// A copy of `image` with its pixels already decoded, keeping its size in points. `nil` for
        /// formats ImageIO can't rasterize, which AppKit then draws itself.
        nonisolated private static func decodedImage(from data: Data, matching image: NSImage) -> NSImage? {
            let options: [CFString: Any] = [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceShouldCacheImmediately: true,
            ]
            guard let source = CGImageSourceCreateWithData(data as CFData, nil),
                let pixels = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
            else { return nil }
            var size = image.size
            // The pixels are upright; swap the reported size if it describes the stored orientation.
            if (size.width > size.height) != (pixels.width > pixels.height) {
                size = NSSize(width: size.height, height: size.width)
            }
            return NSImage(cgImage: pixels, size: size)
        }
    #endif
}
