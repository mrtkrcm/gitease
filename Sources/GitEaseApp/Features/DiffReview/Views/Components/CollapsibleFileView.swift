import SwiftUI
import Domain
import Data

/// Collapsible file view with expand/collapse for GitHub-style UI
public struct CollapsibleFileView: View {
    let file: DiffFile
    let isStaged: Bool
    let isSelected: Bool
    let viewModel: DiffReviewViewModel
    let onSelect: () -> Void
    let onStage: () -> Void
    let onUnstage: () -> Void

    @State private var isExpanded: Bool = false

    public init(
        file: DiffFile,
        isStaged: Bool,
        isSelected: Bool,
        viewModel: DiffReviewViewModel,
        onSelect: @escaping () -> Void,
        onStage: @escaping () -> Void,
        onUnstage: @escaping () -> Void
    ) {
        self.file = file
        self.isStaged = isStaged
        self.isSelected = isSelected
        self.viewModel = viewModel
        self.onSelect = onSelect
        self.onStage = onStage
        self.onUnstage = onUnstage
    }

    public var body: some View {
        DisclosureGroup(isExpanded: $isExpanded) {
            // Expanded content: Show diff preview
            if isExpanded {
                diffPreview
                    .padding(.leading, Theme.Spacing.xl)
                    .padding(.vertical, Theme.Spacing.sm)
            }
        } label: {
            // Collapsed label: File info with stats
            fileHeader
        }
        .disclosureGroupStyle(CustomDisclosureStyle())
        .background(isSelected ? Theme.Colors.selected : Color.clear)
        .cornerRadius(Theme.CornerRadius.small)
        .contextMenu {
            contextMenuItems
        }
        .onTapGesture {
            onSelect()
            isExpanded.toggle()
        }
    }

    // MARK: - File Header

    private var fileHeader: some View {
        HStack(spacing: Theme.Spacing.md) {
            // Status icon
            Image(systemName: statusIcon(for: file.status))
                .foregroundStyle(statusColor(for: file.status))
                .frame(width: 18, height: 18)

            // Staged indicator
            if isStaged {
                Image(systemName: Theme.Icons.staged)
                    .foregroundStyle(Theme.Colors.addition)
                    .symbolEffect(.pulse)
            }

            // File path
            Text(file.displayPath)
                .font(Theme.Typography.fileName)
                .foregroundStyle(Theme.Colors.textPrimary)
                .lineLimit(1)

            Spacer()

            // Statistics badges
            HStack(spacing: Theme.Spacing.xs) {
                if file.linesAdded > 0 {
                    statisticBadge(
                        value: "+\(file.linesAdded)",
                        color: Theme.Colors.addition
                    )
                }

                if file.linesDeleted > 0 {
                    statisticBadge(
                        value: "-\(file.linesDeleted)",
                        color: Theme.Colors.deletion
                    )
                }
            }
        }
        .padding(.vertical, Theme.Spacing.xs)
        .padding(.horizontal, Theme.Spacing.sm)
    }

    // MARK: - Diff Preview

    private var diffPreview: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            if file.isBinary {
                Text("Binary file - no preview available")
                    .font(Theme.Typography.caption)
                    .foregroundStyle(Theme.Colors.textSecondary)
                    .italic()
            } else {
                // Show first few lines of diff
                ForEach(previewLines) { line in
                    diffLinePreview(line: line)
                }

                if file.hunks.flatMap(\.lines).count > 5 {
                    Text("... \(file.hunks.flatMap(\.lines).count - 5) more lines")
                        .font(Theme.Typography.caption)
                        .foregroundStyle(Theme.Colors.textSecondary)
                        .italic()
                        .padding(.top, Theme.Spacing.xxs)
                }
            }
        }
        .padding(Theme.Spacing.sm)
        .background(Theme.Colors.backgroundSecondary)
        .cornerRadius(Theme.CornerRadius.small)
    }

    private var previewLines: [DiffLine] {
        Array(file.hunks.flatMap(\.lines).prefix(5))
    }

    private func diffLinePreview(line: DiffLine) -> some View {
        HStack(spacing: Theme.Spacing.xs) {
            // Line type symbol
            Text(line.type.symbol)
                .font(Theme.Typography.code)
                .foregroundStyle(lineColor(for: line.type))
                .fontWeight(.semibold)
                .frame(width: 12)

            // Line content
            Text(line.content)
                .font(Theme.Typography.codeSmall)
                .foregroundStyle(Theme.Colors.textPrimary)
                .lineLimit(1)
        }
        .padding(.vertical, 1)
        .padding(.horizontal, Theme.Spacing.xs)
        .background(lineBackground(for: line.type))
        .cornerRadius(2)
    }

    // MARK: - Context Menu

    @ViewBuilder
    private var contextMenuItems: some View {
        Button {
            onStage()
        } label: {
            Label("Stage File", systemImage: "plus.circle")
        }
        .disabled(isStaged)

        Button {
            onUnstage()
        } label: {
            Label("Unstage File", systemImage: "minus.circle")
        }
        .disabled(!isStaged)

        Divider()

        Button {
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(file.displayPath, forType: .string)
        } label: {
            Label("Copy Path", systemImage: "doc.on.doc")
        }

        Button {
            onSelect()
            isExpanded = true
        } label: {
            Label("View Full Diff", systemImage: "eye")
        }
    }

    // MARK: - Helper Views

    private func statisticBadge(value: String, color: Color) -> some View {
        Text(value)
            .font(Theme.Typography.caption)
            .fontWeight(.semibold)
            .foregroundStyle(color)
            .padding(.horizontal, Theme.Spacing.xs)
            .padding(.vertical, 2)
            .background(color.opacity(0.15))
            .cornerRadius(Theme.CornerRadius.small)
    }

    // MARK: - Styling Helpers

    private func statusIcon(for status: FileStatus) -> String {
        switch status {
        case .added: "plus.circle"
        case .modified: "pencil.circle"
        case .deleted: "minus.circle"
        case .renamed: "arrow.right.circle"
        case .copied: "doc.on.doc"
        case .typeChanged: "arrow.triangle.2.circlepath.circle"
        }
    }

    private func statusColor(for status: FileStatus) -> Color {
        switch status {
        case .added: Theme.Colors.added
        case .modified: Theme.Colors.modified
        case .deleted: Theme.Colors.deleted
        case .renamed: Theme.Colors.renamed
        case .copied: Theme.Colors.copied
        case .typeChanged: Theme.Colors.textSecondary
        }
    }

    private func lineColor(for type: LineType) -> Color {
        switch type {
        case .addition: Theme.Colors.addition
        case .deletion: Theme.Colors.deletion
        case .context: Theme.Colors.textSecondary
        case .noNewlineAtEOF: Theme.Colors.textTertiary
        }
    }

    private func lineBackground(for type: LineType) -> Color {
        switch type {
        case .addition: Theme.Colors.addition.opacity(0.1)
        case .deletion: Theme.Colors.deletion.opacity(0.1)
        case .context: Color.clear
        case .noNewlineAtEOF: Color.clear
        }
    }
}

/// Custom disclosure style for file tree
struct CustomDisclosureStyle: DisclosureGroupStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: Theme.Spacing.xs) {
            // Custom chevron
            Image(systemName: configuration.isExpanded ? "chevron.down" : "chevron.right")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(Theme.Colors.textSecondary)
                .frame(width: 12, height: 12)
                .contentTransition(.symbolEffect(.replace))

            // Label
            configuration.label
        }
        .contentShape(Rectangle())

        // Content (shown when expanded)
        if configuration.isExpanded {
            configuration.content
        }
    }
}
