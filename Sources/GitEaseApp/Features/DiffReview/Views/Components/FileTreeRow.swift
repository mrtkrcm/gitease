import SwiftUI
import Domain
import Data

/// A row in the file tree showing a file with its status
public struct FileTreeRow: View {
    let file: DiffFile
    let isSelected: Bool

    public init(file: DiffFile, isSelected: Bool) {
        self.file = file
        self.isSelected = isSelected
    }

    public var body: some View {
        HStack(spacing: 8) {
            // Status icon
            statusIcon
                .frame(width: 16, height: 16)

            // File path
            Text(file.displayPath)
                .font(.system(size: 13))
                .lineLimit(1)
                .truncationMode(.middle)

            Spacer()

            // Change indicators
            HStack(spacing: 4) {
                if file.linesAdded > 0 {
                    Text("+\(file.linesAdded)")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.green)
                }

                if file.linesDeleted > 0 {
                    Text("-\(file.linesDeleted)")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.red)
                }
            }
        }
        .padding(.vertical, 4)
        .padding(.horizontal, 8)
        .background(isSelected ? Color.accentColor.opacity(0.2) : Color.clear)
        .cornerRadius(4)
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
