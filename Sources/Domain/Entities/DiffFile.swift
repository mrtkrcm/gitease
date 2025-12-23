import Foundation

/// Represents a file with diffs
public struct DiffFile: Sendable, Equatable, Hashable, Identifiable {
    public let id: UUID
    public let oldPath: String?
    public let newPath: String?
    public let status: FileStatus
    public let hunks: [DiffHunk]
    public let isBinary: Bool

    public init(
        id: UUID = UUID(),
        oldPath: String?,
        newPath: String?,
        status: FileStatus,
        hunks: [DiffHunk],
        isBinary: Bool = false
    ) {
        self.id = id
        self.oldPath = oldPath
        self.newPath = newPath
        self.status = status
        self.hunks = hunks
        self.isBinary = isBinary
    }

    /// The display path (prefers new path for added/modified, old path for deleted)
    public var displayPath: String {
        switch status {
        case .deleted:
            return oldPath ?? ""
        case .added, .modified, .renamed, .copied, .typeChanged:
            return newPath ?? oldPath ?? ""
        }
    }

    /// Total lines added in this file
    public var linesAdded: Int {
        hunks.flatMap(\.lines).filter { $0.type == .addition }.count
    }

    /// Total lines deleted in this file
    public var linesDeleted: Int {
        hunks.flatMap(\.lines).filter { $0.type == .deletion }.count
    }
}
