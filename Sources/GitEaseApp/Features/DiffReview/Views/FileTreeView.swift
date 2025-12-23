import SwiftUI
import Domain
import Data

/// View displaying the list of changed files
/// Optimized with LazyVStack for efficient rendering of large file lists
public struct FileTreeView: View {
    @Bindable var viewModel: DiffReviewViewModel
    @State private var useCollapsibleView: Bool = true
    @State private var expandedFileIds: Set<UUID> = []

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
            // File statistics
            VStack(alignment: .leading, spacing: 4) {
                Text("\(viewModel.filteredFiles.count) file\(viewModel.filteredFiles.count == 1 ? "" : "s") changed")
                    .font(Theme.Typography.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(Theme.Colors.textPrimary)

                if let stats = viewModel.diffResult?.statistics {
                    HStack(spacing: Theme.Spacing.sm) {
                        Label {
                            Text("\(stats.linesAdded)")
                        } icon: {
                            Image(systemName: "plus")
                                .font(.system(size: 9))
                        }
                        .font(Theme.Typography.caption)
                        .foregroundStyle(Theme.Colors.addition)

                        Label {
                            Text("\(stats.linesDeleted)")
                        } icon: {
                            Image(systemName: "minus")
                                .font(.system(size: 9))
                        }
                        .font(Theme.Typography.caption)
                        .foregroundStyle(Theme.Colors.deletion)
                    }
                }
            }

            Spacer()

            // Action buttons
            HStack(spacing: Theme.Spacing.xs) {
                // Expand/Collapse all (only in collapsible view)
                if useCollapsibleView {
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            if expandedFileIds.isEmpty {
                                expandAll()
                            } else {
                                collapseAll()
                            }
                        }
                    } label: {
                        Image(systemName: expandedFileIds.isEmpty ? "chevron.down.square" : "chevron.up.square")
                            .font(.system(size: 14))
                            .foregroundStyle(Theme.Colors.textSecondary)
                    }
                    .buttonStyle(.plain)
                    .help(expandedFileIds.isEmpty ? "Expand all files" : "Collapse all files")
                }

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
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .background(Theme.Colors.backgroundSecondary)
    }

    // MARK: - Helper Methods

    private func expandAll() {
        expandedFileIds = Set(viewModel.filteredFiles.map(\.id))
    }

    private func collapseAll() {
        expandedFileIds.removeAll()
    }

    // MARK: - Collapsible File List

    private var collapsibleFileList: some View {
        ScrollView {
            // Use LazyVStack for better performance with large file lists
            LazyVStack(spacing: 0, pinnedViews: []) {
                ForEach(viewModel.filteredFiles) { file in
                    CollapsibleFileViewWrapper(
                        file: file,
                        isStaged: viewModel.isFileStaged(file),
                        isSelected: viewModel.selectedFile?.id == file.id,
                        isExpanded: Binding(
                            get: { expandedFileIds.contains(file.id) },
                            set: { isExpanded in
                                if isExpanded {
                                    expandedFileIds.insert(file.id)
                                } else {
                                    expandedFileIds.remove(file.id)
                                }
                            }
                        ),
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
                    .id(file.id)

                    if file.id != viewModel.filteredFiles.last?.id {
                        Divider()
                            .padding(.leading, Theme.Spacing.md)
                    }
                }
            }
            .animation(.easeInOut(duration: 0.2), value: expandedFileIds)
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

// MARK: - Collapsible File View Wrapper

/// Wrapper that bridges external expansion state with CollapsibleFileView's internal state
private struct CollapsibleFileViewWrapper: View {
    let file: DiffFile
    let isStaged: Bool
    let isSelected: Bool
    @Binding var isExpanded: Bool
    let viewModel: DiffReviewViewModel
    let onSelect: () -> Void
    let onStage: () -> Void
    let onUnstage: () -> Void

    var body: some View {
        CollapsibleFileView(
            file: file,
            isStaged: isStaged,
            isSelected: isSelected,
            viewModel: viewModel,
            onSelect: onSelect,
            onStage: onStage,
            onUnstage: onUnstage,
            externalExpansionBinding: $isExpanded
        )
    }
}
