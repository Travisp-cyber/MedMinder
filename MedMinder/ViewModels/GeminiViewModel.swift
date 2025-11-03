//
//  GeminiViewModel.swift
//  MedMinder
//
//  Created by Travis Park on 2025-10-21.
//

import Foundation
import Combine

@MainActor
class GeminiViewModel: ObservableObject {
    
    @Published var isGenerating = false
    @Published var generatedMnemonics: [GeminiMnemonicResponse] = []
    @Published var errorMessage: String?
    
    func generateMnemonics(topic: String, context: String) async {
        guard !topic.isEmpty else {
            errorMessage = "Please enter a medical topic"
            return
        }
        
        isGenerating = true
        errorMessage = nil
        generatedMnemonics = []
        
        do {
            let mnemonics = try await GeminiService.generateMnemonics(topic: topic, context: context)
            generatedMnemonics = mnemonics
            
            // Check if we got fallback mnemonics (they contain specific text)
            if let first = mnemonics.first,
               first.explanation.contains("check your internet connection and API key") {
                errorMessage = "⚠️ Using demo mode. To use AI generation, set GEMINI_API_KEY in Xcode scheme environment variables."
            }
        } catch {
            // This should rarely happen now since service returns fallback
            errorMessage = "Unable to connect to AI service. Please check your connection."
            generatedMnemonics = [
                GeminiMnemonicResponse(
                    mnemonic: "Demo Mnemonic for \(topic)",
                    explanation: "Set up your Gemini API key to generate real mnemonics. Check the settings for instructions."
                )
            ]
        }
        
        isGenerating = false
    }
    
    func reset() {
        generatedMnemonics = []
        errorMessage = nil
        isGenerating = false
    }
}

