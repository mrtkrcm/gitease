import SwiftUI
import Domain
import Data

/// Main diff review screen with file tree and diff viewer
public struct DiffReviewView: View {
    @Bindable var viewModel: DiffReviewViewModel
    let repositoryPath: String

    @State private var eventMonitor: Any?

    public init(viewModel: DiffReviewViewModel, repositoryPath: String) {
        self.viewModel = viewModel
        self.repositoryPath = repositoryPath
    }

    public var body: some View {
        ZStack {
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
            .disabled(viewModel.isLoading)

            // Loading overlay
            if viewModel.isLoading {
                ProgressOverlay(
                    progress: viewModel.loadingProgress,
                    message: "Loading diff..."
                )
            }
        }
        .task {
            await viewModel.loadDiff(repositoryPath: repositoryPath)
        }
        .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
            Button("OK") {
                viewModel.errorMessage = nil
            }
        } message: {
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
            }
        }
        .toolbar {
            ToolbarItem(placement: .automatic) {
                Button {
                    viewModel.toggleDiffView()
                } label: {
                    Label(
                        viewModel.useSideBySideView ? "Unified View" : "Side-by-Side View",
                        systemImage: viewModel.useSideBySideView ? "square.split.1x2" : "square.split.2x1"
                    )
                }
            }

            ToolbarItem(placement: .automatic) {
                Button {
                    Task {
                        await viewModel.refresh(repositoryPath: repositoryPath)
                    }
                } label: {
                    Label("Refresh", systemImage: "arrow.clockwise")
                }
                .disabled(viewModel.isLoading)
                .keyboardShortcut("r", modifiers: .command)
            }
        }
        .onAppear {
            // Add keyboard shortcuts
            eventMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
                handleKeyPress(event)
                return event
            }
        }
        .onDisappear {
            if let monitor = eventMonitor {
                NSEvent.removeMonitor(monitor)
                eventMonitor = nil
            }
        }
    }

    // MARK: - Keyboard Shortcuts

    private func handleKeyPress(_ event: NSEvent) {
        // ⌘S: Stage selected file
        if event.modifierFlags.contains(.command) && event.charactersIgnoringModifiers == "s" {
            if let file = viewModel.selectedFile {
                Task {
                    await viewModel.stageFile(file)
                }
            }
        }

        // ⌘U: Unstage selected file
        if event.modifierFlags.contains(.command) && event.charactersIgnoringModifiers == "u" {
            if let file = viewModel.selectedFile {
                Task {
                    await viewModel.unstageFile(file)
                }
            }
        }

        // ⌘T: Toggle diff view
        if event.modifierFlags.contains(.command) && event.charactersIgnoringModifiers == "t" {
            viewModel.toggleDiffView()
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
        Group {
            if viewModel.useSideBySideView {
                sideBySideDiffView()
            } else {
                unifiedDiffView(for: file)
            }
        }
    }

    private func unifiedDiffView(for file: DiffFile) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(file.hunks) { hunk in
                hunkView(hunk: hunk)
            }
        }
    }

    private func sideBySideDiffView() -> some View {
        let sideBySideLines = viewModel.getSideBySideLines()

        return VStack(alignment: .leading, spacing: 0) {
            ForEach(sideBySideLines) { line in
                sideBySideLineView(line: line)
            }
        }
    }

    private func sideBySideLineView(line: SideBySideLine) -> some View {
        HStack(spacing: 0) {
            // Left side (old/deletions)
            HStack(spacing: 0) {
                // Left line number
                Text(line.leftLineNumber.map(String.init) ?? "")
                    .font(Theme.Typography.lineNumber)
                    .foregroundStyle(Theme.Colors.textTertiary)
                    .frame(width: 50, alignment: .trailing)
                    .padding(.trailing, Theme.Spacing.sm)

                // Left content
                if let leftContent = line.leftContent {
                    HStack(spacing: Theme.Spacing.xs) {
                        Text(line.type == .deletion ? "-" : " ")
                            .font(Theme.Typography.code)
                            .foregroundStyle(line.type == .deletion ? Theme.Colors.deletion : .clear)
                            .fontWeight(.semibold)

                        Text(leftContent)
                            .font(Theme.Typography.code)
                            .foregroundStyle(Theme.Colors.textPrimary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    Spacer()
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Theme.Spacing.xxs)
            .padding(.horizontal, Theme.Spacing.sm)
            .background(line.type == .deletion ? Theme.Colors.deletion.opacity(0.1) : Color.clear)

            // Divider between sides
            Divider()
                .frame(width: 1)
                .background(Theme.Colors.textTertiary.opacity(0.2))

            // Right side (new/additions)
            HStack(spacing: 0) {
                // Right line number
                Text(line.rightLineNumber.map(String.init) ?? "")
                    .font(Theme.Typography.lineNumber)
                    .foregroundStyle(Theme.Colors.textTertiary)
                    .frame(width: 50, alignment: .trailing)
                    .padding(.trailing, Theme.Spacing.sm)

                // Right content
                if let rightContent = line.rightContent {
                    HStack(spacing: Theme.Spacing.xs) {
                        Text(line.type == .addition ? "+" : " ")
                            .font(Theme.Typography.code)
                            .foregroundStyle(line.type == .addition ? Theme.Colors.addition : .clear)
                            .fontWeight(.semibold)

                        Text(rightContent)
                            .font(Theme.Typography.code)
                            .foregroundStyle(Theme.Colors.textPrimary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    Spacer()
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Theme.Spacing.xxs)
            .padding(.horizontal, Theme.Spacing.sm)
            .background(line.type == .addition ? Theme.Colors.addition.opacity(0.1) : Color.clear)
        }
        .background(line.type == .context ? Color.clear : Color(nsColor: .controlBackgroundColor).opacity(0.3))
    }

    private func hunkView(hunk: DiffHunk) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            // Hunk header
            Text(hunk.header)
                .font(Theme.Typography.codeSmall)
                .foregroundStyle(Theme.Colors.textTertiary)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.xs)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.Colors.backgroundTertiary)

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
                .font(Theme.Typography.lineNumber)
                .foregroundStyle(Theme.Colors.textTertiary)
                .frame(width: 50, alignment: .trailing)
                .padding(.trailing, Theme.Spacing.sm)

            // New line number
            Text(line.newLineNumber.map(String.init) ?? "")
                .font(Theme.Typography.lineNumber)
                .foregroundStyle(Theme.Colors.textTertiary)
                .frame(width: 50, alignment: .trailing)
                .padding(.trailing, Theme.Spacing.md)

            // Line content with symbol
            HStack(spacing: Theme.Spacing.xs) {
                Text(line.type.symbol)
                    .font(Theme.Typography.code)
                    .foregroundStyle(lineColor(for: line.type))
                    .fontWeight(.semibold)

                Text(line.content)
                    .font(Theme.Typography.code)
                    .foregroundStyle(Theme.Colors.textPrimary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, Theme.Spacing.xxs)
        .padding(.horizontal, Theme.Spacing.sm)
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

/// Progress overlay for loading operations
struct ProgressOverlay: View {
    let progress: Double
    let message: String

    var body: some View {
        ZStack {
            // Semi-transparent background
            Color.black.opacity(0.3)
                .ignoresSafeArea()

            // Progress card
            VStack(spacing: Theme.Spacing.lg) {
                ProgressView(value: progress, total: 1.0)
                    .progressViewStyle(.linear)
                    .tint(Theme.Colors.textPrimary)
                    .frame(width: 200)

                Text(message)
                    .font(Theme.Typography.callout)
                    .foregroundStyle(Theme.Colors.textPrimary)
            }
            .padding(Theme.Spacing.xl)
            .background(.ultraThinMaterial)
            .cornerRadius(Theme.CornerRadius.large)
            .shadow(radius: 10)
        }
    }
}
