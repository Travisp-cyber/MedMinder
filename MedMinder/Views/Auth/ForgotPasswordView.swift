//
//  ForgotPasswordView.swift
//  MedMinder
//
//  Created by AI Assistant
//

import SwiftUI

struct ForgotPasswordView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var email = ""
    @State private var showSuccessMessage = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.neutralLight
                    .ignoresSafeArea()
                
                VStack(spacing: 32) {
                    // Icon and Title
                    VStack(spacing: 16) {
                        Image(systemName: "lock.rotation")
                            .font(.system(size: 60))
                            .foregroundStyle(Color.primaryAccent.gradient)
                        
                        Text("Reset Password")
                            .font(.mmHeadingLarge)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)
                        
                        Text("Enter your email and we'll send you a link to reset your password")
                            .font(.mmBodyMedium)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                    }
                    .padding(.top, 60)
                    
                    // Form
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
                    .padding(.horizontal, 24)
                    
                    // Success Message
                    if showSuccessMessage {
                        VStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 40))
                                .foregroundStyle(Color.green)
                            
                            Text("Password reset email sent!")
                                .font(.mmBodyMedium)
                                .fontWeight(.semibold)
                                .foregroundStyle(.primary)
                            
                            Text("Check your inbox for the reset link")
                                .font(.mmBodySmall)
                                .foregroundStyle(.secondary)
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.green.opacity(0.1))
                        .cornerRadius(12)
                        .padding(.horizontal, 24)
                    }
                    
                    // Error Message
                    if let error = authViewModel.errorMessage {
                        Text(error)
                            .font(.mmBodySmall)
                            .foregroundStyle(.red)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                    }
                    
                    // Send Reset Link Button
                    Button(action: { sendResetLink() }) {
                        if authViewModel.isLoading {
                            ProgressView()
                                .tint(.white)
                                .frame(maxWidth: .infinity)
                        } else {
                            Text("Send Reset Link")
                                .font(.mmBodyMedium)
                                .fontWeight(.semibold)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .frame(height: 50)
                    .background(Color.primaryAccent)
                    .cornerRadius(12)
                    .disabled(authViewModel.isLoading || email.isEmpty || showSuccessMessage)
                    .opacity((authViewModel.isLoading || email.isEmpty || showSuccessMessage) ? 0.6 : 1)
                    .padding(.horizontal, 24)
                    
                    Spacer()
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
    
    private func sendResetLink() {
        Task {
            let success = await authViewModel.sendPasswordReset(email: email)
            if success {
                showSuccessMessage = true
                // Auto-dismiss after 3 seconds
                try? await Task.sleep(nanoseconds: 3_000_000_000)
                dismiss()
            }
        }
    }
}

#Preview {
    ForgotPasswordView()
        .environmentObject(AuthViewModel())
}

