import Foundation

/// Debounces rapid function calls to improve performance
@MainActor
public final class Debouncer {
    private var task: Task<Void, Never>?
    private let duration: TimeInterval

    public init(duration: TimeInterval = 0.3) {
        self.duration = duration
    }

    /// Debounce a function call
    public func debounce(action: @escaping @MainActor () async -> Void) {
        // Cancel previous task
        task?.cancel()

        // Create new delayed task
        task = Task {
            try? await Task.sleep(for: .seconds(duration))

            // Only execute if not cancelled
            guard !Task.isCancelled else { return }

            await action()
        }
    }

    /// Cancel pending debounced action
    public func cancel() {
        task?.cancel()
        task = nil
    }
}
