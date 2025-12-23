import Foundation
import Domain
import Observation

/// ViewModel for the diff review screen
@MainActor
@Observable
public final class DiffReviewViewModel {
    // MARK: - Dependencies

    private let loadDiffUseCase: LoadDiffUseCase
    private let transformToSideBySideUseCase: TransformToSideBySideUseCase
    private let stageFileUseCase: StageFileUseCase
    private let unstageFileUseCase: UnstageFileUseCase

    // MARK: - State

    public var diffResult: DiffResult?
    public var selectedFile: DiffFile?
    public var searchText: String = ""
    public var isLoading: Bool = false
    public var errorMessage: String?
    public var stagedFiles: Set<String> = []
    public var useSideBySideView: Bool = true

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

    public init(
        loadDiffUseCase: LoadDiffUseCase,
        transformToSideBySideUseCase: TransformToSideBySideUseCase,
        stageFileUseCase: StageFileUseCase,
        unstageFileUseCase: UnstageFileUseCase
    ) {
        self.loadDiffUseCase = loadDiffUseCase
        self.transformToSideBySideUseCase = transformToSideBySideUseCase
        self.stageFileUseCase = stageFileUseCase
        self.unstageFileUseCase = unstageFileUseCase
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

    /// Stage a file
    public func stageFile(_ file: DiffFile) async {
        do {
            let filePath = file.displayPath
            try await stageFileUseCase.execute(filePath: filePath)
            stagedFiles.insert(filePath)
        } catch {
            errorMessage = "Failed to stage file: \(error.localizedDescription)"
        }
    }

    /// Unstage a file
    public func unstageFile(_ file: DiffFile) async {
        do {
            let filePath = file.displayPath
            try await unstageFileUseCase.execute(filePath: filePath)
            stagedFiles.remove(filePath)
        } catch {
            errorMessage = "Failed to unstage file: \(error.localizedDescription)"
        }
    }

    /// Check if a file is staged
    public func isFileStaged(_ file: DiffFile) -> Bool {
        stagedFiles.contains(file.displayPath)
    }

    /// Transform selected file to side-by-side lines
    public func getSideBySideLines() -> [SideBySideLine] {
        guard let file = selectedFile else { return [] }
        return transformToSideBySideUseCase.execute(file: file)
    }

    /// Toggle between unified and side-by-side view
    public func toggleDiffView() {
        useSideBySideView.toggle()
    }
}
