import XCTest
@testable import Data
import Domain

final class UnifiedDiffParserTests: XCTestCase {
    private let parser = UnifiedDiffParser()

    func testParseSimpleDiff() throws {
        let diff = """
        diff --git a/file.swift b/file.swift
        index 1234567..890abcd 100644
        --- a/file.swift
        +++ b/file.swift
        @@ -1,5 +1,5 @@
         line 1
        -line 2
        +line 2 modified
         line 3
        """

        let files = try parser.parse(diff)

        XCTAssertEqual(files.count, 1)
        let file = files[0]
        XCTAssertEqual(file.oldPath, "file.swift")
        XCTAssertEqual(file.newPath, "file.swift")
        XCTAssertEqual(file.status, .modified)
        XCTAssertEqual(file.hunks.count, 1)
        XCTAssertEqual(file.linesAdded, 1)
        XCTAssertEqual(file.linesDeleted, 1)
    }

    func testParseAddedFile() throws {
        let diff = """
        diff --git a/new.swift b/new.swift
        new file mode 100644
        index 0000000..1234567
        --- /dev/null
        +++ b/new.swift
        @@ -0,0 +1,1 @@
        +new content
        """

        let files = try parser.parse(diff)

        XCTAssertEqual(files.count, 1)
        let file = files[0]
        XCTAssertEqual(file.status, .added)
        XCTAssertEqual(file.linesAdded, 1)
    }
}
