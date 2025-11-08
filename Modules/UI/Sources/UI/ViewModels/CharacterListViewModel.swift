//
//  CharacterListViewModel.swift
//  UI
//
//  Created by IOS-Developer on 08/11/2025.
//

import Foundation
import Combine
import Models
import Repository

/// View state for character list
public enum CharacterListState {
    case idle
    case loading
    case loaded
    case error(String)
    case empty
}

/// ViewModel for character list screen
@MainActor
public final class CharacterListViewModel: ObservableObject {
    @Published public var characters: [Character] = []
    @Published public var state: CharacterListState = .idle
    @Published public var isLoadingMore = false
    @Published public var hasMorePages = true
    
    public let repository: CharacterRepositoryProtocol
    private var currentPage = 1
    private var isLoading = false
    
    public init(repository: CharacterRepositoryProtocol) {
        self.repository = repository
    }
    
    /// Loads the first page of characters
    public func loadCharacters() async {
        guard !isLoading else { return }
        
        isLoading = true
        state = .loading
        currentPage = 1
        hasMorePages = true
        
        do {
            let response = try await repository.fetchCharacters(page: currentPage)
            characters = response.results
            hasMorePages = response.info.next != nil
            
            if characters.isEmpty {
                state = .empty
            } else {
                state = .loaded
                HapticFeedback.success()
            }
        } catch {
            // Try to load from cache on error
            do {
                let cached = try await repository.getCachedCharacters()
                if !cached.isEmpty {
                    characters = cached
                    state = .loaded
                } else {
                    state = .error(error.localizedDescription)
                    HapticFeedback.error()
                }
            } catch {
                state = .error(error.localizedDescription)
                HapticFeedback.error()
            }
        }
        
        isLoading = false
    }
    
    /// Loads the next page of characters
    public func loadMoreCharacters() async {
        guard !isLoadingMore && hasMorePages && !isLoading else { return }
        
        isLoadingMore = true
        currentPage += 1
        
        do {
            let response = try await repository.fetchCharacters(page: currentPage)
            characters.append(contentsOf: response.results)
            hasMorePages = response.info.next != nil
        } catch {
            // Silently fail for pagination - user can retry
            currentPage -= 1
        }
        
        isLoadingMore = false
    }
    
    /// Refreshes the character list
    public func refresh() async {
        await loadCharacters()
    }
    
    /// Retries loading after an error
    public func retry() async {
        await loadCharacters()
    }
}

