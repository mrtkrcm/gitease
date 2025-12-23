import SwiftUI
import Domain
import Data

/// Collapsible file view with expand/collapse for GitHub-style UI
/// Optimized for performance with computed property caching and efficient rendering
public struct CollapsibleFileView: View {
    // MARK: - Properties

    let file: DiffFile
    let isStaged: Bool
    let isSelected: Bool
    let viewModel: DiffReviewViewModel
    let onSelect: () -> Void
    let onStage: () -> Void
    let onUnstage: () -> Void
    var externalExpansionBinding: Binding<Bool>?

    @State private var internalIsExpanded: Bool = false
    @State private var isHovering: Bool = false

    /// Computed property to get effective expansion state
    private var isExpanded: Bool {
        get { externalExpansionBinding?.wrappedValue ?? internalIsExpanded }
        nonmutating set {
            if let binding = externalExpansionBinding {
                binding.wrappedValue = newValue
            } else {
                internalIsExpanded = newValue
            }
        }
    }

    // MARK: - Cached Computed Properties

    /// Cached preview lines for performance
    private var previewLines: [DiffLine] {
        Array(file.hunks.flatMap(\.lines).prefix(5))
    }

    /// Cached total line count
    private var totalLineCount: Int {
        file.hunks.reduce(0) { $0 + $1.lines.count }
    }

    /// Remaining lines after preview
    private var remainingLineCount: Int {
        max(0, totalLineCount - 5)
    }

    // MARK: - Init

    public init(
        file: DiffFile,
        isStaged: Bool,
        isSelected: Bool,
        viewModel: DiffReviewViewModel,
        onSelect: @escaping () -> Void,
        onStage: @escaping () -> Void,
        onUnstage: @escaping () -> Void,
        externalExpansionBinding: Binding<Bool>? = nil
    ) {
        self.file = file
        self.isStaged = isStaged
        self.isSelected = isSelected
        self.viewModel = viewModel
        self.onSelect = onSelect
        self.onStage = onStage
        self.onUnstage = onUnstage
        self.externalExpansionBinding = externalExpansionBinding
    }

    // MARK: - Body

    /// Binding for DisclosureGroup
    private var expansionBinding: Binding<Bool> {
        externalExpansionBinding ?? $internalIsExpanded
    }

    public var body: some View {
        DisclosureGroup(isExpanded: expansionBinding) {
            diffPreview
                .padding(.leading, Theme.Spacing.xl)
                .padding(.vertical, Theme.Spacing.sm)
                .transition(.opacity.combined(with: .move(edge: .top)))
        } label: {
            fileHeader
        }
        .disclosureGroupStyle(CustomDisclosureStyle())
        .background(backgroundColor)
        .cornerRadius(Theme.CornerRadius.small)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.CornerRadius.small)
                .stroke(isSelected ? Theme.Colors.textPrimary.opacity(0.2) : Color.clear, lineWidth: 1)
        )
        .contextMenu {
            contextMenuItems
        }
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.2)) {
                onSelect()
                isExpanded.toggle()
            }
        }
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.15)) {
                isHovering = hovering
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(file.displayPath), \(file.status.displayName)")
        .accessibilityHint(isExpanded ? "Expanded, showing diff preview" : "Collapsed, tap to expand")
    }

    // MARK: - Background Color

    private var backgroundColor: Color {
        if isSelected {
            return Theme.Colors.selected
        } else if isHovering {
            return Theme.Colors.backgroundSecondary.opacity(0.5)
        } else {
            return Color.clear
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

    @ViewBuilder
    private var diffPreview: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            if file.isBinary {
                binaryFileIndicator
            } else {
                diffPreviewContent
            }
        }
        .padding(Theme.Spacing.sm)
        .background(Theme.Colors.backgroundSecondary)
        .cornerRadius(Theme.CornerRadius.small)
        .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
    }

    @ViewBuilder
    private var binaryFileIndicator: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: "doc.badge.gearshape")
                .foregroundStyle(Theme.Colors.textSecondary)
                .font(.system(size: 14))

            Text("Binary file - no preview available")
                .font(Theme.Typography.caption)
                .foregroundStyle(Theme.Colors.textSecondary)
                .italic()
        }
    }

    @ViewBuilder
    private var diffPreviewContent: some View {
        // Use LazyVStack for better performance with many lines
        LazyVStack(alignment: .leading, spacing: 2) {
            ForEach(previewLines) { line in
                diffLinePreview(line: line)
            }

            if remainingLineCount > 0 {
                remainingLinesIndicator
            }
        }
    }

    @ViewBuilder
    private var remainingLinesIndicator: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Image(systemName: "ellipsis")
                .font(.system(size: 10))
                .foregroundStyle(Theme.Colors.textTertiary)

            Text("\(remainingLineCount) more line\(remainingLineCount == 1 ? "" : "s")")
                .font(Theme.Typography.caption)
                .foregroundStyle(Theme.Colors.textSecondary)
                .italic()
        }
        .padding(.top, Theme.Spacing.xs)
        .padding(.leading, Theme.Spacing.xs)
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
        // Staging actions
        Group {
            if !isStaged {
                Button {
                    onStage()
                } label: {
                    Label("Stage File", systemImage: "plus.circle")
                }
                .keyboardShortcut("s", modifiers: [.command])
            } else {
                Button {
                    onUnstage()
                } label: {
                    Label("Unstage File", systemImage: "minus.circle")
                }
                .keyboardShortcut("u", modifiers: [.command])
            }
        }

        Divider()

        // File actions
        Group {
            Button {
                onSelect()
                withAnimation {
                    isExpanded = true
                }
            } label: {
                Label("View Full Diff", systemImage: "eye")
            }
            .keyboardShortcut(.return, modifiers: [])

            Button {
                copyPathToClipboard()
            } label: {
                Label("Copy Path", systemImage: "doc.on.doc")
            }
            .keyboardShortcut("c", modifiers: [.command])
        }

        Divider()

        // Quick actions
        Group {
            Button {
                withAnimation {
                    isExpanded.toggle()
                }
            } label: {
                Label(isExpanded ? "Collapse Preview" : "Expand Preview",
                      systemImage: isExpanded ? "chevron.up" : "chevron.down")
            }
            .keyboardShortcut(.space, modifiers: [])
        }
    }

    // MARK: - Helper Methods

    private func copyPathToClipboard() {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(file.displayPath, forType: .string)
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
