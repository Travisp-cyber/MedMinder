//
//  DeckDetailView.swift
//  MedMinder
//
//  Created by AI Assistant
//

import SwiftUI
import CoreData

struct DeckDetailView: View {
    let deck: Deck
    
    @State private var searchText = ""
    @State private var selectedTag: ContextCategory?
    @State private var showingAddMnemonicSheet = false
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var mnemonicViewModel: MnemonicViewModel
    @StateObject private var deckViewModel = DeckViewModel(context: PersistenceController.shared.container.viewContext)
    @State private var isFavorite: Bool = false
    
    init(deck: Deck) {
        self.deck = deck
        let context = PersistenceController.shared.container.viewContext
        _mnemonicViewModel = StateObject(wrappedValue: MnemonicViewModel(context: context))
    }
    
    var mnemonics: [Mnemonic] {
        mnemonicViewModel.getMnemonicsForDeck(deck.id)
    }
    
    var dueToday: Int {
        mnemonics.filter { $0.nextReviewDate <= Date() }.count
    }
    
    var availableMnemonics: [Mnemonic] {
        let currentDeckMnemonicIDs = Set(mnemonics.map { $0.id })
        return mnemonicViewModel.mnemonics.filter { !currentDeckMnemonicIDs.contains($0.id) }
    }
    
    var filteredMnemonics: [Mnemonic] {
        var filtered = mnemonics
        
        // Apply tag filter
        if let selectedTag = selectedTag {
            filtered = filtered.filter { $0.context == selectedTag }
        }
        
        // Apply search filter
        if !searchText.isEmpty {
            filtered = filtered.filter {
                $0.topic.localizedCaseInsensitiveContains(searchText) ||
                $0.mnemonic.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return filtered
    }
    
    var body: some View {
        ZStack {
            Color.neutralLight
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 20) {
                    // Deck Header with gradient
                    VStack(spacing: 16) {
                        ZStack {
                            LinearGradient(
                                colors: [
                                    deck.color.opacity(0.3),
                                    deck.color.opacity(0.1)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            
                            Image(systemName: "folder.fill")
                                .font(.system(size: 40))
                                .foregroundStyle(deck.color)
                        }
                        .frame(width: 80, height: 80)
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                        
                        Text(deck.name)
                            .font(.mmHeadingLarge)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)
                        
                        Button(action: {
                            deckViewModel.toggleFavorite(deck: deck)
                            isFavorite.toggle()
                        }) {
                            HStack(spacing: 6) {
                                Image(systemName: isFavorite ? "star.fill" : "star")
                                    .font(.system(size: 18))
                                Text(isFavorite ? "Favorited" : "Favorite")
                                    .font(.mmCaptionSmall)
                            }
                            .foregroundStyle(isFavorite ? Color(hex: "F39C12") : .secondary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background((isFavorite ? Color(hex: "F39C12") : .secondary).opacity(0.1))
                            .cornerRadius(8)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 20)
                    
                    // Stats Overview
                    HStack(spacing: 12) {
                        DeckStatCard(
                            title: "Total",
                            value: "\(mnemonics.count)",
                            icon: "rectangle.stack.fill",
                            color: deck.color
                        )
                        
                        DeckStatCard(
                            title: "Due Today",
                            value: "\(dueToday)",
                            icon: "clock.fill",
                            color: Color(hex: "E74C3C")
                        )
                        
                        DeckStatCard(
                            title: "Mastered",
                            value: "\(mnemonics.filter { $0.repetitions >= 3 }.count)",
                            icon: "star.fill",
                            color: Color(hex: "F39C12")
                        )
                    }
                    
                    // Tag Filter
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Filter by Tag")
                            .font(.mmBodyMedium)
                            .fontWeight(.semibold)
                            .foregroundStyle(.primary)
                        
                        TagFilterBar(selectedTag: $selectedTag)
                    }
                    
                    // Mnemonics List
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Cards")
                                .font(.mmBodyMedium)
                                .fontWeight(.semibold)
                                .foregroundStyle(.primary)
                            
                            Spacer()
                            
                            Button(action: { showingAddMnemonicSheet = true }) {
                                HStack(spacing: 6) {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.system(size: 16))
                                    Text("Add Mnemonic")
                                        .font(.mmCaptionSmall)
                                        .fontWeight(.medium)
                                }
                                .foregroundStyle(deck.color)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(deck.color.opacity(0.1))
                                .cornerRadius(8)
                            }
                        }
                        
                        if filteredMnemonics.isEmpty {
                            VStack(spacing: 16) {
                                Image(systemName: "tray")
                                    .font(.system(size: 50))
                                    .foregroundStyle(.secondary.opacity(0.5))
                                
                                Text(searchText.isEmpty && selectedTag == nil ? "No cards in this deck yet" : "No cards match your filters")
                                    .font(.mmBodyMedium)
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(40)
                        } else {
                            ForEach(filteredMnemonics) { mnemonic in
                                HStack {
                                    NavigationLink {
                                        MnemonicDetailView(mnemonic: mnemonic)
                                    } label: {
                                        MnemonicRowView(mnemonic: mnemonic)
                                    }
                                    .buttonStyle(.plain)
                                    
                                    // Remove from deck button
                                    Button(action: {
                                        removeMnemonicFromDeck(mnemonic)
                                    }) {
                                        Image(systemName: "minus.circle.fill")
                                            .font(.system(size: 20))
                                            .foregroundStyle(.orange)
                                    }
                                    .buttonStyle(.plain)
                                }
                                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                    Button(role: .destructive) {
                                        deleteMnemonic(mnemonic)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                    
                                    Button {
                                        removeMnemonicFromDeck(mnemonic)
                                    } label: {
                                        Label("Remove from Deck", systemImage: "minus.circle")
                                    }
                                    .tint(.orange)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $searchText, prompt: "Search cards in deck")
        .sheet(isPresented: $showingAddMnemonicSheet) {
            AddMnemonicToDeckSheet(
                deck: deck,
                availableMnemonics: availableMnemonics,
                mnemonicViewModel: mnemonicViewModel
            )
        }
        .onAppear {
            mnemonicViewModel.fetchMnemonics()
            isFavorite = deck.isFavorite
        }
    }
    
    private func removeMnemonicFromDeck(_ mnemonic: Mnemonic) {
        mnemonicViewModel.removeMnemonicFromDeck(mnemonicID: mnemonic.id)
    }
    
    private func deleteMnemonic(_ mnemonic: Mnemonic) {
        mnemonicViewModel.deleteMnemonic(mnemonic)
    }
}

struct DeckStatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundStyle(color)
            
            Text(value)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundStyle(.primary)
            
            Text(title)
                .font(.mmCaptionSmall)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .shadow(color: color.opacity(0.1), radius: 8, x: 0, y: 2)
    }
}

// MARK: - Add Mnemonic to Deck Sheet
struct AddMnemonicToDeckSheet: View {
    @Environment(\.dismiss) private var dismiss
    let deck: Deck
    let availableMnemonics: [Mnemonic]
    @ObservedObject var mnemonicViewModel: MnemonicViewModel
    
    @State private var searchText = ""
    @State private var selectedMnemonics: Set<UUID> = []
    
    var filteredMnemonics: [Mnemonic] {
        if searchText.isEmpty {
            return availableMnemonics
        }
        return availableMnemonics.filter {
            $0.topic.localizedCaseInsensitiveContains(searchText) ||
            $0.mnemonic.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.neutralLight
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header
                    VStack(spacing: 12) {
                        HStack {
                            Image(systemName: "folder.fill")
                                .font(.system(size: 24))
                                .foregroundStyle(deck.color)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Add to \(deck.name)")
                                    .font(.mmHeadingSmall)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(.primary)
                                
                                Text("\(availableMnemonics.count) mnemonics available")
                                    .font(.mmCaption)
                                    .foregroundStyle(.secondary)
                            }
                            
                            Spacer()
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        
                        if !selectedMnemonics.isEmpty {
                            HStack {
                                Text("\(selectedMnemonics.count) selected")
                                    .font(.mmBodySmall)
                                    .foregroundStyle(deck.color)
                                
                                Spacer()
                                
                                Button("Clear All") {
                                    selectedMnemonics.removeAll()
                                }
                                .font(.mmCaptionSmall)
                                .foregroundStyle(.secondary)
                            }
                            .padding(.horizontal, 20)
                        }
                    }
                    .background(Color.white)
                    .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
                    
                    // Mnemonics List
                    if filteredMnemonics.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "tray")
                                .font(.system(size: 50))
                                .foregroundStyle(.secondary.opacity(0.5))
                            
                            Text(searchText.isEmpty ? "No mnemonics available to add" : "No mnemonics match your search")
                                .font(.mmBodyMedium)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .padding(40)
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 8) {
                                ForEach(filteredMnemonics) { mnemonic in
                                    MnemonicSelectionRow(
                                        mnemonic: mnemonic,
                                        isSelected: selectedMnemonics.contains(mnemonic.id),
                                        onToggle: {
                                            if selectedMnemonics.contains(mnemonic.id) {
                                                selectedMnemonics.remove(mnemonic.id)
                                            } else {
                                                selectedMnemonics.insert(mnemonic.id)
                                            }
                                        }
                                    )
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 16)
                        }
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "Search mnemonics")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        addSelectedMnemonics()
                        dismiss()
                    }
                    .disabled(selectedMnemonics.isEmpty)
                }
            }
        }
    }
    
    private func addSelectedMnemonics() {
        for mnemonicID in selectedMnemonics {
            if availableMnemonics.contains(where: { $0.id == mnemonicID }) {
                // Update the mnemonic to be associated with this deck
                mnemonicViewModel.updateMnemonicDeck(mnemonicID: mnemonicID, deckID: deck.id)
            }
        }
    }
}

// MARK: - Mnemonic Selection Row
struct MnemonicSelectionRow: View {
    let mnemonic: Mnemonic
    let isSelected: Bool
    let onToggle: () -> Void
    
    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: 12) {
                // Selection indicator
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundStyle(isSelected ? Color.primaryAccent : .secondary)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(mnemonic.topic)
                        .font(.mmBodyMedium)
                        .fontWeight(.semibold)
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.leading)
                    
                    Text(mnemonic.mnemonic)
                        .font(.mmBodySmall)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    
                    HStack(spacing: 8) {
                        Text(mnemonic.context.hashtag)
                            .font(.mmCaptionSmall)
                            .foregroundStyle(Color.primaryAccent)
                        
                        Spacer()
                        
                        if mnemonic.deckID != nil {
                            Text("In deck")
                                .font(.mmCaptionSmall)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                
                Spacer()
            }
            .padding(12)
            .background(isSelected ? Color.primaryAccent.opacity(0.1) : Color.white)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.primaryAccent : Color.gray.opacity(0.2), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        DeckDetailView(
            deck: Deck(name: "Pharmacology", colorHex: "3498DB")
        )
    }
}

