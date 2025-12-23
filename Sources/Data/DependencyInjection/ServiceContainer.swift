import Foundation
import Domain

/// Dependency injection container for the application
@MainActor
public final class ServiceContainer {
    // MARK: - Singleton Infrastructure (Actors)

    public let processExecutor: ProcessExecutor
    public let diffParser: UnifiedDiffParser

    // MARK: - Repositories

    public let gitRepository: GitRepository

    // MARK: - Use Cases

    public let loadDiffUseCase: LoadDiffUseCase

    // MARK: - Initialization

    public init() {
        // Initialize infrastructure
        self.processExecutor = ProcessExecutor()
        self.diffParser = UnifiedDiffParser()

        // Initialize repositories
        self.gitRepository = GitRepository(
            processExecutor: processExecutor,
            diffParser: diffParser
        )

        // Initialize use cases
        self.loadDiffUseCase = LoadDiffUseCase(repository: gitRepository)
    }
}
