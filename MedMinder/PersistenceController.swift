//
//  PersistenceController.swift
//  MedMinder
//
//  Created by Travis Park on 2025-10-21.
//

import CoreData
import Combine

class PersistenceController: ObservableObject {
    static let shared = PersistenceController()
    
    @Published var isLoaded = false
    
    static var preview: PersistenceController = {
        let controller = PersistenceController(inMemory: true)
        
        // Wait for the container to load for previews
        let semaphore = DispatchSemaphore(value: 0)
        controller.loadStore {
            semaphore.signal()
        }
        semaphore.wait()
        
        let viewContext = controller.container.viewContext
        
        // Create sample data for previews
        let sampleDeck = DeckEntity(context: viewContext)
        sampleDeck.id = UUID()
        sampleDeck.name = "Cardiology"
        sampleDeck.createdDate = Date()
        sampleDeck.mnemonicCount = 2
        
        let sampleMnemonic1 = MnemonicEntity(context: viewContext)
        sampleMnemonic1.id = UUID()
        sampleMnemonic1.topic = "Cranial Nerves"
        sampleMnemonic1.mnemonic = "On Old Olympus's Towering Top A Finn And German Viewed Some Hops"
        sampleMnemonic1.explanation = "O-Olfactory, O-Optic, O-Oculomotor, T-Trochlear, T-Trigeminal, A-Abducens, F-Facial, A-Auditory, G-Glossopharyngeal, V-Vagus, S-Spinal Accessory, H-Hypoglossal"
        sampleMnemonic1.style = ContextCategory.definition.rawValue
        sampleMnemonic1.easeFactor = 2.5
        sampleMnemonic1.interval = 1
        sampleMnemonic1.repetitions = 0
        sampleMnemonic1.nextReviewDate = Date()
        sampleMnemonic1.createdDate = Date()
        sampleMnemonic1.deckID = sampleDeck.id
        sampleMnemonic1.deck = sampleDeck
        
        let sampleMnemonic2 = MnemonicEntity(context: viewContext)
        sampleMnemonic2.id = UUID()
        sampleMnemonic2.topic = "ECG Changes in MI"
        sampleMnemonic2.mnemonic = "Hyper-acute T waves → ST Elevation → Q waves → T inversion"
        sampleMnemonic2.explanation = "Evolution of ECG changes in myocardial infarction over time"
        sampleMnemonic2.style = ContextCategory.symptoms.rawValue
        sampleMnemonic2.easeFactor = 2.5
        sampleMnemonic2.interval = 0
        sampleMnemonic2.repetitions = 0
        sampleMnemonic2.nextReviewDate = Date()
        sampleMnemonic2.createdDate = Date()
        sampleMnemonic2.deckID = sampleDeck.id
        sampleMnemonic2.deck = sampleDeck
        
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            print("Preview save error: \(nsError), \(nsError.userInfo)")
        }
        
        return controller
    }()
    
    let container: NSPersistentContainer
    
    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "MedMinder")
        
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        
        // Enable lightweight migration
        if let description = container.persistentStoreDescriptions.first {
            description.shouldMigrateStoreAutomatically = true
            description.shouldInferMappingModelAutomatically = true
        }
        
        // Don't load stores in init - let the app do it asynchronously
    }
    
    func loadStore(completion: @escaping () -> Void = {}) {
        container.loadPersistentStores { [weak self] description, error in
            if let error = error {
                print("Core Data failed to load: \(error.localizedDescription)")
                // Don't fatal error - just print and mark as loaded
            }
            
            DispatchQueue.main.async {
                self?.container.viewContext.automaticallyMergesChangesFromParent = true
                self?.isLoaded = true
                completion()
            }
        }
    }
}

