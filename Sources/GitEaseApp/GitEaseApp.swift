import SwiftUI
import Data

@main
struct GitEaseApp: App {
    // Dependency injection container
    @State private var container = ServiceContainer()

    // Repository path from command line
    private var repositoryPath: String {
        // Check for repository path in UserDefaults (passed from CLI)
        if let path = UserDefaults.standard.string(forKey: "repositoryPath") {
            return path
        }

        // Fallback to current directory
        return FileManager.default.currentDirectoryPath
    }

    var body: some Scene {
        WindowGroup {
            ContentView(
                container: container,
                repositoryPath: repositoryPath
            )
        }
        .windowStyle(.titleBar)
        .windowToolbarStyle(.unified)
        .commands {
            CommandGroup(replacing: .newItem) {}
        }
    }
}

/// Main content view that sets up the diff review interface
struct ContentView: View {
    let container: ServiceContainer
    let repositoryPath: String

    @State private var viewModel: DiffReviewViewModel?

    var body: some View {
        Group {
            if let viewModel {
                DiffReviewView(
                    viewModel: viewModel,
                    repositoryPath: repositoryPath
                )
            } else {
                ProgressView("Initializing...")
            }
        }
        .task {
            // Initialize view model on main actor with cached use case
            viewModel = DiffReviewViewModel(
                loadDiffUseCase: container.loadDiffWithCacheUseCase,
                transformToSideBySideUseCase: container.transformToSideBySideUseCase,
                stageFileUseCase: container.stageFileUseCase,
                unstageFileUseCase: container.unstageFileUseCase
            )
        }
        .frame(minWidth: 900, minHeight: 600)
    }
}
