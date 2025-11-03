//
//  StudyView.swift
//  MedMinder
//
//  Created by Travis Park on 2025-10-21.
//

import SwiftUI
import CoreData

struct StudyView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var sessionViewModel: ReviewSessionViewModel
    
    @State private var isFlipped = false
    @State private var cardOffset: CGSize = .zero
    @State private var cardRotation: Double = 0
    @State private var showingFilter = false
    @State private var selectedDeckFilter: UUID? = nil
    @State private var selectedContextFilter: ContextCategory? = nil
    
    init(context: NSManagedObjectContext) {
        let mnemonicVM = MnemonicViewModel(context: context)
        _sessionViewModel = StateObject(wrappedValue: ReviewSessionViewModel(mnemonicViewModel: mnemonicVM))
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.neutralLight
                    .ignoresSafeArea()
                
                if sessionViewModel.isSessionComplete {
                    CompletionView(
                        stats: sessionViewModel.stats,
                        onRestart: {
                            sessionViewModel.resetSession()
                        }
                    )
                } else if let card = sessionViewModel.currentCard {
                    VStack(spacing: 0) {
                        // Progress Section
                        VStack(spacing: 16) {
                            // Progress Bar
                            GeometryReader { geometry in
                                ZStack(alignment: .leading) {
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .fill(Color.secondaryAccent.opacity(0.15))
                                        .frame(height: 8)
                                    
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .fill(Color.primaryAccent.gradient)
                                        .frame(width: geometry.size.width * sessionViewModel.progress, height: 8)
                                }
                            }
                            .frame(height: 8)
                            
                            HStack {
                                Text("Card \(sessionViewModel.currentCardIndex + 1) of \(sessionViewModel.dueCards.count)")
                                    .font(.mmBodySmall)
                                    .foregroundStyle(.secondary)
                                
                                Spacer()
                                
                                Text("\(sessionViewModel.cardsRemaining) remaining")
                                    .font(.mmBodySmall)
                                    .fontWeight(.medium)
                                    .foregroundStyle(Color.primaryAccent)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        
                        Spacer()
                        
                        // Flashcard
                        FlashcardView(
                            mnemonic: card,
                            isFlipped: isFlipped
                        )
                        .rotation3DEffect(
                            .degrees(isFlipped ? 180 : 0),
                            axis: (x: 0, y: 1, z: 0)
                        )
                        .offset(cardOffset)
                        .rotationEffect(.degrees(cardRotation))
                        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: isFlipped)
                        .animation(.spring(response: 0.3), value: cardOffset)
                        .onTapGesture {
                            withAnimation(.spring(response: 0.6)) {
                                isFlipped.toggle()
                            }
                        }
                        .gesture(
                            DragGesture()
                                .onChanged { gesture in
                                    cardOffset = gesture.translation
                                    cardRotation = Double(gesture.translation.width / 20)
                                }
                                .onEnded { gesture in
                                    if abs(gesture.translation.width) > 100 {
                                        let rating: SRSRating = gesture.translation.width > 0 ? .good : .again
                                        handleRating(rating)
                                    }
                                    cardOffset = .zero
                                    cardRotation = 0
                                }
                        )
                        .padding(.horizontal, 20)
                        
                        Spacer()
                        
                        // Rating Buttons (only show when flipped)
                        if isFlipped {
                            VStack(spacing: 14) {
                                Text("How well did you remember?")
                                    .font(.mmBodySmall)
                                    .foregroundStyle(.secondary)
                                
                                HStack(spacing: 10) {
                                    RatingButton(
                                        title: "Again",
                                        subtitle: "< 1m",
                                        color: Color(hex: "E74C3C"),
                                        action: { handleRating(.again) }
                                    )
                                    
                                    RatingButton(
                                        title: "Hard",
                                        subtitle: "< 1d",
                                        color: Color(hex: "F39C12"),
                                        action: { handleRating(.hard) }
                                    )
                                    
                                    RatingButton(
                                        title: "Good",
                                        subtitle: "\(nextInterval(card, .good))d",
                                        color: Color(hex: "27AE60"),
                                        action: { handleRating(.good) }
                                    )
                                    
                                    RatingButton(
                                        title: "Easy",
                                        subtitle: "\(nextInterval(card, .easy))d",
                                        color: Color.primaryAccent,
                                        action: { handleRating(.easy) }
                                    )
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, 20)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                        } else {
                            Text("Tap card to reveal")
                                .font(.mmBodySmall)
                                .foregroundStyle(.secondary)
                                .padding(.bottom, 30)
                        }
                    }
                } else {
                    EmptyStateView()
                }
            }
            .navigationTitle("Study")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingFilter = true }) {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                            .foregroundStyle(Color.primaryAccent)
                    }
                }
            }
            .sheet(isPresented: $showingFilter) {
                FilterSheetView(
                    selectedDeckFilter: $selectedDeckFilter,
                    selectedContextFilter: $selectedContextFilter,
                    onApply: {
                        applyFilters()
                        showingFilter = false
                    }
                )
                .presentationDetents([.medium])
            }
        }
    }
    
    private func handleRating(_ rating: SRSRating) {
        sessionViewModel.rateCard(rating: rating)
        withAnimation(.spring(response: 0.4)) {
            isFlipped = false
        }
        cardOffset = .zero
        cardRotation = 0
    }
    
    private func nextInterval(_ mnemonic: Mnemonic, _ rating: SRSRating) -> Int {
        return SRSLogic.calculateNextReview(mnemonic: mnemonic, rating: rating).interval
    }
    
    private func applyFilters() {
        sessionViewModel.applyFilters(deckID: selectedDeckFilter, context: selectedContextFilter)
        isFlipped = false
        cardOffset = .zero
        cardRotation = 0
    }
}

// MARK: - Flashcard View
struct FlashcardView: View {
    let mnemonic: Mnemonic
    let isFlipped: Bool
    
    var body: some View {
        ZStack {
            // Front side (Topic)
            if !isFlipped {
                VStack(spacing: 20) {
                    Image(systemName: "brain.head.profile")
                        .font(.system(size: 44))
                        .foregroundStyle(Color.primaryAccent)
                    
                    Text(mnemonic.topic)
                        .font(.mmHeadingMedium)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.primary)
                    
                    Text(mnemonic.context.hashtag)
                        .font(.mmCaption)
                        .fontWeight(.medium)
                        .foregroundStyle(Color.primaryAccent)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(Color.primaryAccent.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(32)
            }
            
            // Back side (Mnemonic + Explanation)
            if isFlipped {
                ScrollView {
                    VStack(spacing: 20) {
                        Text(mnemonic.mnemonic)
                            .font(.mmBodyLarge)
                            .fontWeight(.semibold)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.primary)
                            .lineSpacing(4)
                        
                        Rectangle()
                            .fill(Color.glassBorder)
                            .frame(height: 1)
                            .padding(.horizontal, 20)
                        
                        Text(mnemonic.explanation)
                            .font(.mmBodyMedium)
                            .multilineTextAlignment(.leading)
                            .foregroundStyle(.secondary)
                            .lineSpacing(3)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(32)
                }
                .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
            }
        }
        .frame(height: 420)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.12), radius: 20, x: 0, y: 10)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Color.glassBorder, lineWidth: 1)
        )
    }
}

// MARK: - Rating Button
struct RatingButton: View {
    let title: String
    let subtitle: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(title)
                    .font(.mmBodySmall)
                    .fontWeight(.semibold)
                Text(subtitle)
                    .font(.mmCaptionSmall)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(color)
                    .shadow(color: color.opacity(0.3), radius: 8, x: 0, y: 4)
            )
            .foregroundStyle(.white)
        }
    }
}

// MARK: - Completion View
struct CompletionView: View {
    let stats: ReviewStats
    let onRestart: () -> Void
    
    var body: some View {
        VStack(spacing: 28) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundStyle(Color.primaryAccent.gradient)
            
            Text("Session Complete! 🎉")
                .font(.mmHeadingLarge)
                .foregroundStyle(.primary)
            
            VStack(spacing: 14) {
                StatRow(label: "Reviewed Today", value: "\(stats.cardsReviewedToday)")
                StatRow(label: "Current Streak", value: "\(stats.currentStreak) days")
                StatRow(label: "Total Reviews", value: "\(stats.totalCardsReviewed)")
            }
            .glassCard()
            
            Button(action: onRestart) {
                Text("Review Again")
            }
            .buttonStyle(ModernButtonStyle(color: .primaryAccent))
            .padding(.horizontal, 20)
        }
        .padding(30)
    }
}

// MARK: - Empty State View
struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "tray")
                .font(.system(size: 60))
                .foregroundStyle(Color.secondaryAccent.opacity(0.3))
            
            Text("No Cards Due")
                .font(.mmHeadingMedium)
                .fontWeight(.bold)
                .foregroundStyle(.primary)
            
            Text("Great job! You're all caught up.\nCheck back later for more reviews.")
                .font(.mmBodyMedium)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(30)
    }
}

// MARK: - Stat Row
struct StatRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.mmBodyMedium)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.mmBodyMedium)
                .fontWeight(.semibold)
                .foregroundStyle(Color.primaryAccent)
        }
    }
}

// MARK: - Filter Sheet View
struct FilterSheetView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Binding var selectedDeckFilter: UUID?
    @Binding var selectedContextFilter: ContextCategory?
    let onApply: () -> Void
    
    @FetchRequest(
        entity: DeckEntity.entity(),
        sortDescriptors: [NSSortDescriptor(keyPath: \DeckEntity.name, ascending: true)]
    ) private var decks: FetchedResults<DeckEntity>
    
    var selectedDeckName: String {
        if let selectedDeckFilter = selectedDeckFilter,
           let deck = decks.first(where: { $0.id == selectedDeckFilter }) {
            return deck.name ?? "Unnamed Deck"
        }
        return "All Decks"
    }
    
    var selectedContextName: String {
        selectedContextFilter?.hashtag ?? "All Contexts"
    }
    
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 24) {
                // Deck Filter Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("Deck")
                        .font(.mmBodySmall)
                        .fontWeight(.semibold)
                        .foregroundStyle(.secondary)
                    
                    Menu {
                        Button(action: { selectedDeckFilter = nil }) {
                            HStack {
                                Text("All Decks")
                                if selectedDeckFilter == nil {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                        
                        ForEach(decks, id: \.id) { deck in
                            Button(action: { selectedDeckFilter = deck.id }) {
                                HStack {
                                    Text(deck.name ?? "Unnamed Deck")
                                    if selectedDeckFilter == deck.id {
                                        Image(systemName: "checkmark")
                                    }
                                }
                            }
                        }
                    } label: {
                        HStack {
                            Text(selectedDeckName)
                                .foregroundStyle(.primary)
                            
                            Spacer()
                            
                            Image(systemName: "chevron.down")
                                .font(.system(size: 14))
                                .foregroundStyle(Color.secondaryAccent)
                        }
                        .padding(14)
                        .background(Color.white)
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.primaryAccent.opacity(0.3), lineWidth: 1)
                        )
                    }
                }
                
                Divider()
                
                // Context Filter Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("Context")
                        .font(.mmBodySmall)
                        .fontWeight(.semibold)
                        .foregroundStyle(.secondary)
                    
                    Menu {
                        Button(action: { selectedContextFilter = nil }) {
                            HStack {
                                Text("All Contexts")
                                if selectedContextFilter == nil {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                        
                        ForEach(ContextCategory.allCases) { category in
                            Button(action: { selectedContextFilter = category }) {
                                HStack {
                                    Text(category.hashtag)
                                    if selectedContextFilter == category {
                                        Image(systemName: "checkmark")
                                    }
                                }
                            }
                        }
                    } label: {
                        HStack {
                            Text(selectedContextName)
                                .foregroundStyle(.primary)
                            
                            Spacer()
                            
                            Image(systemName: "chevron.down")
                                .font(.system(size: 14))
                                .foregroundStyle(Color.secondaryAccent)
                        }
                        .padding(14)
                        .background(Color.white)
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.primaryAccent.opacity(0.3), lineWidth: 1)
                        )
                    }
                }
                
                Spacer()
            }
            .padding(20)
            .background(Color.neutralLight)
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Apply") {
                        onApply()
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(Color.primaryAccent)
                }
                
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Clear") {
                        selectedDeckFilter = nil
                        selectedContextFilter = nil
                    }
                    .foregroundStyle(.secondary)
                }
            }
        }
    }
}

#Preview {
    StudyView(context: PersistenceController.preview.container.viewContext)
}
