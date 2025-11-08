//
//  CharacterEntity.swift
//  Persistence
//
//  Created by IOS-Developer on 08/11/2025.
//

import Foundation
import SwiftData
import Models

/// SwiftData model for character persistence
@Model
public final class CharacterEntity {
    @Attribute(.unique) public var id: Int
    public var name: String
    public var status: String
    public var species: String
    public var type: String
    public var gender: String
    public var originName: String
    public var originUrl: String
    public var locationName: String
    public var locationUrl: String
    public var image: String
    public var episode: [String]
    public var url: String
    public var created: String
    public var lastUpdated: Date
    
    public init(
        id: Int,
        name: String,
        status: String,
        species: String,
        type: String,
        gender: String,
        originName: String,
        originUrl: String,
        locationName: String,
        locationUrl: String,
        image: String,
        episode: [String],
        url: String,
        created: String,
        lastUpdated: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.status = status
        self.species = species
        self.type = type
        self.gender = gender
        self.originName = originName
        self.originUrl = originUrl
        self.locationName = locationName
        self.locationUrl = locationUrl
        self.image = image
        self.episode = episode
        self.url = url
        self.created = created
        self.lastUpdated = lastUpdated
    }
    
    /// Converts CharacterEntity to Character model
    public func toCharacter() -> Character {
        Character(
            id: id,
            name: name,
            status: status,
            species: species,
            type: type,
            gender: gender,
            origin: Location(name: originName, url: originUrl),
            location: Location(name: locationName, url: locationUrl),
            image: image,
            episode: episode,
            url: url,
            created: created
        )
    }
    
    /// Creates CharacterEntity from Character model
    public static func from(_ character: Character) -> CharacterEntity {
        CharacterEntity(
            id: character.id,
            name: character.name,
            status: character.status,
            species: character.species,
            type: character.type,
            gender: character.gender,
            originName: character.origin.name,
            originUrl: character.origin.url,
            locationName: character.location.name,
            locationUrl: character.location.url,
            image: character.image,
            episode: character.episode,
            url: character.url,
            created: character.created
        )
    }
}

