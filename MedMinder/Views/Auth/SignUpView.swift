//
//  SignUpView.swift
//  MedMinder
//
//  Created by AI Assistant
//

import SwiftUI

struct SignUpView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var displayName = ""
    @State private var localError: String?
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.neutralLight
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 32) {
                        // Logo and Title
                        VStack(spacing: 16) {
                            Image(systemName: "person.badge.plus")
                                .font(.system(size: 60))
                                .foregroundStyle(Color.primaryAccent.gradient)
                            
                            Text("Create Account")
                                .font(.mmHeadingLarge)
                                .fontWeight(.bold)
                                .foregroundStyle(.primary)
                            
                            Text("Join MedMinder today")
                                .font(.mmBodyMedium)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.top, 40)
                        
                        // Form
                        VStack(spacing: 20) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Display Name (Optional)")
                                    .font(.mmBodySmall)
                                    .fontWeight(.medium)
                                    .foregroundStyle(.primary)
                                
                                TextField("Enter your name", text: $displayName)
                                    .textInputAutocapitalization(.words)
                                    .autocorrectionDisabled()
                                    .padding()
                                    .background(Color.white)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.glassBorder, lineWidth: 1)
                                    )
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Email")
                                    .font(.mmBodySmall)
                                    .fontWeight(.medium)
                                    .foregroundStyle(.primary)
                                
                                TextField("Enter your email", text: $email)
                                    .textInputAutocapitalization(.never)
                                    .keyboardType(.emailAddress)
                                    .autocorrectionDisabled()
                                    .padding()
                                    .background(Color.white)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.glassBorder, lineWidth: 1)
                                    )
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Password")
                                    .font(.mmBodySmall)
                                    .fontWeight(.medium)
                                    .foregroundStyle(.primary)
                                
                                SecureField("Enter password (min. 6 characters)", text: $password)
                                    .padding()
                                    .background(Color.white)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.glassBorder, lineWidth: 1)
                                    )
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Confirm Password")
                                    .font(.mmBodySmall)
                                    .fontWeight(.medium)
                                    .foregroundStyle(.primary)
                                
                                SecureField("Re-enter your password", text: $confirmPassword)
                                    .padding()
                                    .background(Color.white)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.glassBorder, lineWidth: 1)
                                    )
                            }
                        }
                        .padding(.horizontal, 24)
                        
                        // Error Messages
                        if let error = localError ?? authViewModel.errorMessage {
                            Text(error)
                                .font(.mmBodySmall)
                                .foregroundStyle(.red)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 24)
                        }
                        
                        // Create Account Button
                        Button(action: { signUp() }) {
                            if authViewModel.isLoading {
                                ProgressView()
                                    .tint(.white)
                                    .frame(maxWidth: .infinity)
                            } else {
                                Text("Create Account")
                                    .font(.mmBodyMedium)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity)
                            }
                        }
                        .frame(height: 50)
                        .background(Color.primaryAccent)
                        .cornerRadius(12)
                        .disabled(authViewModel.isLoading || !isFormValid)
                        .opacity((authViewModel.isLoading || !isFormValid) ? 0.6 : 1)
                        .padding(.horizontal, 24)
                        
                        // Sign In Link
                        Button(action: { dismiss() }) {
                            HStack(spacing: 4) {
                                Text("Already have an account?")
                                    .foregroundStyle(.secondary)
                                Text("Sign in")
                                    .foregroundStyle(Color.primaryAccent)
                                    .fontWeight(.semibold)
                            }
                            .font(.mmBodySmall)
                        }
                        
                        Spacer()
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }
    
    private var isFormValid: Bool {
        !email.isEmpty && 
        !password.isEmpty && 
        password.count >= 6 &&
        password == confirmPassword
    }
    
    private func signUp() {
        localError = nil
        
        guard password == confirmPassword else {
            localError = "Passwords do not match"
            return
        }
        
        guard password.count >= 6 else {
            localError = "Password must be at least 6 characters"
            return
        }
        
        Task {
            let name = displayName.isEmpty ? nil : displayName
            await authViewModel.signUp(email: email, password: password, displayName: name)
        }
    }
}

#Preview {
    SignUpView()
        .environmentObject(AuthViewModel())
}

