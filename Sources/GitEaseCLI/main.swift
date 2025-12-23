import Foundation
import AppKit

// MARK: - CLI Entry Point

/// GitEase CLI - Launch native macOS diff viewer for git repositories
/// Usage: gitease [path]
///   path: Repository path (defaults to current directory)

func main() {
    let arguments = CommandLine.arguments

    // Get repository path (default to current directory)
    let repositoryPath: String
    if arguments.count > 1 {
        repositoryPath = arguments[1]
    } else {
        repositoryPath = FileManager.default.currentDirectoryPath
    }

    // Resolve to absolute path
    let absolutePath = resolveAbsolutePath(repositoryPath)

    // Validate path exists
    var isDirectory: ObjCBool = false
    guard FileManager.default.fileExists(atPath: absolutePath, isDirectory: &isDirectory),
          isDirectory.boolValue else {
        printError("Error: Path does not exist or is not a directory: \(absolutePath)")
        exit(1)
    }

    // Validate it's a git repository
    let gitPath = (absolutePath as NSString).appendingPathComponent(".git")
    guard FileManager.default.fileExists(atPath: gitPath) else {
        printError("Error: Not a git repository (or any of the parent directories): \(absolutePath)")
        exit(1)
    }

    // Store repository path in UserDefaults for the app to read
    UserDefaults.standard.set(absolutePath, forKey: "repositoryPath")
    UserDefaults.standard.synchronize()

    // Launch the GitEase app
    print("Opening GitEase for repository: \(absolutePath)")

    guard let appPath = findGitEaseApp() else {
        printError("Error: Could not locate GitEase.app")
        printError("Please ensure the app is built and available.")
        exit(1)
    }

    launchApp(at: appPath, with: absolutePath)
}

// MARK: - Helper Functions

/// Resolve relative path to absolute path
func resolveAbsolutePath(_ path: String) -> String {
    let nsPath = path as NSString
    if nsPath.hasPrefix("~") {
        return nsPath.expandingTildeInPath
    }

    if nsPath.isAbsolutePath {
        return path
    }

    // Relative path - make it absolute
    let currentDir = FileManager.default.currentDirectoryPath
    return (currentDir as NSString).appendingPathComponent(path)
}

/// Find the GitEase.app bundle
func findGitEaseApp() -> String? {
    // For development: look for the built app in common build locations
    let possiblePaths = [
        // Xcode build locations
        "~/Library/Developer/Xcode/DerivedData/GitEase-*/Build/Products/Debug/GitEase.app",
        "~/Library/Developer/Xcode/DerivedData/GitEase-*/Build/Products/Release/GitEase.app",
        // SPM build locations
        ".build/debug/GitEase.app",
        ".build/release/GitEase.app",
        "../GitEase.app",
        // Installed location
        "/Applications/GitEase.app",
    ]

    for pattern in possiblePaths {
        let expandedPath = (pattern as NSString).expandingTildeInPath

        if expandedPath.contains("*") {
            // Handle wildcards
            if let resolved = resolveWildcardPath(expandedPath) {
                return resolved
            }
        } else if FileManager.default.fileExists(atPath: expandedPath) {
            return expandedPath
        }
    }

    return nil
}

/// Resolve path with wildcards
func resolveWildcardPath(_ pattern: String) -> String? {
    let components = (pattern as NSString).pathComponents
    guard let wildcardIndex = components.firstIndex(where: { $0.contains("*") }) else {
        return nil
    }

    let baseDir = NSString.path(withComponents: Array(components[..<wildcardIndex]))
    let remainingComponents = Array(components[(wildcardIndex + 1)...])

    do {
        let contents = try FileManager.default.contentsOfDirectory(atPath: baseDir)
        for item in contents {
            let testPath = (baseDir as NSString).appendingPathComponent(item)
            let fullPath = remainingComponents.reduce(testPath) { path, component in
                (path as NSString).appendingPathComponent(component)
            }

            if FileManager.default.fileExists(atPath: fullPath) {
                return fullPath
            }
        }
    } catch {
        return nil
    }

    return nil
}

/// Launch the app using NSWorkspace
func launchApp(at appPath: String, with repositoryPath: String) {
    let appURL = URL(fileURLWithPath: appPath)
    let configuration = NSWorkspace.OpenConfiguration()

    NSWorkspace.shared.openApplication(at: appURL, configuration: configuration) { app, error in
        if let error = error {
            printError("Error launching app: \(error.localizedDescription)")
            exit(1)
        }

        // App launched successfully
        exit(0)
    }

    // Keep the CLI running until app launches
    RunLoop.main.run()
}

/// Print error message to stderr
func printError(_ message: String) {
    FileHandle.standardError.write(Data((message + "\n").utf8))
}

// Run the CLI
main()
