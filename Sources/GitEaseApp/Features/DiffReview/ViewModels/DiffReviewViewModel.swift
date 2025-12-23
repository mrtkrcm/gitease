import Foundation
import Domain
import Observation

/// ViewModel for the diff review screen
@MainActor
@Observable
public final class DiffReviewViewModel {
    // MARK: - Dependencies

    private let loadDiffUseCase: LoadDiffUseCase

    // MARK: - State

    public var diffResult: DiffResult?
    public var selectedFile: DiffFile?
    public var searchText: String = ""
    public var isLoading: Bool = false
    public var errorMessage: String?

    // MARK: - Computed Properties

    /// Files filtered by search text
    public var filteredFiles: [DiffFile] {
        guard let files = diffResult?.files else { return [] }

        if searchText.isEmpty {
            return files
        }

        let lowercasedSearch = searchText.lowercased()
        return files.filter { file in
            file.displayPath.lowercased().contains(lowercasedSearch)
        }
    }

    /// Whether there are any changes to display
    public var hasChanges: Bool {
        diffResult?.hasChanges ?? false
    }

    /// Comparison description (e.g., "feature-branch vs main")
    public var comparisonDescription: String {
        diffResult?.comparisonDescription ?? ""
    }

    /// Statistics summary
    public var statisticsSummary: String {
        diffResult?.statistics.summary ?? ""
    }

    // MARK: - Initialization

    public init(loadDiffUseCase: LoadDiffUseCase) {
        self.loadDiffUseCase = loadDiffUseCase
    }

    // MARK: - Actions

    /// Load diff for the given repository path
    public func loadDiff(repositoryPath: String) async {
        isLoading = true
        errorMessage = nil
        diffResult = nil
        selectedFile = nil

        do {
            let result = try await loadDiffUseCase.execute(repositoryPath: repositoryPath)
            diffResult = result

            // Auto-select first file if available
            if let firstFile = result.files.first {
                selectedFile = firstFile
            }
        } catch {
            errorMessage = "Failed to load diff: \(error.localizedDescription)"
        }

        isLoading = false
    }

    /// Select a file for viewing
    public func selectFile(_ file: DiffFile) {
        selectedFile = file
    }

    /// Clear search text
    public func clearSearch() {
        searchText = ""
    }

    /// Refresh the diff
    public func refresh(repositoryPath: String) async {
        await loadDiff(repositoryPath: repositoryPath)
    }
}
