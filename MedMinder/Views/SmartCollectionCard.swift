//
//  SmartCollectionCard.swift
//  MedMinder
//
//  Created by AI Assistant
//

import SwiftUI

struct SmartCollectionCard: View {
    let title: String
    let count: Int
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundStyle(color)
                
                Spacer()
                
                Text("\(count)")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
            }
            
            Text(title)
                .font(.mmBodyMedium)
                .fontWeight(.medium)
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .frame(width: 160, height: 120)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(color.opacity(0.1))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(color.opacity(0.3), lineWidth: 1)
        )
    }
}

#Preview {
    HStack {
        SmartCollectionCard(
            title: "Due Today",
            count: 5,
            icon: "clock.fill",
            color: .red
        )
        
        SmartCollectionCard(
            title: "Recently Added",
            count: 12,
            icon: "star.fill",
            color: .yellow
        )
    }
    .padding()
}


