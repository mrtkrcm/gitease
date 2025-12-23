import Foundation

/// Represents a line in a side-by-side diff view
public struct SideBySideLine: Sendable, Equatable, Hashable, Identifiable {
    public let id: UUID
    public let leftLineNumber: Int?
    public let rightLineNumber: Int?
    public let leftContent: String?
    public let rightContent: String?
    public let type: LineType

    public init(
        id: UUID = UUID(),
        leftLineNumber: Int?,
        rightLineNumber: Int?,
        leftContent: String?,
        rightContent: String?,
        type: LineType
    ) {
        self.id = id
        self.leftLineNumber = leftLineNumber
        self.rightLineNumber = rightLineNumber
        self.leftContent = leftContent
        self.rightContent = rightContent
        self.type = type
    }

    /// Whether this line has changes (not just context)
    public var hasChanges: Bool {
        type == .addition || type == .deletion
    }

    /// Whether the left side is empty
    public var isLeftEmpty: Bool {
        leftContent == nil
    }

    /// Whether the right side is empty
    public var isRightEmpty: Bool {
        rightContent == nil
    }
}
