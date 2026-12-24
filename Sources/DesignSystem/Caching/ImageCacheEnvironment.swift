import SwiftUI

extension EnvironmentValues {
    /// The image cache that `CachedAsyncImage` views in this hierarchy load through.
    /// `nil` (the default) leaves them showing their placeholder. Set it with `imageCache(_:)`.
    @Entry public var imageCache: (any ImageCacheStore)?
}

public extension View {
    /// Injects a shared image cache for all `CachedAsyncImage` views in this
    /// hierarchy.
    ///
    /// ```swift
    /// ContentView()
    ///     .imageCache(MyAppImageCache.shared)
    /// ```
    func imageCache(_ cache: any ImageCacheStore) -> some View {
        environment(\.imageCache, cache)
    }
}
