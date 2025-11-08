//
//  APIClient.swift
//  Networking
//
//  Created by IOS-Developer on 08/11/2025.
//

import Foundation
import Models

/// Network error types
public enum NetworkError: LocalizedError {
    case invalidURL
    case invalidResponse
    case httpError(Int)
    case decodingError(Error)
    case noData
    case networkUnavailable
    
    public var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .httpError(let code):
            return "HTTP error: \(code)"
        case .decodingError(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        case .noData:
            return "No data received"
        case .networkUnavailable:
            return "Network unavailable"
        }
    }
}

/// Protocol for network service
public protocol NetworkServiceProtocol {
    func fetchCharacters(page: Int) async throws -> CharacterResponse
    func fetchCharacter(id: Int) async throws -> Character
}

/// API Client for Rick & Morty API
public final class APIClient: NetworkServiceProtocol {
    private let baseURL = "https://rickandmortyapi.com/api"
    private let session: URLSession
    private let decoder: JSONDecoder
    
    public init(session: URLSession = .shared) {
        self.session = session
        self.decoder = JSONDecoder()
        self.decoder.keyDecodingStrategy = .convertFromSnakeCase
    }
    
    /// Fetches a page of characters
    /// - Parameter page: Page number (1-indexed)
    /// - Returns: CharacterResponse with pagination info
    public func fetchCharacters(page: Int) async throws -> CharacterResponse {
        guard let url = URL(string: "\(baseURL)/character?page=\(page)") else {
            throw NetworkError.invalidURL
        }
        
        return try await performRequest(url: url)
    }
    
    /// Fetches a single character by ID
    /// - Parameter id: Character ID
    /// - Returns: Character object
    public func fetchCharacter(id: Int) async throws -> Character {
        guard let url = URL(string: "\(baseURL)/character/\(id)") else {
            throw NetworkError.invalidURL
        }
        
        return try await performRequest(url: url)
    }
    
    /// Performs a network request with retry logic
    private func performRequest<T: Decodable>(url: URL, retries: Int = 3) async throws -> T {
        var lastError: Error?
        
        for attempt in 1...retries {
            do {
                let (data, response) = try await session.data(from: url)
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    throw NetworkError.invalidResponse
                }
                
                guard (200...299).contains(httpResponse.statusCode) else {
                    if httpResponse.statusCode == 429 && attempt < retries {
                        // Rate limit - wait before retry
                        try await Task.sleep(nanoseconds: UInt64(pow(2.0, Double(attempt)) * 1_000_000_000))
                        continue
                    }
                    throw NetworkError.httpError(httpResponse.statusCode)
                }
                
                guard !data.isEmpty else {
                    throw NetworkError.noData
                }
                
                do {
                    return try decoder.decode(T.self, from: data)
                } catch {
                    throw NetworkError.decodingError(error)
                }
            } catch {
                lastError = error
                if attempt < retries {
                    // Exponential backoff
                    try await Task.sleep(nanoseconds: UInt64(pow(2.0, Double(attempt)) * 1_000_000_000))
                }
            }
        }
        
        throw lastError ?? NetworkError.networkUnavailable
    }
}

