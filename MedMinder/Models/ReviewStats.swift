//
//  ReviewStats.swift
//  MedMinder
//
//  Created by Travis Park on 2025-10-21.
//

import Foundation

struct ReviewStats: Codable {
    var cardsReviewedToday: Int
    var currentStreak: Int
    var longestStreak: Int
    var lastReviewDate: Date?
    var totalCardsReviewed: Int
    
    init(cardsReviewedToday: Int = 0,
         currentStreak: Int = 0,
         longestStreak: Int = 0,
         lastReviewDate: Date? = nil,
         totalCardsReviewed: Int = 0) {
        self.cardsReviewedToday = cardsReviewedToday
        self.currentStreak = currentStreak
        self.longestStreak = longestStreak
        self.lastReviewDate = lastReviewDate
        self.totalCardsReviewed = totalCardsReviewed
    }
    
    // Update stats after reviewing a card
    mutating func recordReview() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        if let lastDate = lastReviewDate {
            let lastReviewDay = calendar.startOfDay(for: lastDate)
            
            if calendar.isDateInToday(lastDate) {
                // Same day, just increment today's count
                cardsReviewedToday += 1
            } else if calendar.dateComponents([.day], from: lastReviewDay, to: today).day == 1 {
                // Consecutive day
                cardsReviewedToday = 1
                currentStreak += 1
                longestStreak = max(longestStreak, currentStreak)
            } else {
                // Streak broken
                cardsReviewedToday = 1
                currentStreak = 1
            }
        } else {
            // First review ever
            cardsReviewedToday = 1
            currentStreak = 1
            longestStreak = 1
        }
        
        lastReviewDate = Date()
        totalCardsReviewed += 1
    }
    
    // Check if stats need daily reset
    mutating func checkDailyReset() {
        guard let lastDate = lastReviewDate else { return }
        
        let calendar = Calendar.current
        if !calendar.isDateInToday(lastDate) {
            cardsReviewedToday = 0
        }
    }
}

