/// Represents git branch information
public struct BranchInfo: Sendable, Equatable, Hashable {
    public let name: String
    public let isRemote: Bool
    public let trackingBranch: String?

    public init(name: String, isRemote: Bool, trackingBranch: String? = nil) {
        self.name = name
        self.isRemote = isRemote
        self.trackingBranch = trackingBranch
    }
}
