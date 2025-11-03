//
//  TagFilterBar.swift
//  MedMinder
//
//  Created by AI Assistant
//

import SwiftUI

struct TagFilterBar: View {
    @Binding var selectedTag: ContextCategory?
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                // All Tags chip
                TagChip(
                    title: "All",
                    isSelected: selectedTag == nil,
                    action: { selectedTag = nil }
                )
                
                // Context category chips
                ForEach(ContextCategory.allCases) { category in
                    TagChip(
                        title: category.hashtag,
                        isSelected: selectedTag == category,
                        action: { selectedTag = category }
                    )
                }
            }
            .padding(.horizontal, 2)
        }
    }
}

struct TagChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.mmBodySmall)
                .fontWeight(.medium)
                .foregroundStyle(isSelected ? .white : Color.secondaryAccent)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(isSelected ? Color.primaryAccent : Color.white)
                )
                .overlay(
                    Capsule()
                        .stroke(isSelected ? Color.clear : Color.gray.opacity(0.3), lineWidth: 1)
                )
        }
        .animation(.spring(response: 0.3), value: isSelected)
    }
}

#Preview {
    @Previewable @State var selectedTag: ContextCategory? = nil
    
    VStack(spacing: 20) {
        TagFilterBar(selectedTag: $selectedTag)
        
        Text(selectedTag?.hashtag ?? "All")
            .font(.title)
    }
    .padding()
}


