import SwiftUI
import Domain
import Data

/// Status bar showing diff statistics and comparison info
public struct StatusBar: View {
    let viewModel: DiffReviewViewModel

    public init(viewModel: DiffReviewViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        HStack(spacing: Theme.Spacing.lg) {
            // Branch comparison
            if !viewModel.comparisonDescription.isEmpty {
                Label {
                    Text(viewModel.comparisonDescription)
                        .font(Theme.Typography.callout)
                        .fontWeight(.medium)
                } icon: {
                    Image(systemName: Theme.Icons.branch)
                }
                .foregroundStyle(Theme.Colors.textSecondary)
            }

            Divider()
                .frame(height: 18)

            // Statistics with color coding
            if !viewModel.statisticsSummary.isEmpty {
                HStack(spacing: Theme.Spacing.md) {
                    if let stats = viewModel.diffResult?.statistics {
                        // Files changed
                        statsLabel(
                            icon: "doc.text",
                            value: "\(stats.filesChanged)",
                            label: stats.filesChanged == 1 ? "file" : "files",
                            color: Theme.Colors.textSecondary
                        )

                        // Lines added
                        if stats.linesAdded > 0 {
                            statsLabel(
                                icon: "plus",
                                value: "+\(stats.linesAdded)",
                                label: "",
                                color: Theme.Colors.addition
                            )
                        }

                        // Lines deleted
                        if stats.linesDeleted > 0 {
                            statsLabel(
                                icon: "minus",
                                value: "-\(stats.linesDeleted)",
                                label: "",
                                color: Theme.Colors.deletion
                            )
                        }
                    }
                }
            }

            Spacer()

            // Selected file path
            if let selectedFile = viewModel.selectedFile {
                Label {
                    Text(selectedFile.displayPath)
                        .font(Theme.Typography.callout)
                        .fontWeight(.semibold)
                        .lineLimit(1)
                        .truncationMode(.middle)
                } icon: {
                    Image(systemName: Theme.Icons.file)
                        .foregroundStyle(fileStatusColor(selectedFile.status))
                }
                .foregroundStyle(Theme.Colors.textPrimary)
            }
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .padding(.vertical, Theme.Spacing.sm)
        .background(.ultraThinMaterial)
    }

    @ViewBuilder
    private func statsLabel(icon: String, value: String, label: String, color: Color) -> some View {
        HStack(spacing: Theme.Spacing.xs) {
            Image(systemName: icon)
                .font(.system(size: 11))
            Text(value)
                .font(Theme.Typography.caption)
                .fontWeight(.semibold)
            if !label.isEmpty {
                Text(label)
                    .font(Theme.Typography.caption)
            }
        }
        .foregroundStyle(color)
        .padding(.horizontal, Theme.Spacing.sm)
        .padding(.vertical, Theme.Spacing.xxs)
        .background(color.opacity(0.1))
        .cornerRadius(Theme.CornerRadius.small)
    }

    private func fileStatusColor(_ status: FileStatus) -> Color {
        switch status {
        case .added: Theme.Colors.added
        case .modified: Theme.Colors.modified
        case .deleted: Theme.Colors.deleted
        case .renamed: Theme.Colors.renamed
        case .copied: Theme.Colors.copied
        case .typeChanged: Theme.Colors.textSecondary
        }
    }
}
