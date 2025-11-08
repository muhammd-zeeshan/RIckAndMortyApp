//
//  CharacterRepository.swift
//  Repository
//
//  Created by IOS-Developer on 08/11/2025.
//

import Foundation
import Network
import Models
import Networking
import Persistence

/// Repository protocol for character data operations
public protocol CharacterRepositoryProtocol {
    func fetchCharacters(page: Int) async throws -> CharacterResponse
    func fetchCharacter(id: Int) async throws -> Character
    func getCachedCharacters() async throws -> [Character]
    func getCachedCharacter(id: Int) async throws -> Character?
}

/// Repository implementation with network and cache integration
@MainActor
public final class CharacterRepository: CharacterRepositoryProtocol {
    private let networkService: NetworkServiceProtocol
    private let persistenceService: PersistenceServiceProtocol
    private let networkMonitor: NetworkMonitorProtocol
    
    public init(
        networkService: NetworkServiceProtocol,
        persistenceService: PersistenceServiceProtocol,
        networkMonitor: NetworkMonitorProtocol? = nil
    ) {
        self.networkService = networkService
        self.persistenceService = persistenceService
        self.networkMonitor = networkMonitor ?? NetworkMonitor()
    }
    
    /// Fetches characters from network with caching
    /// - Parameter page: Page number to fetch
    /// - Returns: CharacterResponse with pagination info
    public func fetchCharacters(page: Int) async throws -> CharacterResponse {
        do {
            let response = try await networkService.fetchCharacters(page: page)
            
            // Cache the results
            try await persistenceService.saveCharacters(response.results)
            
            return response
        } catch {
            // If network fails, try to return cached data
            if !networkMonitor.isConnected {
                let cached = try await persistenceService.fetchAllCharacters()
                if !cached.isEmpty {
                    // Return cached data in response format
                    return CharacterResponse(
                        info: PageInfo(count: cached.count, pages: 1, next: nil, prev: nil),
                        results: cached
                    )
                }
            }
            throw error
        }
    }
    
    /// Fetches a single character by ID
    /// - Parameter id: Character ID
    /// - Returns: Character object
    public func fetchCharacter(id: Int) async throws -> Character {
        do {
            let character = try await networkService.fetchCharacter(id: id)
            
            // Cache the result
            try await persistenceService.saveCharacters([character])
            
            return character
        } catch {
            // If network fails, try to return cached data
            if let cached = try await persistenceService.fetchCharacter(id: id) {
                return cached
            }
            throw error
        }
    }
    
    /// Gets all cached characters
    public func getCachedCharacters() async throws -> [Character] {
        try await persistenceService.fetchAllCharacters()
    }
    
    /// Gets a cached character by ID
    public func getCachedCharacter(id: Int) async throws -> Character? {
        try await persistenceService.fetchCharacter(id: id)
    }
}

/// Protocol for network connectivity monitoring
public protocol NetworkMonitorProtocol {
    var isConnected: Bool { get }
}

/// Network monitor implementation using Network framework
public final class NetworkMonitor: NetworkMonitorProtocol {
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkMonitor")
    private var _isConnected = true
    
    public var isConnected: Bool {
        _isConnected
    }
    
    public init() {
        monitor.pathUpdateHandler = { [weak self] path in
            self?._isConnected = path.status == .satisfied
        }
        monitor.start(queue: queue)
    }
}

