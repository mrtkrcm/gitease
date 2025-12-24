import XCTest
@testable import Domain

final class TransformToSideBySideUseCaseTests: XCTestCase {
    let useCase = TransformToSideBySideUseCase()

    func testTransformsContextLines() {
        // Given
        let hunk = DiffHunk(
            oldStart: 1,
            oldCount: 3,
            newStart: 1,
            newCount: 3,
            header: "@@ -1,3 +1,3 @@",
            lines: [
                DiffLine(type: .context, content: "line 1", oldLineNumber: 1, newLineNumber: 1),
                DiffLine(type: .context, content: "line 2", oldLineNumber: 2, newLineNumber: 2),
                DiffLine(type: .context, content: "line 3", oldLineNumber: 3, newLineNumber: 3)
            ]
        )

        let file = DiffFile(
            oldPath: "test.swift",
            newPath: "test.swift",
            status: .modified,
            hunks: [hunk]
        )

        // When
        let result = useCase.execute(file: file)

        // Then
        XCTAssertEqual(result.count, 3)
        XCTAssertEqual(result[0].leftLineNumber, 1)
        XCTAssertEqual(result[0].rightLineNumber, 1)
        XCTAssertEqual(result[0].leftContent, "line 1")
        XCTAssertEqual(result[0].rightContent, "line 1")
        XCTAssertEqual(result[0].type, .context)
    }

    func testTransformsAdditions() {
        // Given
        let hunk = DiffHunk(
            oldStart: 1,
            oldCount: 1,
            newStart: 1,
            newCount: 2,
            header: "@@ -1,1 +1,2 @@",
            lines: [
                DiffLine(type: .context, content: "line 1", oldLineNumber: 1, newLineNumber: 1),
                DiffLine(type: .addition, content: "new line", oldLineNumber: nil, newLineNumber: 2)
            ]
        )

        let file = DiffFile(
            oldPath: "test.swift",
            newPath: "test.swift",
            status: .modified,
            hunks: [hunk]
        )

        // When
        let result = useCase.execute(file: file)

        // Then
        XCTAssertEqual(result.count, 2)
        XCTAssertEqual(result[1].leftLineNumber, nil)
        XCTAssertEqual(result[1].rightLineNumber, 2)
        XCTAssertEqual(result[1].leftContent, nil)
        XCTAssertEqual(result[1].rightContent, "new line")
        XCTAssertEqual(result[1].type, .addition)
    }

    func testTransformsDeletions() {
        // Given
        let hunk = DiffHunk(
            oldStart: 1,
            oldCount: 2,
            newStart: 1,
            newCount: 1,
            header: "@@ -1,2 +1,1 @@",
            lines: [
                DiffLine(type: .context, content: "line 1", oldLineNumber: 1, newLineNumber: 1),
                DiffLine(type: .deletion, content: "deleted line", oldLineNumber: 2, newLineNumber: nil)
            ]
        )

        let file = DiffFile(
            oldPath: "test.swift",
            newPath: "test.swift",
            status: .modified,
            hunks: [hunk]
        )

        // When
        let result = useCase.execute(file: file)

        // Then
        XCTAssertEqual(result.count, 2)
        XCTAssertEqual(result[1].leftLineNumber, 2)
        XCTAssertEqual(result[1].rightLineNumber, nil)
        XCTAssertEqual(result[1].leftContent, "deleted line")
        XCTAssertEqual(result[1].rightContent, nil)
        XCTAssertEqual(result[1].type, .deletion)
    }

    func testDetectsModifications() {
        // Given
        let hunk = DiffHunk(
            oldStart: 1,
            oldCount: 1,
            newStart: 1,
            newCount: 1,
            header: "@@ -1,1 +1,1 @@",
            lines: [
                DiffLine(type: .deletion, content: "old content", oldLineNumber: 1, newLineNumber: nil),
                DiffLine(type: .addition, content: "new content", oldLineNumber: nil, newLineNumber: 1)
            ]
        )

        let file = DiffFile(
            oldPath: "test.swift",
            newPath: "test.swift",
            status: .modified,
            hunks: [hunk]
        )

        // When
        let result = useCase.execute(file: file)

        // Then
        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result[0].leftLineNumber, 1)
        XCTAssertEqual(result[0].rightLineNumber, 1)
        XCTAssertEqual(result[0].leftContent, "old content")
        XCTAssertEqual(result[0].rightContent, "new content")
        XCTAssertTrue(result[0].hasChanges)
    }

    func testHandlesEmptyFile() {
        // Given
        let file = DiffFile(
            oldPath: "test.swift",
            newPath: "test.swift",
            status: .modified,
            hunks: []
        )

        // When
        let result = useCase.execute(file: file)

        // Then
        XCTAssertTrue(result.isEmpty)
    }
}
