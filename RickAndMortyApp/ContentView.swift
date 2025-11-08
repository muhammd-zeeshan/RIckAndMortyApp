//
//  ContentView.swift
//  RickAndMortyApp
//
//  Created by IOS-Developer on 08/11/2025.
//

import SwiftUI
import SwiftData
import Models
import Networking
import Persistence
import Repository
import UI

struct ContentView: View {
    @State private var repository: CharacterRepositoryProtocol?
    
    var body: some View {
        Group {
            if let repository = repository {
                CharacterListView(repository: repository)
            } else {
                ProgressView("Initializing...")
                    .task {
                        setupRepository()
                    }
            }
        }
    }
    
    private func setupRepository() {
        // Create ModelContainer manually
        let schema = Schema([CharacterEntity.self])
        let modelContainer = try! ModelContainer(for: schema)
        
        let networkService = APIClient()
        let persistenceService = PersistenceService(modelContainer: modelContainer)
        let repository = CharacterRepository(
            networkService: networkService,
            persistenceService: persistenceService
        )
        
        self.repository = repository
    }}

#Preview {
    ContentView()
}
