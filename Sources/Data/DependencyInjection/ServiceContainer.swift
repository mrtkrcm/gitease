import Foundation
import Domain

/// Dependency injection container for the application
@MainActor
public final class ServiceContainer {
    // MARK: - Singleton Infrastructure (Actors)

    public let processExecutor: ProcessExecutor
    public let diffParser: UnifiedDiffParser
    public let syntaxHighlighter: SyntaxHighlighter

    // MARK: - Repositories

    public let gitRepository: GitRepository

    // MARK: - Use Cases

    public let loadDiffUseCase: LoadDiffUseCase
    public let transformToSideBySideUseCase: TransformToSideBySideUseCase
    public let stageFileUseCase: StageFileUseCase
    public let unstageFileUseCase: UnstageFileUseCase

    // MARK: - Utilities

    public let languageDetector: LanguageDetector

    // MARK: - Initialization

    public init() {
        // Initialize infrastructure
        self.processExecutor = ProcessExecutor()
        self.diffParser = UnifiedDiffParser()
        self.syntaxHighlighter = SyntaxHighlighter()
        self.languageDetector = LanguageDetector()

        // Initialize repositories
        self.gitRepository = GitRepository(
            processExecutor: processExecutor,
            diffParser: diffParser
        )

        // Initialize use cases
        self.loadDiffUseCase = LoadDiffUseCase(repository: gitRepository)
        self.transformToSideBySideUseCase = TransformToSideBySideUseCase()
        self.stageFileUseCase = StageFileUseCase(repository: gitRepository)
        self.unstageFileUseCase = UnstageFileUseCase(repository: gitRepository)
    }
}
