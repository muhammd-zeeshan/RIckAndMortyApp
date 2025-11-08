//
//  CharacterListViewModelTests.swift
//  AssignmentProjTests
//
//  Created by IOS-Developer on 08/11/2025.
//

import XCTest
import Combine
@testable import UI
@testable import Models
@testable import Repository

@MainActor
final class CharacterListViewModelTests: XCTestCase {
    var viewModel: CharacterListViewModel!
    var mockRepository: MockCharacterRepository!
    
    override func setUp() {
        super.setUp()
        mockRepository = MockCharacterRepository()
        viewModel = CharacterListViewModel(repository: mockRepository)
    }
    
    override func tearDown() {
        viewModel = nil
        mockRepository = nil
        super.tearDown()
    }
    
    func testInitialState() {
        XCTAssertEqual(viewModel.state, .idle)
        XCTAssertTrue(viewModel.characters.isEmpty)
        XCTAssertFalse(viewModel.isLoadingMore)
        XCTAssertTrue(viewModel.hasMorePages)
    }
    
    func testLoadCharactersSuccess() async {
        // Given
        let mockCharacters = createMockCharacters(count: 20)
        let mockResponse = CharacterResponse(
            info: PageInfo(count: 100, pages: 5, next: "next", prev: nil),
            results: mockCharacters
        )
        mockRepository.mockResponse = mockResponse
        
        // When
        await viewModel.loadCharacters()
        
        // Then
        XCTAssertEqual(viewModel.state, .loaded)
        XCTAssertEqual(viewModel.characters.count, 20)
        XCTAssertTrue(viewModel.hasMorePages)
    }
    
    func testLoadCharactersEmpty() async {
        // Given
        let mockResponse = CharacterResponse(
            info: PageInfo(count: 0, pages: 0, next: nil, prev: nil),
            results: []
        )
        mockRepository.mockResponse = mockResponse
        
        // When
        await viewModel.loadCharacters()
        
        // Then
        XCTAssertEqual(viewModel.state, .empty)
        XCTAssertTrue(viewModel.characters.isEmpty)
    }
    
    func testLoadMoreCharacters() async {
        // Given
        let firstPage = createMockCharacters(count: 20, startId: 1)
        let secondPage = createMockCharacters(count: 20, startId: 21)
        
        mockRepository.mockResponse = CharacterResponse(
            info: PageInfo(count: 100, pages: 5, next: "next", prev: nil),
            results: firstPage
        )
        
        await viewModel.loadCharacters()
        
        mockRepository.mockResponse = CharacterResponse(
            info: PageInfo(count: 100, pages: 5, next: "next", prev: nil),
            results: secondPage
        )
        
        // When
        await viewModel.loadMoreCharacters()
        
        // Then
        XCTAssertEqual(viewModel.characters.count, 40)
        XCTAssertTrue(viewModel.hasMorePages)
    }
    
    func testRefresh() async {
        // Given
        let mockCharacters = createMockCharacters(count: 20)
        mockRepository.mockResponse = CharacterResponse(
            info: PageInfo(count: 100, pages: 5, next: "next", prev: nil),
            results: mockCharacters
        )
        
        await viewModel.loadCharacters()
        viewModel.characters.append(contentsOf: createMockCharacters(count: 20, startId: 21))
        
        // When
        await viewModel.refresh()
        
        // Then
        XCTAssertEqual(viewModel.characters.count, 20) // Should reset to first page
    }
    
    // MARK: - Helper Methods
    
    private func createMockCharacters(count: Int, startId: Int = 1) -> [Character] {
        (startId..<startId + count).map { id in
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
}

// MARK: - Mock Repository

class MockCharacterRepository: CharacterRepositoryProtocol {
    var mockResponse: CharacterResponse?
    var mockCharacter: Character?
    var mockError: Error?
    var mockCachedCharacters: [Character] = []
    
    func fetchCharacters(page: Int) async throws -> CharacterResponse {
        if let error = mockError {
            throw error
        }
        return mockResponse ?? CharacterResponse(
            info: PageInfo(count: 0, pages: 0, next: nil, prev: nil),
            results: []
        )
    }
    
    func fetchCharacter(id: Int) async throws -> Character {
        if let error = mockError {
            throw error
        }
        guard let character = mockCharacter else {
            throw NSError(domain: "TestError", code: 404)
        }
        return character
    }
    
    func getCachedCharacters() async throws -> [Character] {
        return mockCachedCharacters
    }
    
    func getCachedCharacter(id: Int) async throws -> Character? {
        return mockCachedCharacters.first { $0.id == id }
    }
}

