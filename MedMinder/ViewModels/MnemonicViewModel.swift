//
//  MnemonicViewModel.swift
//  MedMinder
//
//  Created by Travis Park on 2025-10-21.
//

import Foundation
import Combine
import CoreData

@MainActor
class MnemonicViewModel: ObservableObject {
    
    @Published var mnemonics: [Mnemonic] = []
    private let viewContext: NSManagedObjectContext
    
    init(context: NSManagedObjectContext) {
        self.viewContext = context
        fetchMnemonics()
    }
    
    func fetchMnemonics() {
        let request = NSFetchRequest<MnemonicEntity>(entityName: "MnemonicEntity")
        request.sortDescriptors = [NSSortDescriptor(keyPath: \MnemonicEntity.createdDate, ascending: false)]
        
        do {
            let entities = try viewContext.fetch(request)
            mnemonics = entities.map { Mnemonic(from: $0) }
        } catch {
            print("Error fetching mnemonics: \(error)")
        }
    }
    
    func saveMnemonic(
        topic: String,
        mnemonic: String,
        explanation: String,
        context: ContextCategory,
        deckID: UUID?
    ) {
        let entity = MnemonicEntity(context: viewContext)
        let newMnemonic = Mnemonic(
            topic: topic,
            mnemonic: mnemonic,
            explanation: explanation,
            context: context,
            deckID: deckID
        )
        newMnemonic.update(entity: entity)
        
        // Update deck's mnemonic count
        if let deckID = deckID {
            updateDeckCount(deckID: deckID, increment: true)
        }
        
        saveContext()
        fetchMnemonics()
    }
    
    func updateMnemonic(_ mnemonic: Mnemonic) {
        let request = NSFetchRequest<MnemonicEntity>(entityName: "MnemonicEntity")
        request.predicate = NSPredicate(format: "id == %@", mnemonic.id as CVarArg)
        
        do {
            let entities = try viewContext.fetch(request)
            if let entity = entities.first {
                mnemonic.update(entity: entity)
                saveContext()
                fetchMnemonics()
            }
        } catch {
            print("Error updating mnemonic: \(error)")
        }
    }
    
    func deleteMnemonic(_ mnemonic: Mnemonic) {
        let request = NSFetchRequest<MnemonicEntity>(entityName: "MnemonicEntity")
        request.predicate = NSPredicate(format: "id == %@", mnemonic.id as CVarArg)
        
        do {
            let entities = try viewContext.fetch(request)
            if let entity = entities.first {
                // Update deck count before deleting
                if let deckID = mnemonic.deckID {
                    updateDeckCount(deckID: deckID, increment: false)
                }
                viewContext.delete(entity)
                saveContext()
                fetchMnemonics()
            }
        } catch {
            print("Error deleting mnemonic: \(error)")
        }
    }
    
    func getMnemonicsForDeck(_ deckID: UUID) -> [Mnemonic] {
        return mnemonics.filter { $0.deckID == deckID }
    }
    
    func updateMnemonicDeck(mnemonicID: UUID, deckID: UUID) {
        let request = NSFetchRequest<MnemonicEntity>(entityName: "MnemonicEntity")
        request.predicate = NSPredicate(format: "id == %@", mnemonicID as CVarArg)
        
        do {
            let entities = try viewContext.fetch(request)
            if let entity = entities.first {
                // Update deck count for old deck (decrement)
                if let oldDeckID = entity.deckID {
                    updateDeckCount(deckID: oldDeckID, increment: false)
                }
                
                // Update deck count for new deck (increment)
                updateDeckCount(deckID: deckID, increment: true)
                
                // Update the mnemonic's deck
                entity.deckID = deckID
                saveContext()
                fetchMnemonics()
            }
        } catch {
            print("Error updating mnemonic deck: \(error)")
        }
    }
    
    func removeMnemonicFromDeck(mnemonicID: UUID) {
        let request = NSFetchRequest<MnemonicEntity>(entityName: "MnemonicEntity")
        request.predicate = NSPredicate(format: "id == %@", mnemonicID as CVarArg)
        
        do {
            let entities = try viewContext.fetch(request)
            if let entity = entities.first {
                // Update deck count (decrement)
                if let deckID = entity.deckID {
                    updateDeckCount(deckID: deckID, increment: false)
                }
                
                // Remove the mnemonic's deck association
                entity.deckID = nil
                saveContext()
                fetchMnemonics()
            }
        } catch {
            print("Error removing mnemonic from deck: \(error)")
        }
    }
    
    func updateAfterReview(mnemonic: Mnemonic, rating: SRSRating) {
        let result = SRSLogic.calculateNextReview(mnemonic: mnemonic, rating: rating)
        
        var updatedMnemonic = mnemonic
        updatedMnemonic.nextReviewDate = result.nextReviewDate
        updatedMnemonic.interval = result.interval
        updatedMnemonic.easeFactor = result.easeFactor
        updatedMnemonic.repetitions = result.repetitions
        
        updateMnemonic(updatedMnemonic)
    }
    
    private func updateDeckCount(deckID: UUID, increment: Bool) {
        let request = NSFetchRequest<DeckEntity>(entityName: "DeckEntity")
        request.predicate = NSPredicate(format: "id == %@", deckID as CVarArg)
        
        do {
            let entities = try viewContext.fetch(request)
            if let entity = entities.first {
                if increment {
                    entity.mnemonicCount += 1
                } else {
                    entity.mnemonicCount = max(0, entity.mnemonicCount - 1)
                }
            }
        } catch {
            print("Error updating deck count: \(error)")
        }
    }
    
    private func saveContext() {
        if viewContext.hasChanges {
            do {
                try viewContext.save()
            } catch {
                print("Error saving context: \(error)")
            }
        }
    }
}

