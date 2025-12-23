import SwiftUI
import Domain
import Data

/// View displaying the list of changed files
public struct FileTreeView: View {
    @Bindable var viewModel: DiffReviewViewModel

    public init(viewModel: DiffReviewViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        VStack(spacing: 0) {
            // Search bar
            searchBar

            Divider()

            // File list
            if viewModel.isLoading {
                loadingView
            } else if let errorMessage = viewModel.errorMessage {
                errorView(message: errorMessage)
            } else if viewModel.filteredFiles.isEmpty {
                emptyView
            } else {
                fileList
            }
        }
    }

    // MARK: - Search Bar

    private var searchBar: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)

            TextField("Search files...", text: $viewModel.searchText)
                .textFieldStyle(.plain)

            if !viewModel.searchText.isEmpty {
                Button {
                    viewModel.clearSearch()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(8)
    }

    // MARK: - File List

    private var fileList: some View {
        List(viewModel.filteredFiles, selection: $viewModel.selectedFile) { file in
            FileTreeRow(
                file: file,
                isSelected: viewModel.selectedFile?.id == file.id,
                isStaged: viewModel.isFileStaged(file),
                onStage: {
                    Task {
                        await viewModel.stageFile(file)
                    }
                },
                onUnstage: {
                    Task {
                        await viewModel.unstageFile(file)
                    }
                }
            )
            .tag(file)
            .onTapGesture {
                viewModel.selectFile(file)
            }
        }
        .listStyle(.sidebar)
    }

    // MARK: - Loading View

    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
            Text("Loading diff...")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Error View

    private func errorView(message: String) -> some View {
        ContentUnavailableView {
            Label("Error", systemImage: "exclamationmark.triangle")
        } description: {
            Text(message)
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Empty View

    private var emptyView: some View {
        ContentUnavailableView {
            Label("No Changes", systemImage: "doc.text.magnifyingglass")
        } description: {
            if !viewModel.searchText.isEmpty {
                Text("No files match '\(viewModel.searchText)'")
            } else {
                Text("No changes found between branches")
            }
        }
    }
}
