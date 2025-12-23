import Foundation
import Domain

/// Parses git unified diff output into structured format
public struct UnifiedDiffParser: DiffParserProtocol, Sendable {
    public init() {}

    public func parse(_ diffOutput: String) throws -> [DiffFile] {
        let lines = diffOutput.split(separator: "\n", omittingEmptySubsequences: false)
        var files: [DiffFile] = []
        var currentFile: DiffFileBuilder?

        var lineIndex = 0
        while lineIndex < lines.count {
            let line = String(lines[lineIndex])

            if line.hasPrefix("diff --git") {
                // Save previous file
                if let file = currentFile?.build() {
                    files.append(file)
                }
                currentFile = DiffFileBuilder()
            } else if line.hasPrefix("---") {
                currentFile?.oldPath = extractPath(from: line)
            } else if line.hasPrefix("+++") {
                currentFile?.newPath = extractPath(from: line)
            } else if line.hasPrefix("@@") {
                // Parse hunk header and lines
                if let hunk = parseHunk(from: lines, startIndex: &lineIndex) {
                    currentFile?.hunks.append(hunk)
                }
                continue // parseHunk advances lineIndex
            } else if line.hasPrefix("Binary files") {
                currentFile?.isBinary = true
            }

            lineIndex += 1
        }

        // Save last file
        if let file = currentFile?.build() {
            files.append(file)
        }

        return files
    }

    private func extractPath(from line: String) -> String? {
        let components = line.split(separator: " ")
        guard components.count >= 2 else { return nil }
        var path = String(components[1])
        if path.hasPrefix("a/") || path.hasPrefix("b/") {
            path.removeFirst(2)
        }
        return path == "/dev/null" ? nil : path
    }

    private func parseHunk(
        from lines: [Substring],
        startIndex: inout Int
    ) -> DiffHunk? {
        let headerLine = String(lines[startIndex])
        guard let hunkHeader = parseHunkHeader(headerLine) else {
            return nil
        }

        var hunkLines: [DiffLine] = []
        var oldLineNum = hunkHeader.oldStart
        var newLineNum = hunkHeader.newStart
        startIndex += 1

        while startIndex < lines.count {
            let line = String(lines[startIndex])

            // Check if next hunk or file
            if line.hasPrefix("@@") || line.hasPrefix("diff --git") {
                startIndex -= 1 // Back up for outer loop
                break
            }

            let (type, content) = classifyLine(line)
            let diffLine: DiffLine

            switch type {
            case .addition:
                diffLine = DiffLine(
                    type: .addition,
                    content: content,
                    oldLineNumber: nil,
                    newLineNumber: newLineNum
                )
                newLineNum += 1
            case .deletion:
                diffLine = DiffLine(
                    type: .deletion,
                    content: content,
                    oldLineNumber: oldLineNum,
                    newLineNumber: nil
                )
                oldLineNum += 1
            case .context:
                diffLine = DiffLine(
                    type: .context,
                    content: content,
                    oldLineNumber: oldLineNum,
                    newLineNumber: newLineNum
                )
                oldLineNum += 1
                newLineNum += 1
            case .noNewlineAtEOF:
                diffLine = DiffLine(
                    type: .noNewlineAtEOF,
                    content: content,
                    oldLineNumber: nil,
                    newLineNumber: nil
                )
            }

            hunkLines.append(diffLine)
            startIndex += 1
        }

        return DiffHunk(
            oldStart: hunkHeader.oldStart,
            oldCount: hunkHeader.oldCount,
            newStart: hunkHeader.newStart,
            newCount: hunkHeader.newCount,
            header: headerLine,
            lines: hunkLines
        )
    }

    private func parseHunkHeader(_ line: String) -> (oldStart: Int, oldCount: Int, newStart: Int, newCount: Int)? {
        // Format: @@ -oldStart,oldCount +newStart,newCount @@
        let pattern = #"@@\s*-(\d+)(?:,(\d+))?\s+\+(\d+)(?:,(\d+))?\s*@@"#
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let match = regex.firstMatch(in: line, range: NSRange(line.startIndex..., in: line)) else {
            return nil
        }

        func extractInt(_ index: Int) -> Int? {
            guard let range = Range(match.range(at: index), in: line) else { return nil }
            return Int(line[range])
        }

        guard let oldStart = extractInt(1), let newStart = extractInt(3) else {
            return nil
        }

        let oldCount = extractInt(2) ?? 1
        let newCount = extractInt(4) ?? 1

        return (oldStart, oldCount, newStart, newCount)
    }

    private func classifyLine(_ line: String) -> (LineType, String) {
        if line.hasPrefix("+") {
            return (.addition, String(line.dropFirst()))
        } else if line.hasPrefix("-") {
            return (.deletion, String(line.dropFirst()))
        } else if line.hasPrefix("\\") {
            return (.noNewlineAtEOF, line)
        } else if line.hasPrefix(" ") {
            return (.context, String(line.dropFirst()))
        } else {
            return (.context, line)
        }
    }
}

/// Internal builder for constructing DiffFile from parsed data
private class DiffFileBuilder {
    var oldPath: String?
    var newPath: String?
    var hunks: [DiffHunk] = []
    var isBinary: Bool = false

    func build() -> DiffFile {
        let status = determineStatus()
        return DiffFile(
            oldPath: oldPath,
            newPath: newPath,
            status: status,
            hunks: hunks,
            isBinary: isBinary
        )
    }

    private func determineStatus() -> FileStatus {
        if oldPath == nil && newPath != nil {
            return .added
        } else if oldPath != nil && newPath == nil {
            return .deleted
        } else if oldPath != newPath {
            return .renamed
        } else {
            return .modified
        }
    }
}
