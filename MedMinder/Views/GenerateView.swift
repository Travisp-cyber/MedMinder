//
//  GenerateView.swift
//  MedMinder
//
//  Created by Travis Park on 2025-10-21.
//

import SwiftUI
import CoreData

struct GenerateView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var viewModel = GeminiViewModel()
    @StateObject private var deckViewModel: DeckViewModel
    @State private var topic = ""
    @State private var selectedContext: ContextCategory = .definition
    @State private var selectedDeck: Deck?
    @State private var showingAddDeck = false
    @State private var showingBanner = false
    @State private var bannerTitle = ""
    @State private var bannerMessage = ""
    @FocusState private var isTopicFieldFocused: Bool
    
    let preSelectedDeck: Deck?
    
    init(preSelectedDeck: Deck? = nil) {
        self.preSelectedDeck = preSelectedDeck
        let context = PersistenceController.shared.container.viewContext
        _deckViewModel = StateObject(wrappedValue: DeckViewModel(context: context))
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.neutralLight
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Generate Mnemonics")
                                .font(.mmHeadingLarge)
                                .foregroundStyle(.primary)
                            
                            Text("AI-powered medical mnemonics in seconds")
                                .font(.mmBodyMedium)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        
                        // Input Section
                        VStack(alignment: .leading, spacing: 18) {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                Text("Medical Topic")
                                    .font(.mmBodySmall)
                                    .fontWeight(.medium)
                                    .foregroundStyle(Color.secondaryAccent)
                                    
                                    Spacer()
                                    
                                    // Add Deck Button
                                    Button(action: { showingAddDeck = true }) {
                                        HStack(spacing: 4) {
                                            Image(systemName: "plus.circle.fill")
                                                .font(.system(size: 16))
                                            Text("Add Deck")
                                                .font(.mmCaptionSmall)
                                        }
                                        .foregroundStyle(Color.primaryAccent)
                                    }
                                }
                                
                                TextField("e.g., Cranial nerves, ECG changes", text: $topic)
                                    .textFieldStyle(GlassInputFieldStyle())
                                    .focused($isTopicFieldFocused)
                                    .submitLabel(.done)
                                    .onSubmit {
                                        isTopicFieldFocused = false
                                    }
                                    .autocapitalization(.none)
                                    .disableAutocorrection(true)
                                
                                // Show selected deck if any
                                if let deck = selectedDeck {
                                    HStack(spacing: 8) {
                                        Image(systemName: "folder.fill")
                                            .font(.system(size: 14))
                                            .foregroundStyle(deck.color)
                                        
                                        Text(deck.name)
                                            .font(.mmBodySmall)
                                            .fontWeight(.medium)
                                            .foregroundStyle(deck.color)
                                        
                                        Spacer()
                                        
                                        Button(action: { selectedDeck = nil }) {
                                            Image(systemName: "xmark.circle.fill")
                                                .font(.system(size: 16))
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                    .padding(10)
                                    .background(deck.color.opacity(0.1))
                                    .cornerRadius(8)
                                }
                            }
                            
                            VStack(alignment: .leading, spacing: 10) {
                                Text("What do you want to remember?")
                                    .font(.mmBodySmall)
                                    .fontWeight(.medium)
                                    .foregroundStyle(Color.secondaryAccent)
                                
                                Menu {
                                    ForEach(ContextCategory.allCases) { category in
                                        Button(action: {
                                            selectedContext = category
                                        }) {
                                            HStack {
                                                Text(category.rawValue)
                                                if selectedContext == category {
                                                    Image(systemName: "checkmark")
                                                }
                                            }
                                        }
                                    }
                                } label: {
                                    HStack {
                                        Text(selectedContext.rawValue)
                                            .foregroundStyle(.primary)
                                        
                                        Spacer()
                                        
                                        Image(systemName: "chevron.down")
                                            .font(.system(size: 14))
                                            .foregroundStyle(Color.secondaryAccent)
                                    }
                                    .padding(14)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .fill(Color.white)
                                            .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 1)
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                    )
                                }
                            }
                        }
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(16)
                        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
                        
                        // Generate Button
                        Button(action: generateMnemonics) {
                            HStack(spacing: 10) {
                                if viewModel.isGenerating {
                                    ProgressView()
                                        .progressViewStyle(.circular)
                                        .tint(.white)
                                } else {
                                    Image(systemName: "sparkles")
                                    Text("Generate with AI")
                                }
                            }
                        }
                        .buttonStyle(ModernButtonStyle(color: .primaryAccent))
                        .disabled(topic.isEmpty || viewModel.isGenerating)
                        .opacity(topic.isEmpty ? 0.5 : 1.0)
                        
                        // Error Message
                        if let error = viewModel.errorMessage {
                            HStack(spacing: 12) {
                                Image(systemName: "info.circle.fill")
                                    .foregroundStyle(Color.primaryAccent)
                                
                                Text(error)
                                    .font(.mmBodySmall)
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(14)
                            .background(Color.white)
                            .cornerRadius(12)
                            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
                        }
                        
                        // Results Section - Shows inline below button
                        if !viewModel.generatedMnemonics.isEmpty {
                            ForEach(Array(viewModel.generatedMnemonics.enumerated()), id: \.offset) { _, mnemonic in
                                GeneratedMnemonicCard(
                                    topic: topic,
                                    context: selectedContext,
                                    mnemonic: mnemonic,
                                    onSave: {
                                        saveMnemonic(mnemonic)
                                    }
                                )
                            }
                        }
                        
                        Spacer(minLength: 40)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                }
                .onTapGesture {
                    isTopicFieldFocused = false
                    hideKeyboard()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .notificationBanner(
                isPresented: $showingBanner,
                title: bannerTitle,
                message: bannerMessage,
                icon: "checkmark.circle.fill"
            )
            .sheet(isPresented: $showingAddDeck) {
                AddDeckSheet(
                    deckViewModel: deckViewModel,
                    onDeckCreated: { newDeck in
                        selectedDeck = newDeck
                    }
                )
            }
            .onAppear {
                if let preSelectedDeck = preSelectedDeck {
                    selectedDeck = preSelectedDeck
                }
            }
        }
    }
    
    private func generateMnemonics() {
        isTopicFieldFocused = false
        hideKeyboard()
        Task {
            await viewModel.generateMnemonics(topic: topic, context: selectedContext.rawValue)
        }
    }
    
    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
    
    private func saveMnemonic(_ mnemonicResponse: GeminiMnemonicResponse) {
        let mnemonicVM = MnemonicViewModel(context: viewContext)
        mnemonicVM.saveMnemonic(
            topic: topic,
            mnemonic: mnemonicResponse.mnemonic,
            explanation: mnemonicResponse.explanation,
            context: selectedContext,
            deckID: selectedDeck?.id
        )
        bannerTitle = "Saved!"
        bannerMessage = selectedDeck != nil ? "Mnemonic added to \(selectedDeck!.name)" : "Mnemonic added to your library"
        withAnimation(.spring()) {
            showingBanner = true
        }
    }
}

// MARK: - Style Toggle Button
struct StyleToggleButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.mmCaption)
                .fontWeight(.medium)
                .foregroundStyle(isSelected ? .white : Color.secondaryAccent)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(isSelected ? Color.primaryAccent : Color.white)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(isSelected ? Color.clear : Color.secondaryAccent.opacity(0.2), lineWidth: 1)
                )
        }
        .animation(.spring(response: 0.3), value: isSelected)
    }
}

// MARK: - Generated Mnemonic Card (Inline Display)
struct GeneratedMnemonicCard: View {
    let topic: String
    let context: ContextCategory
    let mnemonic: GeminiMnemonicResponse
    let onSave: () -> Void
    
    var body: some View {
            VStack(spacing: 0) {
            // Header with Topic
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("Topic:")
                        .font(.mmBodySmall)
                            .foregroundStyle(.secondary)
                    
                    Text(topic)
                        .font(.mmBodySmall)
                        .foregroundStyle(.primary)
                }
                    
                Text(context.hashtag)
                    .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Color.primaryAccent)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
            .background(Color.white)
                
                Divider()
                .background(Color.gray.opacity(0.2))
            
            // Mnemonic
            VStack(alignment: .leading, spacing: 12) {
                Text("Mnemonic")
                    .font(.mmBodySmall)
                    .foregroundStyle(.secondary)
                
                Text(cleanMarkdown(mnemonic.mnemonic))
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(20)
            .background(Color.neutralWarm.opacity(0.3))
                
                Divider()
                .background(Color.gray.opacity(0.2))
            
            // Explanation
            VStack(alignment: .leading, spacing: 12) {
                Text("Explanation")
                    .font(.mmBodySmall)
                    .foregroundStyle(.secondary)
                
                Text(cleanMarkdown(mnemonic.explanation))
                    .font(.mmBodyMedium)
                    .foregroundStyle(.secondary)
                    .lineSpacing(4)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
            .background(Color.white)
                
                // Save Button
            Button(action: onSave) {
                    HStack(spacing: 10) {
                    Image(systemName: "arrow.down.circle.fill")
                        Text("Save to Library")
                    }
                }
                .buttonStyle(ModernButtonStyle(color: .primaryAccent))
                .padding(20)
            .background(Color.white)
        }
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
    }
    
    private func cleanMarkdown(_ text: String) -> String {
        return text.replacingOccurrences(of: "**", with: "")
    }
}

#Preview {
    GenerateView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
