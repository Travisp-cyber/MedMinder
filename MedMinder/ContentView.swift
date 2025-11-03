//
//  ContentView.swift
//  MedMinder
//
//  Created by Travis Park  on 2025-10-21.
//

import SwiftUI
import CoreData

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 30) {
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 80))
                    .foregroundStyle(.blue)
                
                Text("MedMinder 2.0")
                    .font(.largeTitle.bold())
                
                Text("AI-Powered Medical Mnemonics")
                    .font(.title2)
                    .foregroundStyle(.secondary)
                
                VStack(spacing: 16) {
                    NavigationLink("Generate Mnemonics") {
                        GenerateView()
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    
                    NavigationLink("Study Session") {
                        StudyView(context: viewContext)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                    
                    NavigationLink("My Library") {
                        LibraryView(context: viewContext)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                }
                .padding()
            }
            .padding()
        }
    }
}

struct QuickActionCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let gradient: [Color]
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 30))
                .frame(width: 60, height: 60)
                .background(
                    LinearGradient(
                        colors: gradient,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .foregroundStyle(.white)
                .cornerRadius(12)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

struct ContentViewFeatureRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(.blue)
                .frame(width: 24)
            
            Text(text)
                .font(.subheadline)
        }
    }
}

#Preview {
    ContentView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
