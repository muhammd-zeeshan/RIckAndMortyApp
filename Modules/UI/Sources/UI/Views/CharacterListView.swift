//
//  CharacterListView.swift
//  UI
//
//  Created by IOS-Developer on 08/11/2025.
//

import SwiftUI
import Models
import Repository

/// Main character list view with infinite scroll and pull-to-refresh
public struct CharacterListView: View {
    @StateObject private var viewModel: CharacterListViewModel
    @State private var selectedCharacter: Character?
    
    public init(repository: CharacterRepositoryProtocol) {
        _viewModel = StateObject(wrappedValue: CharacterListViewModel(repository: repository))
    }
    
    public var body: some View {
        NavigationStack {
            ZStack {
                switch viewModel.state {
                case .idle, .loading:
                    if viewModel.characters.isEmpty {
                        loadingView
                    } else {
                        characterList
                    }
                    
                case .loaded:
                    characterList
                    
                case .empty:
                    emptyStateView
                    
                case .error(let message):
                    errorStateView(message: message)
                }
            }
            .navigationTitle("Characters")
            .task {
                if viewModel.characters.isEmpty {
                    await viewModel.loadCharacters()
                }
            }
            .refreshable {
                await viewModel.refresh()
            }
            .sheet(item: $selectedCharacter) { character in
                CharacterDetailView(
                    repository: viewModel.repository,
                    characterId: character.id
                )
            }
        }
    }
    
    private var characterList: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(viewModel.characters) { character in
                    Button {
                        HapticFeedback.light()
                        selectedCharacter = character
                    } label: {
                        CharacterRowView(character: character)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .onAppear {
                        if character == viewModel.characters.last {
                            Task {
                                await viewModel.loadMoreCharacters()
                            }
                        }
                    }
                    
                    Divider()
                }
                
                if viewModel.isLoadingMore {
                    HStack {
                        Spacer()
                        ProgressView()
                            .padding()
                        Spacer()
                    }
                }
            }
        }
    }
    
    private var loadingView: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(0..<10, id: \.self) { _ in
                    CharacterListItemSkeleton()
                    Divider()
                }
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "person.3.fill")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            Text("No Characters Found")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Try refreshing to load characters")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private func errorStateView(message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 60))
                .foregroundColor(.orange)
            
            Text("Error Loading Characters")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text(message)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button {
                HapticFeedback.medium()
                Task {
                    await viewModel.retry()
                }
            } label: {
                Label("Retry", systemImage: "arrow.clockwise")
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Color.accentColor)
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

