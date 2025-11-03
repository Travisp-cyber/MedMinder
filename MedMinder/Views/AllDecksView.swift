//
//  AllDecksView.swift
//  MedMinder
//
//  Created by AI Assistant
//

import SwiftUI
import CoreData

struct AllDecksView: View {
    @StateObject private var deckViewModel: DeckViewModel
    @State private var searchText = ""
    
    init(context: NSManagedObjectContext) {
        _deckViewModel = StateObject(wrappedValue: DeckViewModel(context: context))
    }
    
    var filteredDecks: [Deck] {
        if searchText.isEmpty { return deckViewModel.decks }
        return deckViewModel.decks.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }
    
    var body: some View {
        ZStack {
            Color.neutralLight
                .ignoresSafeArea()
            
            if filteredDecks.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "folder")
                        .font(.system(size: 60))
                        .foregroundStyle(.secondary.opacity(0.5))
                    Text("No decks")
                        .font(.mmBodyMedium)
                        .foregroundStyle(.secondary)
                }
                .padding(40)
            } else {
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(filteredDecks) { deck in
                            NavigationLink {
                                DeckDetailView(deck: deck)
                            } label: {
                                DeckCardView(
                                    deck: deck,
                                    onToggleFavorite: {
                                        deckViewModel.toggleFavorite(deck: deck)
                                    }
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(20)
                }
            }
        }
        .navigationTitle("All Decks")
        .navigationBarTitleDisplayMode(.large)
        .searchable(text: $searchText, prompt: "Search decks")
        .onAppear { deckViewModel.fetchDecks() }
    }
}

#Preview {
    NavigationStack {
        AllDecksView(context: PersistenceController.preview.container.viewContext)
    }
}


