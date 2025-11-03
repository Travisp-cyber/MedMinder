//
//  ReviewSessionViewModel.swift
//  MedMinder
//
//  Created by Travis Park on 2025-10-21.
//

import Foundation
import Combine

@MainActor
class ReviewSessionViewModel: ObservableObject {
    
    @Published var dueCards: [Mnemonic] = []
    @Published var currentCardIndex = 0
    @Published var isSessionComplete = false
    @Published var stats = ReviewStats()
    
    private let mnemonicViewModel: MnemonicViewModel
    private let storageKey = "reviewStats"
    
    init(mnemonicViewModel: MnemonicViewModel) {
        self.mnemonicViewModel = mnemonicViewModel
        loadStats()
        loadDueCards()
    }
    
    func loadDueCards() {
        let allMnemonics = mnemonicViewModel.mnemonics
        dueCards = SRSLogic.filterDueMnemonics(allMnemonics)
        currentCardIndex = 0
        isSessionComplete = dueCards.isEmpty
    }
    
    func applyFilters(deckID: UUID?, context: ContextCategory?) {
        let allMnemonics = mnemonicViewModel.mnemonics
        var filtered = SRSLogic.filterDueMnemonics(allMnemonics)
        
        // Apply deck filter
        if let deckID = deckID {
            filtered = filtered.filter { $0.deckID == deckID }
        }
        
        // Apply context filter
        if let context = context {
            filtered = filtered.filter { $0.context == context }
        }
        
        dueCards = filtered
        currentCardIndex = 0
        isSessionComplete = dueCards.isEmpty
    }
    
    var currentCard: Mnemonic? {
        guard !dueCards.isEmpty, currentCardIndex < dueCards.count else {
            return nil
        }
        return dueCards[currentCardIndex]
    }
    
    var progress: Double {
        guard !dueCards.isEmpty else { return 1.0 }
        return Double(currentCardIndex) / Double(dueCards.count)
    }
    
    var cardsRemaining: Int {
        return max(0, dueCards.count - currentCardIndex)
    }
    
    func rateCard(rating: SRSRating) {
        guard let card = currentCard else { return }
        
        // Update the mnemonic with new SRS data
        mnemonicViewModel.updateAfterReview(mnemonic: card, rating: rating)
        
        // Update stats
        stats.recordReview()
        saveStats()
        
        // Move to next card
        currentCardIndex += 1
        
        // Check if session is complete
        if currentCardIndex >= dueCards.count {
            isSessionComplete = true
        }
    }
    
    func resetSession() {
        loadDueCards()
        isSessionComplete = false
    }
    
    private func loadStats() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode(ReviewStats.self, from: data) {
            stats = decoded
            stats.checkDailyReset()
        }
    }
    
    private func saveStats() {
        if let encoded = try? JSONEncoder().encode(stats) {
            UserDefaults.standard.set(encoded, forKey: storageKey)
        }
    }
}

