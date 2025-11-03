//
//  StatsView.swift
//  MedMinder
//
//  Created by Travis Park on 2025-10-21.
//

import SwiftUI

struct StatsView: View {
    @State private var stats = ReviewStats()
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.neutralLight
                    .ignoresSafeArea()
                
            ScrollView {
                VStack(spacing: 24) {
                    // Current Streak - Hero Card
                    HStack(spacing: 16) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 48))
                            .foregroundStyle(Color.primaryAccent.gradient)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("\(stats.currentStreak)")
                                .font(.system(size: 42, weight: .bold, design: .rounded))
                                .foregroundStyle(.primary)
                            Text("Day Streak")
                                .font(.mmBodyMedium)
                                .foregroundStyle(.secondary)
                        }
                        
                        Spacer()
                    }
                    .glassCard(padding: 24)
                    
                    // Stats Grid
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        StatCard(
                            title: "Reviewed Today",
                            value: "\(stats.cardsReviewedToday)",
                            icon: "checkmark.circle.fill",
                            color: .green
                        )
                        
                        StatCard(
                            title: "Total Reviews",
                            value: "\(stats.totalCardsReviewed)",
                            icon: "arrow.clockwise.circle.fill",
                            color: .blue
                        )
                        
                        StatCard(
                            title: "Longest Streak",
                            value: "\(stats.longestStreak) days",
                            icon: "star.fill",
                            color: .yellow
                        )
                        
                        StatCard(
                            title: "Last Review",
                            value: lastReviewText,
                            icon: "clock.fill",
                            color: .purple
                        )
                    }
                    
                    // Motivational Section
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Keep It Up!")
                                .font(.mmHeadingSmall)
                                .foregroundStyle(.primary)
                            Text("💪")
                                .font(.system(size: 24))
                        }
                        
                        Text(motivationalMessage)
                            .font(.mmBodyMedium)
                            .foregroundStyle(.secondary)
                            .lineSpacing(3)
                    }
                    .glassCard()
                    
                    // Tips Section
                    VStack(alignment: .leading, spacing: 14) {
                        Label("Study Tips", systemImage: "lightbulb.fill")
                            .font(.mmHeadingSmall)
                            .foregroundStyle(Color.primaryAccent)
                        
                        VStack(alignment: .leading, spacing: 10) {
                            TipRow(tip: "Review daily to maintain your streak")
                            TipRow(tip: "Use 'Again' for cards you forgot completely")
                            TipRow(tip: "Focus on understanding, not just memorizing")
                            TipRow(tip: "Create mnemonics that work for you")
                        }
                    }
                    .glassCard()
                }
                .padding(20)
            }
            }
            .navigationTitle("Statistics")
            .navigationBarTitleDisplayMode(.large)
            .onAppear(perform: loadStats)
        }
    }
    
    private var lastReviewText: String {
        guard let lastDate = stats.lastReviewDate else {
            return "Never"
        }
        
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        return formatter.localizedString(for: lastDate, relativeTo: Date())
    }
    
    private var motivationalMessage: String {
        let streak = stats.currentStreak
        
        switch streak {
        case 0:
            return "Start your review streak today! Consistency is key to medical mastery."
        case 1:
            return "Great start! Keep going to build your streak."
        case 2...6:
            return "You're building momentum! \(7 - streak) more days to reach a week."
        case 7...29:
            return "Excellent consistency! You're developing a strong study habit."
        case 30...99:
            return "Outstanding dedication! You're on your way to mastery."
        default:
            return "Legendary streak! You're a medical mnemonic master! 🏆"
        }
    }
    
    private func loadStats() {
        if let data = UserDefaults.standard.data(forKey: "reviewStats"),
           let decoded = try? JSONDecoder().decode(ReviewStats.self, from: data) {
            stats = decoded
            stats.checkDailyReset()
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 28))
                .foregroundStyle(color)
            
            Text(value)
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .foregroundStyle(.primary)
            
            Text(title)
                .font(.mmCaption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .glassCard(padding: 18)
    }
}

struct TipRow: View {
    let tip: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(Color.primaryAccent)
                .font(.system(size: 14))
            
            Text(tip)
                .font(.mmBodySmall)
                .foregroundStyle(.secondary)
                .lineSpacing(2)
        }
    }
}

#Preview {
    StatsView()
}

