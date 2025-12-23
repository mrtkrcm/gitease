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
        HStack(spacing: 16) {
            // Branch comparison
            if !viewModel.comparisonDescription.isEmpty {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.triangle.branch")
                        .font(.system(size: 12))
                    Text(viewModel.comparisonDescription)
                        .font(.system(size: 12))
                }
                .foregroundStyle(.secondary)
            }

            Divider()
                .frame(height: 16)

            // Statistics
            if !viewModel.statisticsSummary.isEmpty {
                HStack(spacing: 6) {
                    Image(systemName: "chart.bar.doc.horizontal")
                        .font(.system(size: 12))
                    Text(viewModel.statisticsSummary)
                        .font(.system(size: 12))
                }
                .foregroundStyle(.secondary)
            }

            Spacer()

            // Selected file path
            if let selectedFile = viewModel.selectedFile {
                HStack(spacing: 6) {
                    Image(systemName: "doc.text")
                        .font(.system(size: 12))
                    Text(selectedFile.displayPath)
                        .font(.system(size: 12, weight: .medium))
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
                .foregroundStyle(.primary)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(.ultraThinMaterial)
    }
}
