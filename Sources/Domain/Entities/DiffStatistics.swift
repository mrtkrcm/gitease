/// Statistics about a diff
public struct DiffStatistics: Sendable, Equatable {
    public let filesChanged: Int
    public let linesAdded: Int
    public let linesDeleted: Int

    public init(filesChanged: Int, linesAdded: Int, linesDeleted: Int) {
        self.filesChanged = filesChanged
        self.linesAdded = linesAdded
        self.linesDeleted = linesDeleted
    }

    /// Total lines changed (added + deleted)
    public var totalLinesChanged: Int {
        linesAdded + linesDeleted
    }

    /// Human-readable summary
    public var summary: String {
        "\(filesChanged) file\(filesChanged == 1 ? "" : "s") changed, \(linesAdded) insertions(+), \(linesDeleted) deletions(-)"
    }
}
