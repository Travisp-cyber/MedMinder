//
//  LibraryView.swift
//  MedMinder
//
//  Created by Travis Park on 2025-10-21.
//

import SwiftUI
import CoreData

struct LibraryView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var deckViewModel: DeckViewModel
    @StateObject private var mnemonicViewModel: MnemonicViewModel
    
    @State private var showingAddDeck = false
    @State private var newDeckName = ""
    @State private var selectedTag: ContextCategory?
    @State private var searchText = ""
    
    init(context: NSManagedObjectContext) {
        _deckViewModel = StateObject(wrappedValue: DeckViewModel(context: context))
        _mnemonicViewModel = StateObject(wrappedValue: MnemonicViewModel(context: context))
    }
    
    var dueToday: [Mnemonic] {
        mnemonicViewModel.mnemonics.filter { $0.nextReviewDate <= Date() }
    }
    
    var recentlyAdded: [Mnemonic] {
        mnemonicViewModel.mnemonics.filter {
            Calendar.current.isDateInToday($0.createdDate)
        }
    }
    
    var filteredMnemonics: [Mnemonic] {
        var mnemonics = mnemonicViewModel.mnemonics
        
        // Apply tag filter
        if let selectedTag = selectedTag {
            mnemonics = mnemonics.filter { $0.context == selectedTag }
        }
        
        // Apply search filter
        if !searchText.isEmpty {
            mnemonics = mnemonics.filter {
            $0.topic.localizedCaseInsensitiveContains(searchText) ||
            $0.mnemonic.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return mnemonics
    }
    
    var groupedMnemonics: [String: [Mnemonic]] {
        let calendar = Calendar.current
        var grouped: [String: [Mnemonic]] = [:]
        
        for mnemonic in filteredMnemonics {
            let dateKey: String
            if calendar.isDateInToday(mnemonic.createdDate) {
                dateKey = "Today"
            } else if calendar.isDateInYesterday(mnemonic.createdDate) {
                dateKey = "Yesterday"
            } else if let daysAgo = calendar.dateComponents([.day], from: mnemonic.createdDate, to: Date()).day, daysAgo < 7 {
                dateKey = "This Week"
            } else {
                dateKey = "Older"
            }
            
            if grouped[dateKey] == nil {
                grouped[dateKey] = []
            }
            grouped[dateKey]?.append(mnemonic)
        }
        
        return grouped
    }
    
    var sortedGroupKeys: [String] {
        let order = ["Today", "Yesterday", "This Week", "Older"]
        return groupedMnemonics.keys.sorted { key1, key2 in
            guard let index1 = order.firstIndex(of: key1),
                  let index2 = order.firstIndex(of: key2) else {
                return key1 < key2
            }
            return index1 < index2
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.neutralLight
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Stats Overview
                        HStack(spacing: 16) {
                            NavigationLink {
                                FilteredMnemonicListView(
                                    title: "All Mnemonics",
                                    mnemonics: mnemonicViewModel.mnemonics,
                                    emptyMessage: "No mnemonics yet. Start generating!"
                                )
                            } label: {
                                StatsCardView(
                                    title: "Mnemonics",
                                    value: "\(mnemonicViewModel.mnemonics.count)",
                                    icon: "brain.head.profile",
                                    color: .primaryAccent
                                )
                            }
                            .buttonStyle(.plain)
                            
                            NavigationLink {
                                AllDecksView(context: viewContext)
                            } label: {
                                StatsCardView(
                                    title: "Decks",
                                    value: "\(deckViewModel.decks.count)",
                                    icon: "folder.fill",
                                    color: .secondaryAccent
                                )
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.top, 8)
                        
                        // Smart Collections
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Quick Access")
                                .font(.mmHeadingSmall)
                                .foregroundStyle(.primary)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    NavigationLink {
                                        FilteredMnemonicListView(
                                            title: "Due Today",
                                            mnemonics: dueToday,
                                            emptyMessage: "No cards due today! 🎉"
                                        )
                                    } label: {
                                        SmartCollectionCard(
                                            title: "Due Today",
                                            count: dueToday.count,
                                            icon: "clock.fill",
                                            color: Color(hex: "E74C3C")
                                        )
                                    }
                                    .buttonStyle(.plain)
                                    
                                    NavigationLink {
                                        FilteredMnemonicListView(
                                            title: "Recently Added",
                                            mnemonics: recentlyAdded,
                                            emptyMessage: "No new cards added today"
                                        )
                                    } label: {
                                        SmartCollectionCard(
                                            title: "Recently Added",
                                            count: recentlyAdded.count,
                                            icon: "star.fill",
                                            color: Color(hex: "F39C12")
                                        )
                                    }
                                    .buttonStyle(.plain)
                                    
                                    NavigationLink {
                                        FilteredMnemonicListView(
                                            title: "All Mnemonics",
                                            mnemonics: mnemonicViewModel.mnemonics,
                                            emptyMessage: "No mnemonics yet. Start generating!"
                                        )
                                    } label: {
                                        SmartCollectionCard(
                                            title: "All Cards",
                                            count: mnemonicViewModel.mnemonics.count,
                                            icon: "square.stack.3d.up.fill",
                                            color: Color.primaryAccent
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                                .padding(.horizontal, 2)
                            }
                        }
                        
                        // Decks Section (Always visible)
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text("Decks")
                                        .font(.mmHeadingSmall)
                                        .foregroundStyle(.primary)
                                    
                                    Spacer()
                                    
                                    Button(action: { showingAddDeck = true }) {
                                        Image(systemName: "plus.circle.fill")
                                            .font(.system(size: 22))
                                            .foregroundStyle(Color.primaryAccent)
                                    }
                                }
                                
                            let favoriteDecks = deckViewModel.decks.filter { $0.isFavorite }
                            if favoriteDecks.isEmpty {
                                VStack(spacing: 12) {
                                    Image(systemName: "folder.badge.plus")
                                        .font(.system(size: 40))
                                        .foregroundStyle(.secondary.opacity(0.5))
                                    
                                    Text("No favorite decks yet")
                                        .font(.mmBodyMedium)
                                        .foregroundStyle(.secondary)
                                    
                                    Text("Mark decks as favorites to see them here")
                                        .font(.mmBodySmall)
                                        .foregroundStyle(.secondary)
                                        .multilineTextAlignment(.center)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 20)
                            } else {
                                ForEach(favoriteDecks) { deck in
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
                        }
                        
                        // Removed inline "All Mnemonics" section per spec
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
            }
            .navigationTitle("Library")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $searchText, prompt: "Search mnemonics")
            .onAppear {
                // Refresh data when view appears
                refreshData()
            }
            .onChange(of: scenePhase) { _, newPhase in
                // Refresh when app becomes active
                if newPhase == .active {
                    refreshData()
                }
            }
            .sheet(isPresented: $showingAddDeck) {
                AddDeckSheet(deckViewModel: deckViewModel)
            }
        }
    }
    
    private func refreshData() {
        mnemonicViewModel.fetchMnemonics()
        deckViewModel.fetchDecks()
    }
    
    private func deleteMnemonic(_ mnemonic: Mnemonic) {
        mnemonicViewModel.deleteMnemonic(mnemonic)
    }
}

// MARK: - Stats Card View
struct StatsCardView: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 10) {
                Image(systemName: icon)
                .font(.system(size: 18))
                    .foregroundStyle(color)
            
            Text("\(title): ")
                .font(.mmBodyMedium)
                .foregroundStyle(.secondary)
            +
            Text(value)
                .font(.mmBodyMedium)
                .fontWeight(.semibold)
                .foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

// MARK: - Deck Card View
struct DeckCardView: View {
    let deck: Deck
    var onToggleFavorite: (() -> Void)? = nil
    
    var body: some View {
        HStack(spacing: 14) {
            // Icon with gradient background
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
                .font(.system(size: 24))
                    .foregroundStyle(deck.color)
            }
            .frame(width: 50, height: 50)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(deck.name)
                    .font(.mmBodyMedium)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)
                
                HStack(spacing: 6) {
                    Image(systemName: "rectangle.stack.fill")
                        .font(.system(size: 10))
                        .foregroundStyle(deck.color)
                
                Text("\(deck.mnemonicCount) cards")
                    .font(.mmCaption)
                    .foregroundStyle(.secondary)
                }
            }
            
            Spacer()
            
            HStack(spacing: 12) {
                Button(action: { onToggleFavorite?() }) {
                    Image(systemName: deck.isFavorite ? "star.fill" : "star")
                        .font(.system(size: 18))
                        .foregroundStyle(deck.isFavorite ? Color(hex: "F39C12") : .secondary)
                        .accessibilityLabel(deck.isFavorite ? "Unfavorite deck" : "Favorite deck")
                }
                .buttonStyle(.plain)
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: deck.color.opacity(0.15), radius: 12, x: 0, y: 4)
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(deck.color.opacity(0.2), lineWidth: 1)
        )
    }
}

// MARK: - Mnemonic Row View
struct MnemonicRowView: View {
    let mnemonic: Mnemonic
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(mnemonic.topic)
                    .font(.mmBodyMedium)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)
                
                Spacer()
                
                Text(mnemonic.context.hashtag)
                    .font(.mmCaptionSmall)
                    .fontWeight(.medium)
                    .foregroundStyle(Color.primaryAccent)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.primaryAccent.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            }
            
            Text(cleanMarkdown(mnemonic.mnemonic))
                .font(.mmBodySmall)
                .foregroundStyle(.secondary)
                .lineLimit(2)
                .lineSpacing(2)
        }
        .glassCard(padding: 14)
    }
    
    private func cleanMarkdown(_ text: String) -> String {
        return text.replacingOccurrences(of: "**", with: "")
    }
}

// MARK: - Empty Library View
struct EmptyLibraryView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "books.vertical")
                .font(.system(size: 48))
                .foregroundStyle(Color.secondaryAccent.opacity(0.3))
            
            Text("No mnemonics yet")
                .font(.mmBodyMedium)
                .fontWeight(.semibold)
                .foregroundStyle(.primary)
            
            Text("Generate your first mnemonic to get started!")
                .font(.mmBodySmall)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .glassCard()
    }
}


#Preview {
    LibraryView(context: PersistenceController.preview.container.viewContext)
}
