//
//  CharacterDetailView.swift
//  UI
//
//  Created by IOS-Developer on 08/11/2025.
//

import SwiftUI
import Models
import Repository
import SDWebImageSwiftUI

/// Character detail view
public struct CharacterDetailView: View {
    @StateObject private var viewModel: CharacterDetailViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var isAppeared = false
    
    public init(repository: CharacterRepositoryProtocol, characterId: Int) {
        _viewModel = StateObject(
            wrappedValue: CharacterDetailViewModel(
                repository: repository,
                characterId: characterId
            )
        )
    }
    
    public var body: some View {
        NavigationStack {
            ZStack {
                switch viewModel.state {
                case .loading:
                    ProgressView()
                        .scaleEffect(1.5)
                    
                case .loaded(let character):
                    characterDetailContent(character)
                    
                case .error(let message):
                    errorStateView(message: message)
                }
            }
            .navigationTitle("Character Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .task {
                await viewModel.loadCharacter()
            }
        }
        .opacity(isAppeared ? 1 : 0)
        .onAppear {
            withAnimation(.easeOut(duration: 0.3)) {
                isAppeared = true
            }
        }
    }
    
    private func characterDetailContent(_ character: Character) -> some View {
        ScrollView {
            VStack(spacing: 24) {
                // Character Image
                WebImage(url: URL(string: character.image)) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    ProgressView()
                        .frame(width: 200, height: 200)
                }
                .frame(width: 200, height: 200)
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(statusColor(for: character.status), lineWidth: 3)
                )
                .shadow(radius: 10)
                .padding(.top)

                // Character Name
                Text(character.name)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                
                // Status Badge
                HStack(spacing: 8) {
                    Circle()
                        .fill(statusColor(for: character.status))
                        .frame(width: 12, height: 12)
                    Text(character.status)
                        .font(.headline)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(statusColor(for: character.status).opacity(0.2))
                .clipShape(Capsule())
                
                // Info Cards
                VStack(spacing: 16) {
                    InfoCard(
                        title: "Species",
                        value: character.species,
                        icon: "pawprint.fill"
                    )
                    
                    if !character.type.isEmpty {
                        InfoCard(
                            title: "Type",
                            value: character.type,
                            icon: "info.circle.fill"
                        )
                    }
                    
                    InfoCard(
                        title: "Gender",
                        value: character.gender,
                        icon: "person.fill"
                    )
                    
                    InfoCard(
                        title: "Origin",
                        value: character.origin.name,
                        icon: "location.fill"
                    )
                    
                    InfoCard(
                        title: "Location",
                        value: character.location.name,
                        icon: "mappin.circle.fill"
                    )
                    
                    InfoCard(
                        title: "Episodes",
                        value: "\(character.episode.count)",
                        icon: "tv.fill"
                    )
                }
                .padding(.horizontal)
            }
            .padding(.bottom)
        }
    }
    
    private func errorStateView(message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 60))
                .foregroundColor(.orange)
            
            Text("Error Loading Character")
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
    
    private func statusColor(for status: String) -> Color {
        switch status.lowercased() {
        case "alive":
            return .green
        case "dead":
            return .red
        default:
            return .gray
        }
    }
}

/// Info card component for detail view
private struct InfoCard: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.accentColor)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.body)
                    .fontWeight(.medium)
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

