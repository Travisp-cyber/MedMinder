//
//  SRSLogic.swift
//  MedMinder
//
//  Created by Travis Park on 2025-10-21.
//

import Foundation

enum SRSRating {
    case again    // Forgot
    case hard     // Difficult
    case good     // Correct
    case easy     // Very easy
}

struct SRSLogic {
    
    // SM-2 Algorithm implementation
    static func calculateNextReview(
        mnemonic: Mnemonic,
        rating: SRSRating
    ) -> (nextReviewDate: Date, interval: Int, easeFactor: Double, repetitions: Int) {
        
        var newEaseFactor = mnemonic.easeFactor
        var newInterval = mnemonic.interval
        var newRepetitions = mnemonic.repetitions
        
        switch rating {
        case .again:
            // Reset the card - review again in 1 minute (for same session) or 1 day
            newRepetitions = 0
            newInterval = 0
            newEaseFactor = max(1.3, mnemonic.easeFactor - 0.2)
            
        case .hard:
            // Increase interval slightly, decrease ease factor
            newEaseFactor = max(1.3, mnemonic.easeFactor - 0.15)
            
            if newRepetitions == 0 {
                newInterval = 1
                newRepetitions = 1
            } else if newRepetitions == 1 {
                newInterval = 4
                newRepetitions = 2
            } else {
                newInterval = Int(Double(mnemonic.interval) * 1.2)
                newRepetitions += 1
            }
            
        case .good:
            // Standard SM-2 progression
            if newRepetitions == 0 {
                newInterval = 1
                newRepetitions = 1
            } else if newRepetitions == 1 {
                newInterval = 6
                newRepetitions = 2
            } else {
                newInterval = Int(Double(mnemonic.interval) * newEaseFactor)
                newRepetitions += 1
            }
            
        case .easy:
            // Longer interval, increase ease factor
            newEaseFactor = min(2.5, mnemonic.easeFactor + 0.15)
            
            if newRepetitions == 0 {
                newInterval = 4
                newRepetitions = 1
            } else if newRepetitions == 1 {
                newInterval = 10
                newRepetitions = 2
            } else {
                newInterval = Int(Double(mnemonic.interval) * newEaseFactor * 1.3)
                newRepetitions += 1
            }
        }
        
        // Calculate next review date
        let nextReviewDate: Date
        if newInterval == 0 {
            // For "Again", review in 10 minutes (or 1 day if not in active session)
            nextReviewDate = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
        } else {
            nextReviewDate = Calendar.current.date(byAdding: .day, value: newInterval, to: Date()) ?? Date()
        }
        
        return (nextReviewDate, newInterval, newEaseFactor, newRepetitions)
    }
    
    // Check if a mnemonic is due for review
    static func isDue(_ mnemonic: Mnemonic) -> Bool {
        return mnemonic.nextReviewDate <= Date()
    }
    
    // Get all due mnemonics from a list
    static func filterDueMnemonics(_ mnemonics: [Mnemonic]) -> [Mnemonic] {
        return mnemonics.filter { isDue($0) }
    }
}

