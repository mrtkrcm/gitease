/// Represents the type of a diff line
public enum LineType: Sendable, Equatable, Hashable {
    case addition
    case deletion
    case context
    case noNewlineAtEOF

    /// The git diff symbol for this line type
    public var symbol: String {
        switch self {
        case .addition: "+"
        case .deletion: "-"
        case .context: " "
        case .noNewlineAtEOF: "\\"
        }
    }
}
