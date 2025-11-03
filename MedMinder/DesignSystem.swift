//
//  DesignSystem.swift
//  MedMinder
//
//  Created by Travis Park on 2025-10-22.
//

import SwiftUI

// MARK: - Color Palette
extension Color {
    // Primary Accent - Warm Bronze
    static let primaryAccent = Color(hex: "B58863")
    
    // Secondary Accent - Dark Teal
    static let secondaryAccent = Color(hex: "3D4D55")
    
    // Neutral Backgrounds
    static let neutralLight = Color(hex: "F5F5F0")
    static let neutralWarm = Color(hex: "E8E6E1")
    
    // Dark Mode
    static let darkBackground = Color(hex: "161616")
    static let darkText = Color(hex: "F0F0F0")
    
    // Glass Effects
    static let glassBorder = Color.white.opacity(0.3)
    static let glassHighlight = Color.white.opacity(0.1)
    
    // Helper to create color from hex
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Typography Scale
extension Font {
    // Headings ~26pt bold
    static let mmHeadingLarge = Font.system(size: 26, weight: .bold, design: .rounded)
    static let mmHeadingMedium = Font.system(size: 22, weight: .bold, design: .rounded)
    static let mmHeadingSmall = Font.system(size: 20, weight: .semibold, design: .rounded)
    
    // Body ~18pt regular
    static let mmBodyLarge = Font.system(size: 18, weight: .regular, design: .rounded)
    static let mmBodyMedium = Font.system(size: 16, weight: .regular, design: .rounded)
    static let mmBodySmall = Font.system(size: 14, weight: .regular, design: .rounded)
    
    // Captions
    static let mmCaption = Font.system(size: 13, weight: .regular, design: .rounded)
    static let mmCaptionSmall = Font.system(size: 11, weight: .regular, design: .rounded)
    
    // Special
    static let mmButton = Font.system(size: 16, weight: .semibold, design: .rounded)
}

// MARK: - Glass Card Style
extension View {
    func glassCard(cornerRadius: CGFloat = 20, padding: CGFloat = 16) -> some View {
        self
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 4)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.glassBorder, lineWidth: 0.5)
            )
    }
}

// MARK: - Modern Button Style
struct ModernButtonStyle: ButtonStyle {
    var color: Color = .primaryAccent
    var isSecondary: Bool = false
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.mmButton)
            .foregroundStyle(isSecondary ? color : .white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .padding(.horizontal, 20)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isSecondary ? Color.clear : color)
                    .shadow(color: color.opacity(configuration.isPressed ? 0.2 : 0.3), radius: configuration.isPressed ? 4 : 8, x: 0, y: configuration.isPressed ? 2 : 4)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(isSecondary ? color : Color.clear, lineWidth: 1.5)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.spring(response: 0.3), value: configuration.isPressed)
    }
}

// MARK: - Glass Input Field Style
struct GlassInputFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .font(.mmBodyLarge)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.glassBorder, lineWidth: 0.5)
            )
    }
}

// MARK: - Icon Button
struct IconButton: View {
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(color)
                .frame(width: 36, height: 36)
                .background(
                    Circle()
                        .fill(color.opacity(0.12))
                )
        }
    }
}

