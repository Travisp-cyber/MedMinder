//
//  DeckViewModel.swift
//  MedMinder
//
//  Created by Travis Park on 2025-10-21.
//

import Foundation
import Combine
import CoreData

@MainActor
class DeckViewModel: ObservableObject {
    
    @Published var decks: [Deck] = []
    private let viewContext: NSManagedObjectContext
    
    init(context: NSManagedObjectContext) {
        self.viewContext = context
        fetchDecks()
    }
    
    func fetchDecks() {
        let request = NSFetchRequest<DeckEntity>(entityName: "DeckEntity")
        request.sortDescriptors = [NSSortDescriptor(keyPath: \DeckEntity.createdDate, ascending: false)]
        
        do {
            let entities = try viewContext.fetch(request)
            decks = entities.map { Deck(from: $0) }
        } catch {
            print("Error fetching decks: \(error)")
        }
    }
    
    func createDeck(name: String, colorHex: String = "") {
        let entity = DeckEntity(context: viewContext)
        let deck = Deck(name: name, colorHex: colorHex)
        deck.update(entity: entity)
        
        saveContext()
        fetchDecks()
    }
    
    func deleteDeck(_ deck: Deck) {
        let request = NSFetchRequest<DeckEntity>(entityName: "DeckEntity")
        request.predicate = NSPredicate(format: "id == %@", deck.id as CVarArg)
        
        do {
            let entities = try viewContext.fetch(request)
            entities.forEach { viewContext.delete($0) }
            saveContext()
            fetchDecks()
        } catch {
            print("Error deleting deck: \(error)")
        }
    }
    
    func updateDeck(_ deck: Deck) {
        let request = NSFetchRequest<DeckEntity>(entityName: "DeckEntity")
        request.predicate = NSPredicate(format: "id == %@", deck.id as CVarArg)
        
        do {
            let entities = try viewContext.fetch(request)
            if let entity = entities.first {
                deck.update(entity: entity)
                saveContext()
                fetchDecks()
            }
        } catch {
            print("Error updating deck: \(error)")
        }
    }

    func toggleFavorite(deck: Deck) {
        let request = NSFetchRequest<DeckEntity>(entityName: "DeckEntity")
        request.predicate = NSPredicate(format: "id == %@", deck.id as CVarArg)
        
        do {
            let entities = try viewContext.fetch(request)
            if let entity = entities.first {
                entity.isFavorite.toggle()
                try viewContext.save()
                fetchDecks()
            }
        } catch {
            print("Error toggling favorite: \(error)")
        }
    }
    
    func getDeckByID(_ id: UUID) -> Deck? {
        return decks.first { $0.id == id }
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

