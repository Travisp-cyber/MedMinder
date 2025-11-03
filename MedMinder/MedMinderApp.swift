//
//  MedMinderApp.swift
//  MedMinder
//
//  Created by Travis Park  on 2025-10-21.
//

import SwiftUI
import CoreData

@main
struct MedMinderApp: App {
    @StateObject private var persistenceController = PersistenceController.shared
    @StateObject private var authViewModel = AuthViewModel()
    
    var body: some Scene {
        WindowGroup {
            Group {
                if authViewModel.isLoading {
                    LoadingView()
                } else if authViewModel.isAuthenticated {
                    // User is authenticated, show main app
                    if persistenceController.isLoaded {
                        MainContentView()
                            .environment(\.managedObjectContext, persistenceController.container.viewContext)
                            .environmentObject(authViewModel)
                    } else {
                        LoadingView()
                    }
                } else {
                    // User is not authenticated, show auth flow
                    AuthRootView()
                        .environmentObject(authViewModel)
                }
            }
            .task {
                // Load Core Data asynchronously after app launches
                persistenceController.loadStore()
            }
        }
    }
}

struct MainContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @State private var selectedTab = 2
    
    init() {
        // Customize tab bar appearance
        let appearance = UITabBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundColor = UIColor(Color.neutralLight.opacity(0.95))
        
        // Tab bar item colors
        appearance.stackedLayoutAppearance.selected.iconColor = UIColor(Color.primaryAccent)
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: UIColor(Color.primaryAccent)
        ]
        appearance.stackedLayoutAppearance.normal.iconColor = UIColor(Color.secondaryAccent.opacity(0.6))
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor(Color.secondaryAccent.opacity(0.6))
        ]
        
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
    
    var body: some View {
        TabView(selection: $selectedTab) {
            StatsView()
                .tabItem {
                    Label("Stats", systemImage: "chart.bar.fill")
                }
                .tag(0)
            
            LibraryView(context: viewContext)
                .tabItem {
                    Label("Library", systemImage: "books.vertical.fill")
                }
                .tag(1)
            
            StudyView(context: viewContext)
                .tabItem {
                    Label("Study", systemImage: "brain.head.profile")
                }
                .tag(2)
            
            GenerateView()
                .tabItem {
                    Label("Generate", systemImage: "sparkles")
                }
                .tag(3)
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
                .tag(4)
        }
    }
}

struct LoadingView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "brain.head.profile")
                .font(.system(size: 80))
                .foregroundStyle(.blue.gradient)
            
            Text("MedMinder 2.0")
                .font(.largeTitle.weight(.bold))
            
            ProgressView()
                .scaleEffect(1.5)
                .padding()
            
            Text("Loading...")
                .foregroundStyle(.secondary)
        }
    }
}

