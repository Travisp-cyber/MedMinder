//
//  Deck.swift
//  MedMinder
//
//  Created by Travis Park on 2025-10-21.
//

import Foundation
import SwiftUI

struct Deck: Identifiable, Codable {
    let id: UUID
    var name: String
    var createdDate: Date
    var mnemonicCount: Int
    var colorHex: String
    var isFavorite: Bool
    
    init(id: UUID = UUID(),
         name: String,
         createdDate: Date = Date(),
         mnemonicCount: Int = 0,
         colorHex: String = "",
         isFavorite: Bool = false) {
        self.id = id
        self.name = name
        self.createdDate = createdDate
        self.mnemonicCount = mnemonicCount
        self.colorHex = colorHex.isEmpty ? Deck.defaultColorForName(name) : colorHex
        self.isFavorite = isFavorite
    }
    
    // Convert from Core Data entity
    init(from entity: DeckEntity) {
        self.id = entity.id ?? UUID()
        self.name = entity.name ?? ""
        self.createdDate = entity.createdDate ?? Date()
        self.mnemonicCount = Int(entity.mnemonicCount)
        self.colorHex = entity.color ?? Deck.defaultColorForName(entity.name ?? "")
        self.isFavorite = entity.isFavorite
    }
    
    // Update Core Data entity
    func update(entity: DeckEntity) {
        entity.id = self.id
        entity.name = self.name
        entity.createdDate = self.createdDate
        entity.mnemonicCount = Int32(self.mnemonicCount)
        entity.color = self.colorHex
        entity.isFavorite = self.isFavorite
    }
    
    // Generate default color based on deck name
    static func defaultColorForName(_ name: String) -> String {
        let colors = [
            "3498DB", // Blue
            "E74C3C", // Red
            "2ECC71", // Green
            "F39C12", // Orange
            "9B59B6", // Purple
            "1ABC9C", // Turquoise
            "E67E22", // Carrot Orange
            "34495E"  // Dark Gray
        ]
        
        let hash = abs(name.hash)
        let index = hash % colors.count
        return colors[index]
    }
    
    var color: Color {
        Color(hex: colorHex)
    }
    
    static let predefinedColors = [
        "3498DB", // Blue
        "E74C3C", // Red
        "2ECC71", // Green
        "F39C12", // Orange
        "9B59B6", // Purple
        "1ABC9C", // Turquoise
        "E67E22", // Carrot Orange
        "34495E", // Dark Gray
        "F1C40F", // Yellow
        "95A5A6"  // Gray
    ]
}

