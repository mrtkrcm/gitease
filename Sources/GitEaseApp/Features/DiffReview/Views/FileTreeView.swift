import SwiftUI
import Domain
import Data

/// View displaying the list of changed files
public struct FileTreeView: View {
    @Bindable var viewModel: DiffReviewViewModel
    @State private var useCollapsibleView: Bool = true

    public init(viewModel: DiffReviewViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        VStack(spacing: 0) {
            // Search bar
            searchBar

            Divider()

            // File list header with statistics
            if !viewModel.isLoading && viewModel.errorMessage == nil && !viewModel.filteredFiles.isEmpty {
                fileListHeader
                Divider()
            }

            // File list
            if viewModel.isLoading {
                loadingView
            } else if let errorMessage = viewModel.errorMessage {
                errorView(message: errorMessage)
            } else if viewModel.filteredFiles.isEmpty {
                emptyView
            } else {
                if useCollapsibleView {
                    collapsibleFileList
                } else {
                    compactFileList
                }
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

    // MARK: - File List Header

    private var fileListHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("\(viewModel.filteredFiles.count) files changed")
                    .font(Theme.Typography.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(Theme.Colors.textPrimary)

                if let stats = viewModel.diffResult?.statistics {
                    HStack(spacing: Theme.Spacing.sm) {
                        Text("+\(stats.linesAdded)")
                            .font(Theme.Typography.caption)
                            .foregroundStyle(Theme.Colors.addition)
                        Text("-\(stats.linesDeleted)")
                            .font(Theme.Typography.caption)
                            .foregroundStyle(Theme.Colors.deletion)
                    }
                }
            }

            Spacer()

            // Toggle view button
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    useCollapsibleView.toggle()
                }
            } label: {
                Image(systemName: useCollapsibleView ? "list.bullet" : "list.bullet.indent")
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.Colors.textSecondary)
            }
            .buttonStyle(.plain)
            .help(useCollapsibleView ? "Switch to compact view" : "Switch to collapsible view")
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .background(Theme.Colors.backgroundSecondary)
    }

    // MARK: - Collapsible File List

    private var collapsibleFileList: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(viewModel.filteredFiles) { file in
                    CollapsibleFileView(
                        file: file,
                        isStaged: viewModel.isFileStaged(file),
                        isSelected: viewModel.selectedFile?.id == file.id,
                        viewModel: viewModel,
                        onSelect: {
                            viewModel.selectFile(file)
                        },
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

                    if file.id != viewModel.filteredFiles.last?.id {
                        Divider()
                            .padding(.leading, Theme.Spacing.md)
                    }
                }
            }
        }
    }

    // MARK: - Compact File List

    private var compactFileList: some View {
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
