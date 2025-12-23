import SwiftUI
import Domain
import Data

/// A row in the file tree showing a file with its status
public struct FileTreeRow: View {
    let file: DiffFile
    let isSelected: Bool
    let isStaged: Bool
    let onStage: () -> Void
    let onUnstage: () -> Void

    public init(
        file: DiffFile,
        isSelected: Bool,
        isStaged: Bool = false,
        onStage: @escaping () -> Void = {},
        onUnstage: @escaping () -> Void = {}
    ) {
        self.file = file
        self.isSelected = isSelected
        self.isStaged = isStaged
        self.onStage = onStage
        self.onUnstage = onUnstage
    }

    public var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            // Status icon
            statusIcon
                .frame(width: 18, height: 18)
                .imageScale(.medium)

            // Staged indicator
            if isStaged {
                Image(systemName: Theme.Icons.staged)
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.Colors.staged)
                    .symbolEffect(.pulse)
            }

            // File path
            Text(file.displayPath)
                .font(Theme.Typography.fileName)
                .foregroundStyle(Theme.Colors.textPrimary)
                .lineLimit(1)
                .truncationMode(.middle)

            Spacer(minLength: Theme.Spacing.sm)

            // Change indicators
            HStack(spacing: Theme.Spacing.xs) {
                if file.linesAdded > 0 {
                    Label("\(file.linesAdded)", systemImage: "plus")
                        .labelStyle(.titleOnly)
                        .font(Theme.Typography.fileStats)
                        .foregroundStyle(Theme.Colors.addition)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Theme.Colors.addition.opacity(0.1))
                        .cornerRadius(Theme.CornerRadius.small)
                }

                if file.linesDeleted > 0 {
                    Label("\(file.linesDeleted)", systemImage: "minus")
                        .labelStyle(.titleOnly)
                        .font(Theme.Typography.fileStats)
                        .foregroundStyle(Theme.Colors.deletion)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Theme.Colors.deletion.opacity(0.1))
                        .cornerRadius(Theme.CornerRadius.small)
                }
            }
        }
        .padding(.vertical, Theme.Spacing.sm)
        .padding(.horizontal, Theme.Spacing.md)
        .background(isSelected ? Theme.Colors.selected : Color.clear)
        .cornerRadius(Theme.CornerRadius.medium)
        .hoverEffect()
        .animation(Theme.Animation.quick, value: isSelected)
        .contextMenu {
            if isStaged {
                Button {
                    onUnstage()
                } label: {
                    Label("Unstage File", systemImage: "minus.circle")
                }
            } else {
                Button {
                    onStage()
                } label: {
                    Label("Stage File", systemImage: "plus.circle")
                }
            }

            Divider()

            Button {
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(file.displayPath, forType: .string)
            } label: {
                Label("Copy Path", systemImage: "doc.on.doc")
            }
        }
    }

    @ViewBuilder
    private var statusIcon: some View {
        switch file.status {
        case .added:
            Image(systemName: "plus.circle.fill")
                .foregroundStyle(.green)
        case .modified:
            Image(systemName: "pencil.circle.fill")
                .foregroundStyle(.blue)
        case .deleted:
            Image(systemName: "minus.circle.fill")
                .foregroundStyle(.red)
        case .renamed:
            Image(systemName: "arrow.right.circle.fill")
                .foregroundStyle(.orange)
        case .copied:
            Image(systemName: "doc.on.doc.fill")
                .foregroundStyle(.purple)
        case .typeChanged:
            Image(systemName: "arrow.triangle.2.circlepath.circle.fill")
                .foregroundStyle(.gray)
        }
    }
}
