# Rick & Morty Characters App

A modern iOS app built with SwiftUI, following Clean Architecture and MVVM patterns. The app fetches character data from the Rick & Morty API with pagination, caching, and offline support.

## 🏗️ Architecture

The project is modularized using Swift Package Manager (SPM) with the following modules:

- **Models**: Core data models for characters and API responses
- **Networking**: API client with retry logic and error handling
- **Persistence**: SwiftData-based caching layer for offline support
- **Repository**: Business logic layer that combines network and cache
- **UI**: SwiftUI views, ViewModels, and UI components

## ✨ Features

### List Screen
- ✅ Infinite scrolling pagination (loads 20 items per page)
- ✅ Pull-to-refresh functionality
- ✅ Skeleton loading placeholders
- ✅ Smooth fade-in animations on item appear
- ✅ Error states with retry button
- ✅ Empty state handling
- ✅ Offline mode with cached data

### Detail Screen
- ✅ Detailed character information
- ✅ Smooth transition animations
- ✅ Offline support with cached data
- ✅ Error handling with retry

### Additional Features
- ✅ Haptic feedback on interactions
- ✅ Dark mode support (automatic via SwiftUI)
- ✅ Network connectivity monitoring
- ✅ Image caching via AsyncImage
- ✅ Retry logic with exponential backoff
- ✅ Rate limit handling

## 🚀 Setup Instructions

### 1. Add Swift Package Modules to Xcode

Since the modules are local packages, you need to add them to your Xcode project:

1. Open `AssignmentProj.xcodeproj` in Xcode
2. Select the project in the navigator
3. Select the `AssignmentProj` target
4. Go to the "Package Dependencies" tab
5. Click the "+" button
6. Click "Add Local..." 
7. Add each module from the `Modules` directory:
   - `Modules/Models`
   - `Modules/Networking`
   - `Modules/Persistence`
   - `Modules/Repository`
   - `Modules/UI`

Alternatively, you can add them via File → Add Package Dependencies → Add Local...

### 2. Build and Run

1. Select a simulator or device
2. Press ⌘R to build and run
3. The app will fetch characters from the Rick & Morty API

## 🧪 Testing

Unit tests are included for:
- `CharacterListViewModel`: Tests loading, pagination, refresh, and error states
- `CharacterRepository`: Tests network and cache integration, offline behavior

Run tests with ⌘U in Xcode.

## 📱 Requirements

- iOS 17.0+
- Xcode 15.0+
- Swift 5.9+

## 🎨 UI/UX Highlights

- **Smooth Animations**: Fade-in and slide-up animations for list items
- **Skeleton Loading**: Shimmer effect while loading
- **Haptic Feedback**: Tactile responses for user interactions
- **Dark Mode**: Automatic support via SwiftUI's adaptive colors
- **Error States**: User-friendly error messages with retry options
- **Empty States**: Helpful messages when no data is available

## 🔧 Technical Details

### Pagination
- Page size: 20 items per page
- Infinite scroll triggers when reaching the last item
- Prevents duplicate requests

### Caching
- Uses SwiftData for persistence
- Automatically caches all fetched data
- Falls back to cache when offline
- Updates cache on successful network requests

### Error Handling
- Network errors with retry logic
- Rate limit handling with exponential backoff
- Offline detection and cache fallback
- User-friendly error messages

### Performance
- Lazy loading for list items
- Efficient image loading with AsyncImage
- Background network requests
- Optimized SwiftData queries

## 📦 Module Dependencies

```
Models (no dependencies)
  ↓
Networking → Models
  ↓
Persistence → Models
  ↓
Repository → Models, Networking, Persistence
  ↓
UI → Models, Repository
```

## 🎯 API

The app uses the [Rick & Morty API](https://rickandmortyapi.com/):
- Base URL: `https://rickandmortyapi.com/api`
- Endpoint: `/character`
- Supports pagination via `?page=N` query parameter

## 📝 Code Quality

- Clean Architecture principles
- MVVM pattern
- Protocol-oriented programming
- Comprehensive error handling
- Unit tests for critical components
- Documentation comments
- Swift style conventions

## 🔄 Future Enhancements

Potential improvements:
- Search functionality
- Filter by status/species
- Favorites/bookmarks
- Image caching library (SDWebImage/Nuke)
- More comprehensive error messages
- Analytics integration

