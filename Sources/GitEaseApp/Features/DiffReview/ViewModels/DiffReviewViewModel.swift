import Foundation
import Domain
import Observation

/// ViewModel for the diff review screen
@MainActor
@Observable
public final class DiffReviewViewModel {
    // MARK: - Dependencies

    private let loadDiffUseCase: LoadDiffWithCacheUseCase
    private let transformToSideBySideUseCase: TransformToSideBySideUseCase
    private let stageFileUseCase: StageFileUseCase
    private let unstageFileUseCase: UnstageFileUseCase
    private let searchDebouncer: Debouncer

    // MARK: - State

    public var diffResult: DiffResult?
    public var selectedFile: DiffFile?
    public var sideBySideLines: [SideBySideLine] = []
    public var searchText: String = "" {
        didSet {
            if searchText != oldValue {
                debouncedSearch()
            }
        }
    }
    public var isLoading: Bool = false
    public var loadingProgress: Double = 0.0
    public var errorMessage: String?
    public var stagedFiles: Set<String> = []
    public var useSideBySideView: Bool = true
    private var currentLoadTask: Task<Void, Never>?
    private var currentSideBySideTask: Task<Void, Never>?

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
        loadDiffUseCase: LoadDiffWithCacheUseCase,
        transformToSideBySideUseCase: TransformToSideBySideUseCase,
        stageFileUseCase: StageFileUseCase,
        unstageFileUseCase: UnstageFileUseCase
    ) {
        self.loadDiffUseCase = loadDiffUseCase
        self.transformToSideBySideUseCase = transformToSideBySideUseCase
        self.stageFileUseCase = stageFileUseCase
        self.unstageFileUseCase = unstageFileUseCase
        self.searchDebouncer = Debouncer(duration: 0.3)
    }

    // MARK: - Actions

    /// Load diff for the given repository path with caching and cancellation support
    public func loadDiff(repositoryPath: String, bypassCache: Bool = false) async {
        // Cancel any ongoing load operation
        currentLoadTask?.cancel()

        // Create new load task
        currentLoadTask = Task {
            isLoading = true
            loadingProgress = 0.0
            errorMessage = nil

            do {
                // Use cached use case for better performance
                let result = try await loadDiffUseCase.execute(
                    repositoryPath: repositoryPath,
                    bypassCache: bypassCache
                )

                // Check if task was cancelled
                guard !Task.isCancelled else {
                    isLoading = false
                    return
                }

                diffResult = result
                loadingProgress = 1.0

                // Auto-select first file if available
                if let firstFile = result.files.first {
                    selectFile(firstFile)
                }
            } catch {
                // Check if task was cancelled
                guard !Task.isCancelled else {
                    isLoading = false
                    return
                }

                errorMessage = "Failed to load diff: \(error.localizedDescription)"
                diffResult = nil
            }

            isLoading = false
        }

        await currentLoadTask?.value
    }

    /// Select a file for viewing
    public func selectFile(_ file: DiffFile) {
        selectedFile = file
        calculateSideBySideLines(for: file)
    }

            /// Calculate side-by-side lines in background

            private func calculateSideBySideLines(for file: DiffFile) {

                currentSideBySideTask?.cancel()

                sideBySideLines = []



                currentSideBySideTask = Task { [transformToSideBySideUseCase] in

                    let lines = await Task.detached(priority: .userInitiated) {

                        transformToSideBySideUseCase.execute(file: file)

                    }.value



                    guard !Task.isCancelled else { return }

                    self.sideBySideLines = lines

                }

            }


        /// Clear search text
    public func clearSearch() {
        searchText = ""
    }

    /// Refresh the diff (bypass cache)
    public func refresh(repositoryPath: String) async {
        await loadDiff(repositoryPath: repositoryPath, bypassCache: true)
    }

    /// Debounced search to prevent excessive filtering
    private func debouncedSearch() {
        searchDebouncer.debounce {
            // Trigger filteredFiles recomputation
            // SwiftUI will automatically observe searchText changes
        }
    }

    /// Cancel ongoing operations
    public func cancelOperations() {
        currentLoadTask?.cancel()
        currentSideBySideTask?.cancel()
        searchDebouncer.cancel()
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
        return sideBySideLines
    }

    /// Toggle between unified and side-by-side view
    public func toggleDiffView() {
        useSideBySideView.toggle()
    }
}
