import Foundation
import Domain

public struct DiffFileBuilder {
    public var oldPath: String?
    public var newPath: String?
    public var status: FileStatus
    public var hunks: [DiffHunk]
    public var isBinary: Bool

    public init() {
        self.oldPath = "old.swift"
        self.newPath = "new.swift"
        self.status = .modified
        self.hunks = []
        self.isBinary = false
    }

    public func with(oldPath: String?) -> DiffFileBuilder {
        var builder = self
        builder.oldPath = oldPath
        return builder
    }

    public func with(newPath: String?) -> DiffFileBuilder {
        var builder = self
        builder.newPath = newPath
        return builder
    }

    public func with(status: FileStatus) -> DiffFileBuilder {
        var builder = self
        builder.status = status
        return builder
    }

    public func with(hunks: [DiffHunk]) -> DiffFileBuilder {
        var builder = self
        builder.hunks = hunks
        return builder
    }

    public func build() -> DiffFile {
        DiffFile(
            oldPath: oldPath,
            newPath: newPath,
            status: status,
            hunks: hunks,
            isBinary: isBinary
        )
    }
}
