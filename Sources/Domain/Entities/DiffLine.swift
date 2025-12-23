import Foundation

/// Represents a single line in a diff
public struct DiffLine: Sendable, Equatable, Hashable, Identifiable {
    public let id: UUID
    public let type: LineType
    public let content: String
    public let oldLineNumber: Int?
    public let newLineNumber: Int?

    public init(
        id: UUID = UUID(),
        type: LineType,
        content: String,
        oldLineNumber: Int?,
        newLineNumber: Int?
    ) {
        self.id = id
        self.type = type
        self.content = content
        self.oldLineNumber = oldLineNumber
        self.newLineNumber = newLineNumber
    }
}
