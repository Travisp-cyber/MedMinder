//
//  SettingsView.swift
//  MedMinder
//
//  Created by Travis Park on 2025-10-21.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var notificationManager = NotificationManager.shared
    @State private var showingReminderPicker = false
    @State private var showingSignOutAlert = false
    @AppStorage("isDarkMode") private var isDarkMode = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.neutralLight
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Notifications Section
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Notifications")
                                .font(.mmHeadingSmall)
                                .foregroundStyle(.primary)
                            
                            VStack(spacing: 14) {
                                HStack {
                                    Label("Daily Reminders", systemImage: "bell.fill")
                                        .font(.mmBodyMedium)
                                        .foregroundStyle(.primary)
                                    
                                    Spacer()
                                    
                                    Toggle("", isOn: Binding(
                                        get: { notificationManager.notificationsEnabled },
                                        set: { newValue in
                                            if newValue {
                                                Task {
                                                    await notificationManager.requestAuthorization()
                                                }
                                            } else {
                                                notificationManager.notificationsEnabled = false
                                                notificationManager.cancelDailyReminder()
                                            }
                                        }
                                    ))
                                    .tint(Color.primaryAccent)
                                }
                                
                                if notificationManager.notificationsEnabled {
                                    Button(action: { showingReminderPicker = true }) {
                                        HStack {
                                            Label("Reminder Time", systemImage: "clock.fill")
                                                .font(.mmBodyMedium)
                                                .foregroundStyle(.primary)
                                            Spacer()
                                            Text(notificationManager.reminderTime, style: .time)
                                                .font(.mmBodyMedium)
                                                .foregroundStyle(.secondary)
                                            Image(systemName: "chevron.right")
                                                .font(.system(size: 14, weight: .semibold))
                                                .foregroundStyle(Color.secondaryAccent.opacity(0.4))
                                        }
                                    }
                                }
                            }
                            
                            Text("Get reminded to review your mnemonics daily")
                                .font(.mmBodySmall)
                                .foregroundStyle(.secondary)
                        }
                        .glassCard()
                        
                        // Account Section
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Account")
                                .font(.mmHeadingSmall)
                                .foregroundStyle(.primary)
                            
                            VStack(spacing: 14) {
                                if let email = authViewModel.profile?.email {
                                    InfoRow(label: "Email", value: email)
                                }
                                if let displayName = authViewModel.profile?.displayName {
                                    InfoRow(label: "Display Name", value: displayName)
                                }
                            }
                            
                            Button(action: { showingSignOutAlert = true }) {
                                HStack {
                                    Image(systemName: "rectangle.portrait.and.arrow.right")
                                        .foregroundStyle(.red)
                                    Text("Sign Out")
                                        .font(.mmBodyMedium)
                                        .foregroundStyle(.red)
                                    Spacer()
                                }
                            }
                        }
                        .glassCard()
                        
                        // About Section
                        VStack(alignment: .leading, spacing: 16) {
                            Text("About")
                                .font(.mmHeadingSmall)
                                .foregroundStyle(.primary)
                            
                            VStack(spacing: 14) {
                                InfoRow(label: "Version", value: "2.0")
                                InfoRow(label: "API Model", value: "Gemini 2.5 Flash")
                            }
                        }
                        .glassCard()
                        
                        // Data Section
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Data")
                                .font(.mmHeadingSmall)
                                .foregroundStyle(.primary)
                            
                            Button(action: {
                                UserDefaults.standard.removeObject(forKey: "reviewStats")
                            }) {
                                HStack {
                                    Image(systemName: "trash")
                                        .foregroundStyle(.red)
                                    Text("Reset Statistics")
                                        .font(.mmBodyMedium)
                                        .foregroundStyle(.red)
                                    Spacer()
                                }
                            }
                            
                            Text("This will reset your review statistics but keep your mnemonics")
                                .font(.mmBodySmall)
                                .foregroundStyle(.secondary)
                        }
                        .glassCard()
                        
                        // Info Section
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Image(systemName: "brain.head.profile")
                                    .font(.system(size: 32))
                                    .foregroundStyle(Color.primaryAccent)
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("MedMinder 2.0")
                                        .font(.mmHeadingMedium)
                                        .foregroundStyle(.primary)
                                    
                                    Text("AI-Powered Medical Mnemonics")
                                        .font(.mmBodySmall)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            
                            Rectangle()
                                .fill(Color.glassBorder)
                                .frame(height: 1)
                            
                            VStack(alignment: .leading, spacing: 10) {
                                FeatureRow(icon: "sparkles", text: "Gemini 2.5 Flash AI")
                                FeatureRow(icon: "brain", text: "SM-2 Algorithm")
                            }
                        }
                        .glassCard()
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingReminderPicker) {
                ReminderTimePicker(
                    selectedTime: $notificationManager.reminderTime,
                    onSave: {
                        Task {
                            await notificationManager.updateReminderTime(notificationManager.reminderTime)
                        }
                        showingReminderPicker = false
                    }
                )
            }
            .alert("Sign Out", isPresented: $showingSignOutAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Sign Out", role: .destructive) {
                    authViewModel.signOut()
                }
            } message: {
                Text("Are you sure you want to sign out?")
            }
        }
    }
}

// MARK: - Info Row
struct InfoRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.mmBodyMedium)
                .foregroundStyle(.primary)
            Spacer()
            Text(value)
                .font(.mmBodyMedium)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Feature Row
struct FeatureRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundStyle(Color.primaryAccent)
                .frame(width: 24)
            
            Text(text)
                .font(.mmBodySmall)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Reminder Time Picker
struct ReminderTimePicker: View {
    @Binding var selectedTime: Date
    let onSave: () -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.neutralLight
                    .ignoresSafeArea()
                
                VStack {
                    DatePicker(
                        "Reminder Time",
                        selection: $selectedTime,
                        displayedComponents: .hourAndMinute
                    )
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    
                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Set Reminder Time")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundStyle(Color.secondaryAccent)
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave()
                    }
                    .foregroundStyle(Color.primaryAccent)
                    .fontWeight(.semibold)
                }
            }
        }
    }
}

#Preview {
    SettingsView()
}
