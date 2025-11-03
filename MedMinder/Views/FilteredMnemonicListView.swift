//
//  FilteredMnemonicListView.swift
//  MedMinder
//
//  Created by AI Assistant
//

import SwiftUI
import CoreData

struct FilteredMnemonicListView: View {
    let title: String
    let mnemonics: [Mnemonic]
    let emptyMessage: String
    
    @State private var searchText = ""
    @State private var selectedTag: ContextCategory?
    @StateObject private var mnemonicViewModel: MnemonicViewModel
    
    init(title: String, mnemonics: [Mnemonic], emptyMessage: String) {
        self.title = title
        self.mnemonics = mnemonics
        self.emptyMessage = emptyMessage
        let context = PersistenceController.shared.container.viewContext
        _mnemonicViewModel = StateObject(wrappedValue: MnemonicViewModel(context: context))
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
            
            VStack(spacing: 0) {
                // Tag Filter Bar
                TagFilterBar(selectedTag: $selectedTag)
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 8)
                    .background(Color.neutralLight)
                
                if filteredMnemonics.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "tray")
                            .font(.system(size: 60))
                            .foregroundStyle(.secondary.opacity(0.5))
                        
                        Text(emptyMessage)
                            .font(.mmBodyMedium)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(40)
                } else {
                    List {
                        ForEach(filteredMnemonics) { mnemonic in
                            NavigationLink {
                                MnemonicDetailView(mnemonic: mnemonic)
                            } label: {
                                MnemonicRowView(mnemonic: mnemonic)
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(role: .destructive) {
                                    mnemonicViewModel.deleteMnemonic(mnemonic)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.large)
        .searchable(text: $searchText, prompt: "Search mnemonics")
    }
}

#Preview {
    NavigationStack {
        FilteredMnemonicListView(
            title: "Due Today",
            mnemonics: [],
            emptyMessage: "No cards due today! 🎉"
        )
    }
}

