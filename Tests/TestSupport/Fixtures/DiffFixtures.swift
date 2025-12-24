import Foundation
import Domain

public enum DiffFixtures {
    public static let sampleDiff = """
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
}
