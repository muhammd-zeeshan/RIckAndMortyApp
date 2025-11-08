# Project Structure

## Overview

This project follows Clean Architecture with MVVM pattern, modularized using Swift Package Manager.

## Directory Structure

```
AssignmentProj/
├── AssignmentProj/                    # Main app target
│   ├── AssignmentProjApp.swift       # App entry point
│   ├── ContentView.swift             # Root view with dependency injection
│   └── Assets.xcassets/              # App assets
│
├── AssignmentProjTests/              # Unit tests
│   ├── CharacterListViewModelTests.swift
│   └── CharacterRepositoryTests.swift
│
├── Modules/                          # Swift Package Manager modules
│   ├── Models/                       # Domain models
│   │   ├── Package.swift
│   │   └── Sources/Models/
│   │       └── Character.swift       # Character, Location, PageInfo models
│   │
│   ├── Networking/                   # Network layer
│   │   ├── Package.swift
│   │   └── Sources/Networking/
│   │       └── APIClient.swift       # API client with retry logic
│   │
│   ├── Persistence/                  # Data persistence
│   │   ├── Package.swift
│   │   └── Sources/Persistence/
│   │       ├── CharacterEntity.swift # SwiftData model
│   │       └── PersistenceService.swift # Persistence operations
│   │
│   ├── Repository/                   # Business logic layer
│   │   ├── Package.swift
│   │   └── Sources/Repository/
│   │       └── CharacterRepository.swift # Repository with cache + network
│   │
│   └── UI/                           # Presentation layer
│       ├── Package.swift
│       └── Sources/UI/
│           ├── ViewModels/
│           │   ├── CharacterListViewModel.swift
│           │   └── CharacterDetailViewModel.swift
│           ├── Views/
│           │   ├── CharacterListView.swift
│           │   ├── CharacterDetailView.swift
│           │   └── Components/
│           │       ├── CharacterRowView.swift
│           │       └── SkeletonView.swift
│           └── Helpers/
│               └── HapticFeedback.swift
│
├── README.md                         # Project documentation
├── SETUP.md                          # Setup instructions
└── PROJECT_STRUCTURE.md              # This file
```

## Module Dependencies

```
Models (no dependencies)
  ↓
Networking → Models
  ↓
Persistence → Models
  ↓
Repository → Models, Networking, Persistence, Network.framework
  ↓
UI → Models, Repository
  ↓
App → All modules
```

## Key Features by Module

### Models
- `Character`: Main character model
- `Location`: Location model
- `CharacterResponse`: API response wrapper
- `PageInfo`: Pagination metadata

### Networking
- `APIClient`: HTTP client with async/await
- `NetworkError`: Error types
- Retry logic with exponential backoff
- Rate limit handling

### Persistence
- `CharacterEntity`: SwiftData model
- `PersistenceService`: CRUD operations
- Automatic caching of network responses

### Repository
- `CharacterRepository`: Combines network + cache
- Offline-first approach
- Network connectivity monitoring
- Fallback to cache on network errors

### UI
- `CharacterListView`: List with infinite scroll
- `CharacterDetailView`: Detail screen
- `CharacterListViewModel`: List state management
- `CharacterDetailViewModel`: Detail state management
- Skeleton loading views
- Haptic feedback helpers

## Data Flow

1. **User Action** → View calls ViewModel
2. **ViewModel** → Calls Repository
3. **Repository** → Tries NetworkService first
4. **NetworkService** → Fetches from API
5. **Repository** → Saves to PersistenceService
6. **Repository** → Returns data to ViewModel
7. **ViewModel** → Updates @Published properties
8. **View** → Reacts to state changes

## Offline Flow

1. **Network Error** → Repository detects offline
2. **Repository** → Fetches from PersistenceService
3. **PersistenceService** → Returns cached data
4. **Repository** → Returns cached data to ViewModel
5. **ViewModel** → Updates state with cached data
6. **View** → Displays cached data

## Testing Strategy

- **Unit Tests**: ViewModels and Repository
- **Mock Objects**: NetworkService, PersistenceService, NetworkMonitor
- **Test Coverage**: Loading, pagination, error handling, offline behavior

## Build Requirements

- iOS 17.0+
- Xcode 15.0+
- Swift 5.9+
- Swift Package Manager

