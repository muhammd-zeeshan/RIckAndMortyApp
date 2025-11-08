//
//  PersistenceService.swift
//  Persistence
//
//  Created by IOS-Developer on 08/11/2025.
//

import Foundation
import SwiftData
import Models

/// Protocol for persistence operations
public protocol PersistenceServiceProtocol {
    func saveCharacters(_ characters: [Character]) async throws
    func fetchAllCharacters() async throws -> [Character]
    func fetchCharacter(id: Int) async throws -> Character?
    func clearAll() async throws
}

/// SwiftData-based persistence service
@MainActor
public final class PersistenceService: PersistenceServiceProtocol {
    private let modelContainer: ModelContainer
    
    public init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
    }
    
    /// Saves or updates characters in the database
    public func saveCharacters(_ characters: [Character]) async throws {
        let context = modelContainer.mainContext
        
        for character in characters {
            let predicate = #Predicate<CharacterEntity> { $0.id == character.id }
            let descriptor = FetchDescriptor<CharacterEntity>(predicate: predicate)
            
            if let existing = try? context.fetch(descriptor).first {
                // Update existing
                existing.name = character.name
                existing.status = character.status
                existing.species = character.species
                existing.type = character.type
                existing.gender = character.gender
                existing.originName = character.origin.name
                existing.originUrl = character.origin.url
                existing.locationName = character.location.name
                existing.locationUrl = character.location.url
                existing.image = character.image
                existing.episode = character.episode
                existing.url = character.url
                existing.created = character.created
                existing.lastUpdated = Date()
            } else {
                // Insert new
                context.insert(CharacterEntity.from(character))
            }
        }
        
        try context.save()
    }
    
    /// Fetches all cached characters
    public func fetchAllCharacters() async throws -> [Character] {
        let context = modelContainer.mainContext
        let descriptor = FetchDescriptor<CharacterEntity>(
            sortBy: [SortDescriptor(\.id)]
        )
        let entities = try context.fetch(descriptor)
        return entities.map { $0.toCharacter() }
    }
    
    /// Fetches a single character by ID
    public func fetchCharacter(id: Int) async throws -> Character? {
        let context = modelContainer.mainContext
        let predicate = #Predicate<CharacterEntity> { $0.id == id }
        let descriptor = FetchDescriptor<CharacterEntity>(predicate: predicate)
        return try context.fetch(descriptor).first?.toCharacter()
    }
    
    /// Clears all cached data
    public func clearAll() async throws {
        let context = modelContainer.mainContext
        let descriptor = FetchDescriptor<CharacterEntity>()
        let entities = try context.fetch(descriptor)
        for entity in entities {
            context.delete(entity)
        }
        try context.save()
    }
}

