import SwiftUI
import Domain
import Data

/// Main diff review screen with file tree and diff viewer
public struct DiffReviewView: View {
    @Bindable var viewModel: DiffReviewViewModel
    let repositoryPath: String

    public init(viewModel: DiffReviewViewModel, repositoryPath: String) {
        self.viewModel = viewModel
        self.repositoryPath = repositoryPath
    }

    public var body: some View {
        VStack(spacing: 0) {
            // Main content area with split view
            NavigationSplitView {
                // Left sidebar: File tree
                FileTreeView(viewModel: viewModel)
                    .navigationSplitViewColumnWidth(min: 200, ideal: 300, max: 400)
            } detail: {
                // Right detail: Diff viewer
                DiffDetailView(viewModel: viewModel)
            }
            .navigationSplitViewStyle(.balanced)

            Divider()

            // Bottom status bar
            StatusBar(viewModel: viewModel)
        }
        .task {
            await viewModel.loadDiff(repositoryPath: repositoryPath)
        }
        .toolbar {
            ToolbarItem(placement: .automatic) {
                Button {
                    Task {
                        await viewModel.refresh(repositoryPath: repositoryPath)
                    }
                } label: {
                    Label("Refresh", systemImage: "arrow.clockwise")
                }
                .disabled(viewModel.isLoading)
            }
        }
    }
}

/// Detail view showing the diff for the selected file
struct DiffDetailView: View {
    @Bindable var viewModel: DiffReviewViewModel

    var body: some View {
        if let selectedFile = viewModel.selectedFile {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // File header
                    fileHeader(for: selectedFile)

                    Divider()

                    // Diff content
                    if selectedFile.isBinary {
                        binaryFileView
                    } else if selectedFile.hunks.isEmpty {
                        emptyDiffView
                    } else {
                        diffContent(for: selectedFile)
                    }
                }
            }
            .background(Color(nsColor: .textBackgroundColor))
        } else {
            ContentUnavailableView {
                Label("No File Selected", systemImage: "doc.text")
            } description: {
                Text("Select a file from the list to view its diff")
            }
        }
    }

    // MARK: - File Header

    private func fileHeader(for file: DiffFile) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: statusIcon(for: file.status))
                    .foregroundStyle(statusColor(for: file.status))

                Text(file.displayPath)
                    .font(.headline)

                Spacer()

                Text(file.status.displayName)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(statusColor(for: file.status).opacity(0.2))
                    .cornerRadius(4)
            }

            HStack(spacing: 16) {
                if file.linesAdded > 0 {
                    Text("+\(file.linesAdded) added")
                        .font(.caption)
                        .foregroundStyle(.green)
                }
                if file.linesDeleted > 0 {
                    Text("-\(file.linesDeleted) deleted")
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }
        }
        .padding()
        .background(Color(nsColor: .controlBackgroundColor))
    }

    // MARK: - Diff Content

    private func diffContent(for file: DiffFile) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(file.hunks) { hunk in
                hunkView(hunk: hunk)
            }
        }
    }

    private func hunkView(hunk: DiffHunk) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            // Hunk header
            Text(hunk.header)
                .font(.system(.caption, design: .monospaced))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(nsColor: .separatorColor).opacity(0.5))

            // Hunk lines
            ForEach(hunk.lines) { line in
                lineView(line: line)
            }
        }
    }

    private func lineView(line: DiffLine) -> some View {
        HStack(spacing: 0) {
            // Old line number
            Text(line.oldLineNumber.map(String.init) ?? "")
                .font(.system(.caption, design: .monospaced))
                .foregroundStyle(.secondary)
                .frame(width: 40, alignment: .trailing)
                .padding(.trailing, 8)

            // New line number
            Text(line.newLineNumber.map(String.init) ?? "")
                .font(.system(.caption, design: .monospaced))
                .foregroundStyle(.secondary)
                .frame(width: 40, alignment: .trailing)
                .padding(.trailing, 12)

            // Line content with symbol
            HStack(spacing: 4) {
                Text(line.type.symbol)
                    .font(.system(.body, design: .monospaced))
                    .foregroundStyle(lineColor(for: line.type))

                Text(line.content)
                    .font(.system(.body, design: .monospaced))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 2)
        .padding(.horizontal, 8)
        .background(lineBackground(for: line.type))
    }

    // MARK: - Empty States

    private var binaryFileView: some View {
        ContentUnavailableView {
            Label("Binary File", systemImage: "doc.badge.gearshape")
        } description: {
            Text("Binary files cannot be displayed")
        }
        .padding()
    }

    private var emptyDiffView: some View {
        ContentUnavailableView {
            Label("No Changes", systemImage: "doc.text")
        } description: {
            Text("This file has no diff content")
        }
        .padding()
    }

    // MARK: - Styling Helpers

    private func statusIcon(for status: FileStatus) -> String {
        switch status {
        case .added: "plus.circle.fill"
        case .modified: "pencil.circle.fill"
        case .deleted: "minus.circle.fill"
        case .renamed: "arrow.right.circle.fill"
        case .copied: "doc.on.doc.fill"
        case .typeChanged: "arrow.triangle.2.circlepath.circle.fill"
        }
    }

    private func statusColor(for status: FileStatus) -> Color {
        switch status {
        case .added: .green
        case .modified: .blue
        case .deleted: .red
        case .renamed: .orange
        case .copied: .purple
        case .typeChanged: .gray
        }
    }

    private func lineColor(for type: LineType) -> Color {
        switch type {
        case .addition: .green
        case .deletion: .red
        case .context: .primary
        case .noNewlineAtEOF: .secondary
        }
    }

    private func lineBackground(for type: LineType) -> Color {
        switch type {
        case .addition: Color.green.opacity(0.1)
        case .deletion: Color.red.opacity(0.1)
        case .context: Color.clear
        case .noNewlineAtEOF: Color.clear
        }
    }
}
