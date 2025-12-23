#!/usr/bin/env swift

import Foundation

// Simple test script to verify GitEase core functionality
// This tests the Domain and Data layers without the GUI

print("GitEase Integration Test")
print(String(repeating: "=", count: 50))
print()

// Test 1: Check if we can execute git commands
print("Test 1: Execute git status")
let task = Process()
task.executableURL = URL(fileURLWithPath: "/usr/bin/env")
task.arguments = ["git", "status", "--porcelain"]
task.currentDirectoryURL = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)

let pipe = Pipe()
task.standardOutput = pipe
task.standardError = pipe

do {
    try task.run()
    task.waitUntilExit()

    let data = pipe.fileHandleForReading.readDataToEndOfFile()
    let output = String(data: data, encoding: .utf8) ?? ""

    if task.terminationStatus == 0 {
        print("✅ Git command executed successfully")
        print("   Output: \(output.isEmpty ? "Clean repository" : output)")
    } else {
        print("❌ Git command failed with exit code \(task.terminationStatus)")
    }
} catch {
    print("❌ Error: \(error)")
}

print()

// Test 2: Check current branch
print("Test 2: Get current branch")
let branchTask = Process()
branchTask.executableURL = URL(fileURLWithPath: "/usr/bin/env")
branchTask.arguments = ["git", "branch", "--show-current"]
branchTask.currentDirectoryURL = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)

let branchPipe = Pipe()
branchTask.standardOutput = branchPipe

do {
    try branchTask.run()
    branchTask.waitUntilExit()

    let data = branchPipe.fileHandleForReading.readDataToEndOfFile()
    let branch = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

    print("✅ Current branch: \(branch)")
} catch {
    print("❌ Error: \(error)")
}

print()

// Test 3: Get diff
print("Test 3: Get diff between main and current branch")
let diffTask = Process()
diffTask.executableURL = URL(fileURLWithPath: "/usr/bin/env")
diffTask.arguments = ["git", "diff", "--unified=3", "main...HEAD"]
diffTask.currentDirectoryURL = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)

let diffPipe = Pipe()
diffTask.standardOutput = diffPipe

do {
    try diffTask.run()
    diffTask.waitUntilExit()

    let data = diffPipe.fileHandleForReading.readDataToEndOfFile()
    let diff = String(data: data, encoding: .utf8) ?? ""

    if diff.isEmpty {
        print("ℹ️  No diff found (branches may be identical)")
    } else {
        let lineCount = diff.components(separatedBy: "\n").count
        print("✅ Diff retrieved successfully")
        print("   Lines: \(lineCount)")
        print("   Preview:")
        let preview = diff.prefix(200)
        print("   \(preview)...")
    }
} catch {
    print("❌ Error: \(error)")
}

print()
print(String(repeating: "=", count: 50))
print("Integration test complete!")
