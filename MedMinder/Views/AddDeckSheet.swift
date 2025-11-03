//
//  AddDeckSheet.swift
//  MedMinder
//
//  Created by AI Assistant
//

import SwiftUI
import CoreData

struct AddDeckSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var deckViewModel: DeckViewModel
    var onDeckCreated: ((Deck) -> Void)? = nil
    
    @State private var deckName = ""
    @State private var selectedColorHex = Deck.predefinedColors[0]
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.neutralLight
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Deck Name
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Deck Name")
                                .font(.mmBodyMedium)
                                .fontWeight(.semibold)
                                .foregroundStyle(.primary)
                            
                            TextField("e.g., Pharmacology", text: $deckName)
                                .textFieldStyle(GlassInputFieldStyle())
                        }
                        
                        // Color Picker
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Deck Color")
                                .font(.mmBodyMedium)
                                .fontWeight(.semibold)
                                .foregroundStyle(.primary)
                            
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 60))], spacing: 12) {
                                ForEach(Deck.predefinedColors, id: \.self) { colorHex in
                                    ColorPickerButton(
                                        colorHex: colorHex,
                                        isSelected: selectedColorHex == colorHex,
                                        action: { selectedColorHex = colorHex }
                                    )
                                }
                            }
                        }
                        
                        // Preview
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Preview")
                                .font(.mmBodyMedium)
                                .fontWeight(.semibold)
                                .foregroundStyle(.primary)
                            
                            HStack(spacing: 14) {
                                Image(systemName: "folder.fill")
                                    .font(.system(size: 24))
                                    .foregroundStyle(Color(hex: selectedColorHex))
                                    .frame(width: 44, height: 44)
                                    .background(
                                        LinearGradient(
                                            colors: [
                                                Color(hex: selectedColorHex).opacity(0.2),
                                                Color(hex: selectedColorHex).opacity(0.1)
                                            ],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(deckName.isEmpty ? "Deck Name" : deckName)
                                        .font(.mmBodyMedium)
                                        .fontWeight(.semibold)
                                        .foregroundStyle(deckName.isEmpty ? .secondary : .primary)
                                    
                                    Text("0 cards")
                                        .font(.mmCaption)
                                        .foregroundStyle(.secondary)
                                }
                                
                                Spacer()
                            }
                            .padding(16)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("New Deck")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        if !deckName.isEmpty {
                            deckViewModel.createDeck(name: deckName, colorHex: selectedColorHex)
                            
                            // Find the newly created deck and pass it back
                            if let newDeck = deckViewModel.decks.first(where: { $0.name == deckName }) {
                                onDeckCreated?(newDeck)
                            }
                            
                            dismiss()
                        }
                    }
                    .disabled(deckName.isEmpty)
                }
            }
        }
    }
}

struct ColorPickerButton: View {
    let colorHex: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(Color(hex: colorHex))
                    .frame(width: 50, height: 50)
                
                if isSelected {
                    Circle()
                        .stroke(Color(hex: colorHex), lineWidth: 3)
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: "checkmark")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.white)
                }
            }
        }
        .animation(.spring(response: 0.3), value: isSelected)
    }
}

#Preview {
    AddDeckSheet(
        deckViewModel: DeckViewModel(context: PersistenceController.preview.container.viewContext),
        onDeckCreated: { _ in }
    )
}

