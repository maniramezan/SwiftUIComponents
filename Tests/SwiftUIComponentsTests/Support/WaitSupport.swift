import Testing

/// Suspends until `condition` holds, failing the test at the deadline.
///
/// Suspending lets work queued on the main actor run, which pumping the run loop inside a test
/// does not guarantee. Pass `refresh` to lay out a hosted view between checks.
@MainActor
func waitUntil(
    timeout: Duration = .seconds(30), refresh: () -> Void = {}, _ condition: () -> Bool,
    sourceLocation: SourceLocation = #_sourceLocation
) async throws {
    let clock = ContinuousClock()
    let deadline = clock.now.advanced(by: timeout)
    while true {
        refresh()
        if condition() { return }
        if clock.now >= deadline { break }
        try await Task.sleep(for: .milliseconds(10))
    }
    try #require(condition(), sourceLocation: sourceLocation)
}
