//
//  RickAndMortyAppApp.swift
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

@main
struct RickAndMortyAppApp: App {
    // SwiftData model container
    let modelContainer: ModelContainer
    
    init() {
        do {
            let schema = Schema([CharacterEntity.self])
            let configuration = ModelConfiguration(schema: schema)
            modelContainer = try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(modelContainer)
        }
    }
}
