import Foundation

/// Use case for staging a file in git
public struct StageFileUseCase: Sendable {
    private let repository: any GitRepositoryProtocol

    public init(repository: any GitRepositoryProtocol) {
        self.repository = repository
    }

    /// Stage a file for commit
    /// - Parameter filePath: Path to the file to stage
    /// - Throws: GitRepositoryError if staging fails
    public func execute(filePath: String) async throws {
        try await repository.stageFile(at: filePath)
    }
}
