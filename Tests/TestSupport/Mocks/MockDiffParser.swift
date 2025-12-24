import Foundation
import Domain

public struct MockDiffParser: DiffParserProtocol {
    public var parseResult: Result<[DiffFile], Error>?

    public init() {}

    public func parse(_ diff: String) throws -> [DiffFile] {
        if let result = parseResult {
            return try result.get()
        }
        return []
    }
}
