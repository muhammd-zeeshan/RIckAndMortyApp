//
//  CharacterRepositoryTests.swift
//  AssignmentProjTests
//
//  Created by IOS-Developer on 08/11/2025.
//

import XCTest
import SwiftData
@testable import Repository
@testable import Models
@testable import Networking
@testable import Persistence

@MainActor
final class CharacterRepositoryTests: XCTestCase {
    var repository: CharacterRepository!
    var mockNetworkService: MockNetworkService!
    var mockPersistenceService: MockPersistenceService!
    var mockNetworkMonitor: MockNetworkMonitor!
    var modelContainer: ModelContainer!
    
    override func setUp() async throws {
        try await super.setUp()
        
        let schema = Schema([CharacterEntity.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: [configuration])
        
        mockNetworkService = MockNetworkService()
        mockPersistenceService = MockPersistenceService(modelContainer: modelContainer)
        mockNetworkMonitor = MockNetworkMonitor()
        
        repository = CharacterRepository(
            networkService: mockNetworkService,
            persistenceService: mockPersistenceService,
            networkMonitor: mockNetworkMonitor
        )
    }
    
    override func tearDown() async throws {
        repository = nil
        mockNetworkService = nil
        mockPersistenceService = nil
        mockNetworkMonitor = nil
        modelContainer = nil
        try await super.tearDown()
    }
    
    func testFetchCharactersSuccess() async throws {
        // Given
        let mockCharacters = createMockCharacters(count: 20)
        let mockResponse = CharacterResponse(
            info: PageInfo(count: 100, pages: 5, next: "next", prev: nil),
            results: mockCharacters
        )
        mockNetworkService.mockResponse = mockResponse
        mockNetworkMonitor.isConnected = true
        
        // When
        let response = try await repository.fetchCharacters(page: 1)
        
        // Then
        XCTAssertEqual(response.results.count, 20)
        XCTAssertTrue(mockPersistenceService.saveCalled)
        XCTAssertEqual(mockPersistenceService.savedCharacters.count, 20)
    }
    
    func testFetchCharactersOffline() async throws {
        // Given
        mockNetworkService.mockError = NetworkError.networkUnavailable
        mockNetworkMonitor.isConnected = false
        let cachedCharacters = createMockCharacters(count: 10)
        mockPersistenceService.mockCachedCharacters = cachedCharacters
        
        // When
        let response = try await repository.fetchCharacters(page: 1)
        
        // Then
        XCTAssertEqual(response.results.count, 10)
        XCTAssertFalse(mockNetworkService.fetchCalled)
    }
    
    func testFetchCharacterSuccess() async throws {
        // Given
        let mockCharacter = createMockCharacter(id: 1)
        mockNetworkService.mockCharacter = mockCharacter
        mockNetworkMonitor.isConnected = true
        
        // When
        let character = try await repository.fetchCharacter(id: 1)
        
        // Then
        XCTAssertEqual(character.id, 1)
        XCTAssertTrue(mockPersistenceService.saveCalled)
    }
    
    func testFetchCharacterOffline() async throws {
        // Given
        mockNetworkService.mockError = NetworkError.networkUnavailable
        mockNetworkMonitor.isConnected = false
        let cachedCharacter = createMockCharacter(id: 1)
        mockPersistenceService.mockCachedCharacter = cachedCharacter
        
        // When
        let character = try await repository.fetchCharacter(id: 1)
        
        // Then
        XCTAssertEqual(character.id, 1)
        XCTAssertFalse(mockNetworkService.fetchCharacterCalled)
    }
    
    // MARK: - Helper Methods
    
    private func createMockCharacters(count: Int, startId: Int = 1) -> [Character] {
        (startId..<startId + count).map { id in
            createMockCharacter(id: id)
        }
    }
    
    private func createMockCharacter(id: Int) -> Character {
        Character(
            id: id,
            name: "Character \(id)",
            status: "Alive",
            species: "Human",
            type: "",
            gender: "Male",
            origin: Location(name: "Earth", url: "https://example.com/1"),
            location: Location(name: "Earth", url: "https://example.com/1"),
            image: "https://example.com/image\(id).jpg",
            episode: [],
            url: "https://example.com/character/\(id)",
            created: "2023-01-01T00:00:00.000Z"
        )
    }
}

// MARK: - Mock Services

class MockNetworkService: NetworkServiceProtocol {
    var mockResponse: CharacterResponse?
    var mockCharacter: Character?
    var mockError: Error?
    var fetchCalled = false
    var fetchCharacterCalled = false
    
    func fetchCharacters(page: Int) async throws -> CharacterResponse {
        fetchCalled = true
        if let error = mockError {
            throw error
        }
        return mockResponse ?? CharacterResponse(
            info: PageInfo(count: 0, pages: 0, next: nil, prev: nil),
            results: []
        )
    }
    
    func fetchCharacter(id: Int) async throws -> Character {
        fetchCharacterCalled = true
        if let error = mockError {
            throw error
        }
        guard let character = mockCharacter else {
            throw NetworkError.noData
        }
        return character
    }
}

class MockPersistenceService: PersistenceServiceProtocol {
    let modelContainer: ModelContainer
    var saveCalled = false
    var savedCharacters: [Character] = []
    var mockCachedCharacters: [Character] = []
    var mockCachedCharacter: Character?
    
    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
    }
    
    func saveCharacters(_ characters: [Character]) async throws {
        saveCalled = true
        savedCharacters = characters
    }
    
    func fetchAllCharacters() async throws -> [Character] {
        return mockCachedCharacters
    }
    
    func fetchCharacter(id: Int) async throws -> Character? {
        return mockCachedCharacter
    }
    
    func clearAll() async throws {
        mockCachedCharacters = []
    }
}

class MockNetworkMonitor: NetworkMonitorProtocol {
    var isConnected: Bool = true
}

