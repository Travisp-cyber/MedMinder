//
//  NotificationManager.swift
//  MedMinder
//
//  Created by Travis Park on 2025-10-21.
//

import Foundation
import Combine
import UserNotifications

class NotificationManager: ObservableObject {
    
    static let shared = NotificationManager()
    
    @Published var notificationsEnabled = false
    @Published var reminderTime: Date = {
        var components = DateComponents()
        components.hour = 9
        components.minute = 0
        return Calendar.current.date(from: components) ?? Date()
    }()
    
    private init() {
        checkAuthorizationStatus()
    }
    
    // Request notification permission
    func requestAuthorization() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
            
            await MainActor.run {
                notificationsEnabled = granted
            }
            
            if granted {
                await scheduleDailyReminder()
            }
            
            return granted
        } catch {
            print("Error requesting notification authorization: \(error)")
            return false
        }
    }
    
    // Check current authorization status
    func checkAuthorizationStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.notificationsEnabled = settings.authorizationStatus == .authorized
            }
        }
    }
    
    // Schedule daily review reminder
    func scheduleDailyReminder() async {
        guard notificationsEnabled else { return }
        
        // Remove existing notifications
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        
        // Create notification content
        let content = UNMutableNotificationContent()
        content.title = "Time to Review! 📚"
        content.body = "Your medical mnemonics are waiting. Let's strengthen your memory today!"
        content.sound = .default
        content.badge = 1
        
        // Create time-based trigger
        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour, .minute], from: reminderTime)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        
        // Create request
        let request = UNNotificationRequest(
            identifier: "daily-review-reminder",
            content: content,
            trigger: trigger
        )
        
        // Schedule notification
        do {
            try await UNUserNotificationCenter.current().add(request)
            print("Daily reminder scheduled for \(components.hour ?? 9):\(components.minute ?? 0)")
        } catch {
            print("Error scheduling notification: \(error)")
        }
    }
    
    // Cancel only the daily reminder
    func cancelDailyReminder() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["daily-review-reminder"])
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: ["daily-review-reminder"])
    }
    
    // Update reminder time
    func updateReminderTime(_ newTime: Date) async {
        reminderTime = newTime
        await scheduleDailyReminder()
    }
    
    // Cancel all notifications
    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        UNUserNotificationCenter.current().removeAllDeliveredNotifications()
    }
}

