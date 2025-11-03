//
//  Mnemonic.swift
//  MedMinder
//
//  Created by Travis Park on 2025-10-21.
//

import Foundation

enum MnemonicStyle: String, CaseIterable, Codable {
    case acronym = "Acronym"
    case storyBased = "Story-based"
    case rhyme = "Rhyme"
    case visualImagery = "Visual imagery"
}

enum ContextCategory: String, CaseIterable, Codable, Identifiable {
    case definition = "Definition"
    case symptoms = "Symptoms"
    case causes = "Causes"
    case treatment = "Treatment"
    case sideEffects = "Side Effects"
    
    var id: String { rawValue }
    
    var hashtag: String {
        "#\(rawValue.lowercased().replacingOccurrences(of: " ", with: ""))"
    }
}

struct Mnemonic: Identifiable, Codable {
    let id: UUID
    var topic: String
    var mnemonic: String
    var explanation: String
    var context: ContextCategory
    var deckID: UUID?
    
    // SRS properties
    var easeFactor: Double
    var interval: Int // in days
    var repetitions: Int
    var nextReviewDate: Date
    var createdDate: Date
    
    init(id: UUID = UUID(),
         topic: String,
         mnemonic: String,
         explanation: String,
         context: ContextCategory,
         deckID: UUID? = nil,
         easeFactor: Double = 2.5,
         interval: Int = 0,
         repetitions: Int = 0,
         nextReviewDate: Date = Date(),
         createdDate: Date = Date()) {
        self.id = id
        self.topic = topic
        self.mnemonic = mnemonic
        self.explanation = explanation
        self.context = context
        self.deckID = deckID
        self.easeFactor = easeFactor
        self.interval = interval
        self.repetitions = repetitions
        self.nextReviewDate = nextReviewDate
        self.createdDate = createdDate
    }
    
    // Convert from Core Data entity
    init(from entity: MnemonicEntity) {
        self.id = entity.id ?? UUID()
        self.topic = entity.topic ?? ""
        self.mnemonic = entity.mnemonic ?? ""
        self.explanation = entity.explanation ?? ""
        self.context = ContextCategory(rawValue: entity.style ?? "") ?? .definition
        self.deckID = entity.deckID
        self.easeFactor = entity.easeFactor
        self.interval = Int(entity.interval)
        self.repetitions = Int(entity.repetitions)
        self.nextReviewDate = entity.nextReviewDate ?? Date()
        self.createdDate = entity.createdDate ?? Date()
    }
    
    // Update Core Data entity
    func update(entity: MnemonicEntity) {
        entity.id = self.id
        entity.topic = self.topic
        entity.mnemonic = self.mnemonic
        entity.explanation = self.explanation
        entity.style = self.context.rawValue
        entity.deckID = self.deckID
        entity.easeFactor = self.easeFactor
        entity.interval = Int32(self.interval)
        entity.repetitions = Int32(self.repetitions)
        entity.nextReviewDate = self.nextReviewDate
        entity.createdDate = self.createdDate
    }
}

// Response structure from Gemini API
struct GeminiMnemonicResponse: Codable {
    let mnemonic: String
    let explanation: String
}

