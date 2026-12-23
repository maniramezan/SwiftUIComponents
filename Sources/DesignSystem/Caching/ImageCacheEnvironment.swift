import SwiftUI

extension EnvironmentValues {
    /// The shared image cache available to `CachedAsyncImage` views in this
    /// hierarchy. When set, views can omit the explicit `cache:` parameter.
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
