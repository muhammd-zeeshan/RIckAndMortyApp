//
//  CharacterDetailViewModel.swift
//  UI
//
//  Created by IOS-Developer on 08/11/2025.
//

import Foundation
import Models
import Repository

/// View state for character detail
public enum CharacterDetailState {
    case loading
    case loaded(Character)
    case error(String)
}

/// ViewModel for character detail screen
@MainActor
public final class CharacterDetailViewModel: ObservableObject {
    @Published public var state: CharacterDetailState = .loading
    
    private let repository: CharacterRepositoryProtocol
    private let characterId: Int
    
    public init(repository: CharacterRepositoryProtocol, characterId: Int) {
        self.repository = repository
        self.characterId = characterId
    }
    
    /// Loads character details
    public func loadCharacter() async {
        state = .loading
        
        do {
            let character = try await repository.fetchCharacter(id: characterId)
            state = .loaded(character)
        } catch {
            // Try to load from cache
            if let cached = try? await repository.getCachedCharacter(id: characterId) {
                state = .loaded(cached)
            } else {
                state = .error(error.localizedDescription)
            }
        }
    }
    
    /// Retries loading after an error
    public func retry() async {
        await loadCharacter()
    }
}

