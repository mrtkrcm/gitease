# Clean Architecture

## Context
We needed a scalable, testable architecture for GitEase that separates business logic from UI and Infrastructure.

## Decision
We adopted **Clean Architecture** with the following layers:

1.  **Domain**: Pure Swift business logic. Entities, Use Cases, Protocols. No external dependencies.
2.  **Data**: Infrastructure implementation. Repositories, API clients, Persistence. Depends on Domain.
3.  **Presentation (App)**: UI and ViewModels. SwiftUI, MVVM. Depends on Domain and Data (via DI).

## Consequences
### Positive
- **Testability**: Domain logic is easily testable in isolation using mocks.
- **Maintainability**: Changes in UI don't affect business logic.
- **Flexibility**: We can swap Data implementations (e.g., Real Git vs Mock Git) easily.

### Negative
- **Boilerplate**: Requires creating files for Use Cases, Repositories, ViewModels, etc.
- **Complexity**: Overkill for very simple features.
