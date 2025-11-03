//
//  UserProfile.swift
//  MedMinder
//
//  Created by AI Assistant
//

import Foundation

struct UserProfile: Codable, Identifiable {
    let id: String
    let email: String
    var displayName: String?
    let createdAt: Date?
    
    init(id: String, email: String, displayName: String? = nil, createdAt: Date? = nil) {
        self.id = id
        self.email = email
        self.displayName = displayName
        self.createdAt = createdAt
    }
}

