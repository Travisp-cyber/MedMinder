//
//  NotificationBanner.swift
//  MedMinder
//
//  Created by Travis Park on 2025-10-22.
//

import SwiftUI

struct NotificationBanner: View {
    let title: String
    let message: String
    let icon: String
    @Binding var isPresented: Bool
    
    var body: some View {
        VStack {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(.white)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                    
                    Text(message)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.9))
                }
                
                Spacer()
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.primaryAccent.gradient)
                    .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.white.opacity(0.3), lineWidth: 1)
            )
            .padding(.horizontal, 20)
            .padding(.top, 50)
            
            Spacer()
        }
        .transition(.move(edge: .top).combined(with: .opacity))
        .onAppear {
            // Auto dismiss after 2.5 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                withAnimation(.spring()) {
                    isPresented = false
                }
            }
        }
        .onTapGesture {
            withAnimation(.spring()) {
                isPresented = false
            }
        }
    }
}

extension View {
    func notificationBanner(
        isPresented: Binding<Bool>,
        title: String,
        message: String,
        icon: String = "checkmark.circle.fill"
    ) -> some View {
        ZStack(alignment: .top) {
            self
            
            if isPresented.wrappedValue {
                NotificationBanner(
                    title: title,
                    message: message,
                    icon: icon,
                    isPresented: isPresented
                )
                .zIndex(999)
            }
        }
        .animation(.spring(), value: isPresented.wrappedValue)
    }
}

#Preview {
    struct PreviewWrapper: View {
        @State private var showBanner = true
        
        var body: some View {
            VStack {
                Text("Content below")
                Button("Show Banner") {
                    withAnimation(.spring()) {
                        showBanner = true
                    }
                }
            }
            .notificationBanner(
                isPresented: $showBanner,
                title: "Mnemonic Saved!",
                message: "Added to your library",
                icon: "checkmark.circle.fill"
            )
        }
    }
    
    return PreviewWrapper()
}

