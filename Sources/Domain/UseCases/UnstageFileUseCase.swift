import Foundation

/// Use case for unstaging a file in git
public struct UnstageFileUseCase: Sendable {
    private let repository: any GitRepositoryProtocol

    public init(repository: any GitRepositoryProtocol) {
        self.repository = repository
    }

    /// Unstage a file
    /// - Parameter filePath: Path to the file to unstage
    /// - Throws: GitRepositoryError if unstaging fails
    public func execute(filePath: String) async throws {
        try await repository.unstageFile(at: filePath)
    }
}
