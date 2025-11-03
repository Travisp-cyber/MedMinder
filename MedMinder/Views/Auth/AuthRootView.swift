//
//  AuthRootView.swift
//  MedMinder
//
//  Created by AI Assistant
//

import SwiftUI

struct AuthRootView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showSignUp = false
    
    var body: some View {
        ZStack {
            SignInView()
                .environmentObject(authViewModel)
            
            // Sign Up Button Overlay
            VStack {
                Spacer()
                
                Button(action: { showSignUp = true }) {
                    HStack(spacing: 4) {
                        Text("New to MedMinder?")
                            .foregroundStyle(.secondary)
                        Text("Create account")
                            .foregroundStyle(Color.primaryAccent)
                            .fontWeight(.semibold)
                    }
                    .font(.mmBodyMedium)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: -2)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
        .sheet(isPresented: $showSignUp) {
            SignUpView()
                .environmentObject(authViewModel)
        }
    }
}

#Preview {
    AuthRootView()
        .environmentObject(AuthViewModel())
}

