import Foundation

/// Use case for transforming unified diff to side-by-side format
public struct TransformToSideBySideUseCase: Sendable {
    public init() {}

    /// Transform a DiffFile into side-by-side lines
    public func execute(file: DiffFile) -> [SideBySideLine] {
        var result: [SideBySideLine] = []

        for hunk in file.hunks {
            result.append(contentsOf: transformHunk(hunk))
        }

        return result
    }

    /// Transform a single hunk into side-by-side lines
    private func transformHunk(_ hunk: DiffHunk) -> [SideBySideLine] {
        var result: [SideBySideLine] = []
        var leftLineNum = hunk.oldStart
        var rightLineNum = hunk.newStart

        var i = 0
        while i < hunk.lines.count {
            let line = hunk.lines[i]

            switch line.type {
            case .context:
                // Context lines appear on both sides
                result.append(SideBySideLine(
                    leftLineNumber: leftLineNum,
                    rightLineNumber: rightLineNum,
                    leftContent: line.content,
                    rightContent: line.content,
                    type: .context
                ))
                leftLineNum += 1
                rightLineNum += 1
                i += 1

            case .deletion:
                // Look ahead for matching addition (modification)
                var matchingAddition: DiffLine?
                var additionIndex: Int?

                for j in (i + 1)..<min(i + 5, hunk.lines.count) {
                    if hunk.lines[j].type == .addition {
                        matchingAddition = hunk.lines[j]
                        additionIndex = j
                        break
                    } else if hunk.lines[j].type == .context {
                        break
                    }
                }

                if let addition = matchingAddition, let idx = additionIndex {
                    // Modification: show deletion on left, addition on right
                    result.append(SideBySideLine(
                        leftLineNumber: leftLineNum,
                        rightLineNumber: rightLineNum,
                        leftContent: line.content,
                        rightContent: addition.content,
                        type: .deletion // Mark as modification
                    ))
                    leftLineNum += 1
                    rightLineNum += 1
                    i = idx + 1
                } else {
                    // Pure deletion: show on left only
                    result.append(SideBySideLine(
                        leftLineNumber: leftLineNum,
                        rightLineNumber: nil,
                        leftContent: line.content,
                        rightContent: nil,
                        type: .deletion
                    ))
                    leftLineNum += 1
                    i += 1
                }

            case .addition:
                // Pure addition: show on right only
                result.append(SideBySideLine(
                    leftLineNumber: nil,
                    rightLineNumber: rightLineNum,
                    leftContent: nil,
                    rightContent: line.content,
                    type: .addition
                ))
                rightLineNum += 1
                i += 1

            case .noNewlineAtEOF:
                // Show on both sides
                result.append(SideBySideLine(
                    leftLineNumber: nil,
                    rightLineNumber: nil,
                    leftContent: line.content,
                    rightContent: line.content,
                    type: .noNewlineAtEOF
                ))
                i += 1
            }
        }

        return result
    }
}
