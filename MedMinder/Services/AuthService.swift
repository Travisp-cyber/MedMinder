//
//  AuthService.swift
//  MedMinder
//
//  Created by AI Assistant
//

import Foundation
import Supabase

enum AuthError: Error, LocalizedError {
    case invalidCredentials
    case profileNotFound
    case unknown(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidCredentials:
            return "Invalid email or password"
        case .profileNotFound:
            return "User profile not found"
        case .unknown(let message):
            return message
        }
    }
}

struct AuthService {
    private static var client: SupabaseClient { SupabaseClientProvider.shared }
    
    // MARK: - Sign Up
    static func signUp(email: String, password: String, displayName: String?) async throws -> UserProfile {
        do {
            // Create the auth user
            let response = try await client.auth.signUp(email: email, password: password)
            
            guard let user = response.user else {
                throw AuthError.unknown("Failed to create user")
            }
            
            // Update profile with display name if provided
            if let displayName = displayName, !displayName.isEmpty {
                try await updateDisplayName(userId: user.id.uuidString, displayName: displayName)
            }
            
            // Fetch and return the profile
            return try await fetchCurrentProfile()
        } catch {
            throw AuthError.unknown(error.localizedDescription)
        }
    }
    
    // MARK: - Sign In
    static func signIn(email: String, password: String) async throws -> UserProfile {
        do {
            _ = try await client.auth.signIn(email: email, password: password)
            return try await fetchCurrentProfile()
        } catch {
            throw AuthError.invalidCredentials
        }
    }
    
    // MARK: - Sign Out
    static func signOut() async throws {
        try await client.auth.signOut()
    }
    
    // MARK: - Password Reset
    static func sendPasswordReset(email: String) async throws {
        try await client.auth.resetPasswordForEmail(email)
    }
    
    // MARK: - Fetch Profile
    static func fetchCurrentProfile() async throws -> UserProfile {
        guard let session = client.auth.currentSession,
              let userId = client.auth.currentUser?.id.uuidString else {
            throw AuthError.invalidCredentials
        }
        
        // Fetch from profiles table
        struct ProfileRow: Decodable {
            let id: String
            let email: String
            let display_name: String?
            let created_at: String?
        }
        
        do {
            let response: ProfileRow = try await client
                .from("profiles")
                .select()
                .eq("id", value: userId)
                .single()
                .execute()
                .value
            
            // Parse created_at date if available
            var createdAt: Date?
            if let dateString = response.created_at {
                let formatter = ISO8601DateFormatter()
                formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
                createdAt = formatter.date(from: dateString)
            }
            
            return UserProfile(
                id: response.id,
                email: response.email,
                displayName: response.display_name,
                createdAt: createdAt
            )
        } catch {
            // If profile doesn't exist in table, return basic info from session
            return UserProfile(
                id: userId,
                email: session.user.email ?? email,
                displayName: nil,
                createdAt: nil
            )
        }
    }
    
    // MARK: - Current Session
    static func currentSession() -> Session? {
        return client.auth.currentSession
    }
    
    // MARK: - Update Display Name
    private static func updateDisplayName(userId: String, displayName: String) async throws {
        struct UpdatePayload: Encodable {
            let display_name: String
        }
        
        try await client
            .from("profiles")
            .update(UpdatePayload(display_name: displayName))
            .eq("id", value: userId)
            .execute()
    }
}

