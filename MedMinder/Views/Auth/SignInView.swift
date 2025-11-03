//
//  SignInView.swift
//  MedMinder
//
//  Created by AI Assistant
//

import SwiftUI

struct SignInView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var email = ""
    @State private var password = ""
    @State private var showForgotPassword = false
    
    var body: some View {
        ZStack {
            Color.neutralLight
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 32) {
                    // Logo and Title
                    VStack(spacing: 16) {
                        Image(systemName: "brain.head.profile")
                            .font(.system(size: 80))
                            .foregroundStyle(Color.primaryAccent.gradient)
                        
                        Text("Welcome to MedMinder")
                            .font(.mmHeadingLarge)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)
                        
                        Text("Sign in to continue")
                            .font(.mmBodyMedium)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 60)
                    
                    // Form
                    VStack(spacing: 20) {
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
                            
                            SecureField("Enter your password", text: $password)
                                .padding()
                                .background(Color.white)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.glassBorder, lineWidth: 1)
                                )
                        }
                        
                        HStack {
                            Spacer()
                            Button(action: { showForgotPassword = true }) {
                                Text("Forgot password?")
                                    .font(.mmBodySmall)
                                    .foregroundStyle(Color.primaryAccent)
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    // Error Message
                    if let error = authViewModel.errorMessage {
                        Text(error)
                            .font(.mmBodySmall)
                            .foregroundStyle(.red)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                    }
                    
                    // Sign In Button
                    Button(action: { signIn() }) {
                        if authViewModel.isLoading {
                            ProgressView()
                                .tint(.white)
                                .frame(maxWidth: .infinity)
                        } else {
                            Text("Sign In")
                                .font(.mmBodyMedium)
                                .fontWeight(.semibold)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .frame(height: 50)
                    .background(Color.primaryAccent)
                    .cornerRadius(12)
                    .disabled(authViewModel.isLoading || email.isEmpty || password.isEmpty)
                    .opacity((authViewModel.isLoading || email.isEmpty || password.isEmpty) ? 0.6 : 1)
                    .padding(.horizontal, 24)
                    
                    Spacer()
                }
            }
            .sheet(isPresented: $showForgotPassword) {
                ForgotPasswordView()
                    .environmentObject(authViewModel)
            }
        }
    }
    
    private func signIn() {
        Task {
            await authViewModel.signIn(email: email, password: password)
        }
    }
}

#Preview {
    SignInView()
        .environmentObject(AuthViewModel())
}

