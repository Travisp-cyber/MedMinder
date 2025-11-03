//
//  AuthViewModel.swift
//  MedMinder
//
//  Created by AI Assistant
//

import Foundation
import SwiftUI

@MainActor
class AuthViewModel: ObservableObject {
    @Published var profile: UserProfile?
    @Published var isAuthenticated = false
    @Published var errorMessage: String?
    @Published var isLoading = false
    
    init() {
        // Check auth state on init
        Task {
            await checkAuth()
        }
    }
    
    func checkAuth() async {
        isLoading = true
        if AuthService.currentSession() != nil {
            do {
                profile = try await AuthService.fetchCurrentProfile()
                isAuthenticated = true
            } catch {
                isAuthenticated = false
                profile = nil
            }
        } else {
            isAuthenticated = false
            profile = nil
        }
        isLoading = false
    }
    
    func signUp(email: String, password: String, displayName: String?) async {
        errorMessage = nil
        isLoading = true
        
        do {
            profile = try await AuthService.signUp(
                email: email,
                password: password,
                displayName: displayName
            )
            isAuthenticated = true
        } catch {
            errorMessage = error.localizedDescription
            isAuthenticated = false
        }
        
        isLoading = false
    }
    
    func signIn(email: String, password: String) async {
        errorMessage = nil
        isLoading = true
        
        do {
            profile = try await AuthService.signIn(email: email, password: password)
            isAuthenticated = true
        } catch {
            errorMessage = error.localizedDescription
            isAuthenticated = false
        }
        
        isLoading = false
    }
    
    func signOut() {
        Task {
            do {
                try await AuthService.signOut()
                isAuthenticated = false
                profile = nil
                errorMessage = nil
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
    
    func sendPasswordReset(email: String) async -> Bool {
        errorMessage = nil
        isLoading = true
        
        do {
            try await AuthService.sendPasswordReset(email: email)
            isLoading = false
            return true
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
            return false
        }
    }
}

