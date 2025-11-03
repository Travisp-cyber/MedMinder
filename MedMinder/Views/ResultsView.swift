//
//  ResultsView.swift
//  MedMinder
//
//  Created by Travis Park on 2025-10-21.
//

import SwiftUI

struct ResultsView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    
    let topic: String
    let context: ContextCategory
    let mnemonics: [GeminiMnemonicResponse]
    
    @State private var selectedDeckID: UUID?
    @State private var showingBanner = false
    @State private var bannerTitle = ""
    @State private var bannerMessage = ""
    @State private var savedCount = 0
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text("Generated Mnemonics")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    HStack {
                        Label(topic, systemImage: "brain.head.profile")
                        Spacer()
                        Text(context.hashtag)
                            .font(.caption)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.blue.opacity(0.2))
                            .foregroundStyle(.blue)
                            .cornerRadius(8)
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                // Mnemonics List
                ForEach(Array(mnemonics.enumerated()), id: \.offset) { index, mnemonic in
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Mnemonic \(index + 1)")
                                .font(.headline)
                            Spacer()
                            Button(action: {
                                saveMnemonic(mnemonic)
                            }) {
                                Image(systemName: "square.and.arrow.down")
                                    .foregroundStyle(.blue)
                            }
                        }
                        
                        Text(mnemonic.mnemonic)
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundStyle(.primary)
                        
                        Divider()
                        
                        Text("Explanation")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        
                        Text(mnemonic.explanation)
                            .font(.body)
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)
                }
                
                // Save All Button
                Button(action: saveAllMnemonics) {
                    HStack {
                        Image(systemName: "folder.badge.plus")
                        Text("Save All to Library")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .foregroundStyle(.white)
                    .cornerRadius(12)
                }
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .notificationBanner(
            isPresented: $showingBanner,
            title: bannerTitle,
            message: bannerMessage,
            icon: "checkmark.circle.fill"
        )
    }
    
    private func saveMnemonic(_ mnemonic: GeminiMnemonicResponse) {
        let mnemonicVM = MnemonicViewModel(context: viewContext)
        mnemonicVM.saveMnemonic(
            topic: topic,
            mnemonic: mnemonic.mnemonic,
            explanation: mnemonic.explanation,
            context: context,
            deckID: selectedDeckID
        )
        savedCount = 1
        bannerTitle = "Saved!"
        bannerMessage = "Mnemonic added to your library"
        withAnimation(.spring()) {
            showingBanner = true
        }
    }
    
    private func saveAllMnemonics() {
        let mnemonicVM = MnemonicViewModel(context: viewContext)
        
        for mnemonic in mnemonics {
            mnemonicVM.saveMnemonic(
                topic: topic,
                mnemonic: mnemonic.mnemonic,
                explanation: mnemonic.explanation,
                context: context,
                deckID: selectedDeckID
            )
        }
        
        savedCount = mnemonics.count
        bannerTitle = "All Saved! 🎉"
        bannerMessage = "\(savedCount) mnemonics added to your library"
        withAnimation(.spring()) {
            showingBanner = true
        }
    }
}

#Preview {
    ResultsView(
        topic: "Cranial Nerves",
        context: .definition,
        mnemonics: [
            GeminiMnemonicResponse(
                mnemonic: "On Old Olympus's Towering Top",
                explanation: "O - Olfactory, O - Optic, O - Oculomotor..."
            )
        ]
    )
}

