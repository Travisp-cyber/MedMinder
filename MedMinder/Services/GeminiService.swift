//
//  GeminiService.swift
//  MedMinder
//
//  Created by Travis Park on 2025-10-21.
//

import Foundation

enum GeminiError: Error, LocalizedError {
    case noAPIKey
    case invalidResponse
    case networkError(Error)
    case decodingError(Error)
    
    var errorDescription: String? {
        switch self {
        case .noAPIKey:
            return "API key not found. Please set GEMINI_API_KEY environment variable."
        case .invalidResponse:
            return "Invalid response from API"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .decodingError(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        }
    }
}

struct GeminiService {
    
    private static let baseURL = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent"
    
    // Generate mnemonics using Gemini API
    static func generateMnemonics(
        topic: String,
        context: String,
        retryCount: Int = 0
    ) async throws -> [GeminiMnemonicResponse] {
        
        // Get API key from environment
        guard let apiKey = ProcessInfo.processInfo.environment["GEMINI_API_KEY"],
              !apiKey.isEmpty else {
            throw GeminiError.noAPIKey
        }
        
        // Construct URL with API key
        guard let url = URL(string: "\(baseURL)?key=\(apiKey)") else {
            throw GeminiError.invalidResponse
        }
        
        // Create the prompt - simplified to reduce token usage
        let contextToUse = context.isEmpty ? "terminology" : context
        let prompt = """
        Create a SHORT medical mnemonic (acronym style) for the \(contextToUse) of: "\(topic)".
        
        Be concise. Return ONLY this exact JSON format with no extra text:
        [{"mnemonic": "YOUR_ACRONYM", "explanation": "Brief explanation"}]
        """
        
        // Create request body according to Gemini API format
        let requestBody: [String: Any] = [
            "contents": [
                [
                    "parts": [
                        ["text": prompt]
                    ]
                ]
            ],
            "generationConfig": [
                "temperature": 0.7,
                "maxOutputTokens": 3000,
                "topK": 40,
                "topP": 0.95,
                "responseModalities": ["TEXT"]
            ]
        ]
        
        // Create URLRequest
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        do {
            // Make the API call
            let (data, response) = try await URLSession.shared.data(for: request)
            
            // Check response
            guard let httpResponse = response as? HTTPURLResponse else {
                print("Invalid HTTP response")
                return fallbackMnemonics(topic: topic)
            }
            
            // Debug: Print status code
            print("API Response Status Code: \(httpResponse.statusCode)")
            
            guard (200...299).contains(httpResponse.statusCode) else {
                // Print error response for debugging
                if let errorString = String(data: data, encoding: .utf8) {
                    print("API Error Response: \(errorString)")
                }
                
                // Retry once for 503 (service overloaded) errors
                if httpResponse.statusCode == 503 && retryCount < 1 {
                    print("Service overloaded, retrying after 2 seconds...")
                    try? await Task.sleep(nanoseconds: 2_000_000_000) // 2 seconds
                    return try await generateMnemonics(topic: topic, context: context, retryCount: retryCount + 1)
                }
                
                return fallbackMnemonics(topic: topic)
            }
            
            // Parse Gemini response
            let geminiResponse = try JSONDecoder().decode(GeminiAPIResponse.self, from: data)
            
            // Debug: Print full response structure
            if let jsonString = String(data: data, encoding: .utf8) {
                print("Full API Response: \(jsonString)")
            }
            
            // Check for finish reason issues
            if let candidate = geminiResponse.candidates?.first,
               let finishReason = candidate.finishReason {
                print("Finish reason: \(finishReason)")
                if finishReason == "MAX_TOKENS" {
                    print("ERROR: Model hit MAX_TOKENS limit. The response was cut off.")
                    return fallbackMnemonics(topic: topic)
                }
            }
            
            // Extract text from response
            guard let candidate = geminiResponse.candidates?.first,
                  let parts = candidate.content.parts,
                  let firstPart = parts.first,
                  let text = firstPart.text else {
                print("No text found in API response")
                print("Candidates count: \(geminiResponse.candidates?.count ?? 0)")
                print("Parts count: \(geminiResponse.candidates?.first?.content.parts?.count ?? 0)")
                return fallbackMnemonics(topic: topic)
            }
            
            print("API Response Text: \(text)")
            
            // Parse the JSON array from the text
            let cleanedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
                .replacingOccurrences(of: "```json", with: "")
                .replacingOccurrences(of: "```", with: "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            
            guard let jsonData = cleanedText.data(using: .utf8) else {
                print("Failed to convert cleaned text to data")
                return fallbackMnemonics(topic: topic)
            }
            
            let mnemonics = try JSONDecoder().decode([GeminiMnemonicResponse].self, from: jsonData)
            return mnemonics.isEmpty ? fallbackMnemonics(topic: topic) : mnemonics
            
        } catch let error as DecodingError {
            print("Decoding error: \(error)")
            return fallbackMnemonics(topic: topic)
        } catch {
            print("General error: \(error.localizedDescription)")
            return fallbackMnemonics(topic: topic)
        }
    }
    
    // Fallback mnemonics if API call fails
    private static func fallbackMnemonics(topic: String) -> [GeminiMnemonicResponse] {
        return [
            GeminiMnemonicResponse(
                mnemonic: "Study \(topic) carefully",
                explanation: "This is a placeholder mnemonic. Please check your internet connection and API key, then try again."
            )
        ]
    }
}

// Gemini API response structures
struct GeminiAPIResponse: Codable {
    let candidates: [Candidate]?
}

struct Candidate: Codable {
    let content: Content
    let finishReason: String?
    let index: Int?
    let safetyRatings: [SafetyRating]?
}

struct Content: Codable {
    let parts: [Part]?
    let role: String?
}

struct Part: Codable {
    let text: String?
}

struct SafetyRating: Codable {
    let category: String?
    let probability: String?
}

