import Testing
@testable import Domain

@Suite("TransformToSideBySideUseCase Tests")
struct TransformToSideBySideUseCaseTests {
    let useCase = TransformToSideBySideUseCase()

    @Test("Transforms context lines correctly")
    func transformsContextLines() {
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
        #expect(result.count == 3)
        #expect(result[0].leftLineNumber == 1)
        #expect(result[0].rightLineNumber == 1)
        #expect(result[0].leftContent == "line 1")
        #expect(result[0].rightContent == "line 1")
        #expect(result[0].type == .context)
    }

    @Test("Transforms additions correctly")
    func transformsAdditions() {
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
        #expect(result.count == 2)
        #expect(result[1].leftLineNumber == nil)
        #expect(result[1].rightLineNumber == 2)
        #expect(result[1].leftContent == nil)
        #expect(result[1].rightContent == "new line")
        #expect(result[1].type == .addition)
    }

    @Test("Transforms deletions correctly")
    func transformsDeletions() {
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
        #expect(result.count == 2)
        #expect(result[1].leftLineNumber == 2)
        #expect(result[1].rightLineNumber == nil)
        #expect(result[1].leftContent == "deleted line")
        #expect(result[1].rightContent == nil)
        #expect(result[1].type == .deletion)
    }

    @Test("Detects modifications (deletion + addition)")
    func detectsModifications() {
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
        #expect(result.count == 1)
        #expect(result[0].leftLineNumber == 1)
        #expect(result[0].rightLineNumber == 1)
        #expect(result[0].leftContent == "old content")
        #expect(result[0].rightContent == "new content")
        #expect(result[0].hasChanges == true)
    }

    @Test("Handles empty file")
    func handlesEmptyFile() {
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
        #expect(result.isEmpty)
    }
}
