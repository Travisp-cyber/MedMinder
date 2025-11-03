//
//  SupabaseClientProvider.swift
//  MedMinder
//
//  Created by AI Assistant
//

import Foundation
import Supabase

enum SupabaseClientProvider {
    static let shared: SupabaseClient = {
        guard let urlString = ProcessInfo.processInfo.environment["SUPABASE_URL"],
              let url = URL(string: urlString),
              let key = ProcessInfo.processInfo.environment["SUPABASE_ANON_KEY"] else {
            fatalError("Missing SUPABASE_URL or SUPABASE_ANON_KEY environment variables. Please add them in Xcode scheme: Edit Scheme → Run → Arguments → Environment Variables")
        }
        
        return SupabaseClient(supabaseURL: url, supabaseKey: key)
    }()
}

