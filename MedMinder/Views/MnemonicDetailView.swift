//
//  MnemonicDetailView.swift
//  MedMinder
//
//  Created by AI Assistant
//

import SwiftUI

struct MnemonicDetailView: View {
    let mnemonic: Mnemonic
    
    var body: some View {
        ZStack {
            Color.neutralLight
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Topic Header
                    VStack(spacing: 12) {
                        Text(mnemonic.topic)
                            .font(.mmHeadingLarge)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)
                            .multilineTextAlignment(.center)
                        
                        Text(mnemonic.context.hashtag)
                            .font(.mmBodyMedium)
                            .fontWeight(.medium)
                            .foregroundStyle(Color.primaryAccent)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.primaryAccent.opacity(0.1))
                            .clipShape(Capsule())
                    }
                    .padding(.top, 20)
                    
                    // Mnemonic Card
                    VStack(alignment: .leading, spacing: 16) {
                        Label("Mnemonic", systemImage: "brain.head.profile")
                            .font(.mmBodyMedium)
                            .fontWeight(.semibold)
                            .foregroundStyle(Color.primaryAccent)
                        
                        Text(mnemonic.mnemonic)
                            .font(.mmHeadingSmall)
                            .fontWeight(.semibold)
                            .foregroundStyle(.primary)
                            .multilineTextAlignment(.leading)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(20)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .shadow(color: Color.primaryAccent.opacity(0.1), radius: 12, x: 0, y: 4)
                    
                    // Explanation Card
                    VStack(alignment: .leading, spacing: 16) {
                        Label("Explanation", systemImage: "text.bubble")
                            .font(.mmBodyMedium)
                            .fontWeight(.semibold)
                            .foregroundStyle(Color.secondaryAccent)
                        
                        Text(mnemonic.explanation)
                            .font(.mmBodyMedium)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.leading)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(20)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .shadow(color: Color.secondaryAccent.opacity(0.1), radius: 12, x: 0, y: 4)
                    
                    // Study Progress
                    VStack(alignment: .leading, spacing: 16) {
                        Label("Study Progress", systemImage: "chart.line.uptrend.xyaxis")
                            .font(.mmBodyMedium)
                            .fontWeight(.semibold)
                            .foregroundStyle(Color(hex: "2ECC71"))
                        
                        HStack(spacing: 20) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Reviews")
                                    .font(.mmCaption)
                                    .foregroundStyle(.secondary)
                                
                                Text("\(mnemonic.repetitions)")
                                    .font(.system(size: 24, weight: .bold, design: .rounded))
                                    .foregroundStyle(.primary)
                            }
                            
                            Divider()
                                .frame(height: 40)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Interval")
                                    .font(.mmCaption)
                                    .foregroundStyle(.secondary)
                                
                                Text("\(mnemonic.interval) days")
                                    .font(.system(size: 24, weight: .bold, design: .rounded))
                                    .foregroundStyle(.primary)
                            }
                            
                            Divider()
                                .frame(height: 40)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Next Review")
                                    .font(.mmCaption)
                                    .foregroundStyle(.secondary)
                                
                                Text(formatDate(mnemonic.nextReviewDate))
                                    .font(.mmBodyMedium)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(.primary)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(20)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .shadow(color: Color(hex: "2ECC71").opacity(0.1), radius: 12, x: 0, y: 4)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func formatDate(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "Today"
        } else if calendar.isDateInTomorrow(date) {
            return "Tomorrow"
        } else if let daysUntil = calendar.dateComponents([.day], from: Date(), to: date).day {
            if daysUntil < 0 {
                return "Overdue"
            } else if daysUntil < 7 {
                return "In \(daysUntil) days"
            } else {
                let formatter = DateFormatter()
                formatter.dateStyle = .medium
                return formatter.string(from: date)
            }
        }
        return ""
    }
}

#Preview {
    NavigationStack {
        MnemonicDetailView(
            mnemonic: Mnemonic(
                topic: "Myocardial Infarction",
                mnemonic: "MONA",
                explanation: "M - Morphine, O - Oxygen, N - Nitroglycerin, A - Aspirin",
                context: .treatment
            )
        )
    }
}


