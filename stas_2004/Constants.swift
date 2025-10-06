//
//  Constants.swift
//  QuizWorldRoad
//
//  Created by Вячеслав on 10/6/25.
//

import SwiftUI

struct Constants {
    // MARK: - Colors
    struct Colors {
        static let background = Color(hex: "#3e4464")
        static let primaryAccent = Color(hex: "#fcc418")
        static let secondaryAccent = Color(hex: "#3cc45b")
        static let glassBackground = Color.white.opacity(0.1)
        static let glassBorder = Color.white.opacity(0.2)
        static let textPrimary = Color.white
        static let textSecondary = Color.white.opacity(0.8)
        static let shadowColor = Color.black.opacity(0.3)
    }
    
    // MARK: - Design
    struct Design {
        static let cornerRadius: CGFloat = 20
        static let smallCornerRadius: CGFloat = 12
        static let shadowRadius: CGFloat = 10
        static let blurRadius: CGFloat = 20
        static let borderWidth: CGFloat = 1
        static let spacing: CGFloat = 16
        static let smallSpacing: CGFloat = 8
        static let largeSpacing: CGFloat = 24
    }
    
    // MARK: - Animation
    struct Animation {
        static let defaultDuration: Double = 0.3
        static let slowDuration: Double = 0.6
        static let fastDuration: Double = 0.15
        static let springResponse: Double = 0.6
        static let springDamping: Double = 0.8
    }
    
    // MARK: - Quiz Settings
    struct Quiz {
        static let questionsPerQuiz = 10
        static let timePerQuestion = 30
        static let pointsPerCorrectAnswer = 10
        static let bonusPointsForSpeed = 5
        static let maxDifficultyLevel = 5
    }
    
    // MARK: - Topics
    static let availableTopics = [
        "Science", "History", "Geography", "Sports", "Entertainment",
        "Technology", "Art", "Literature", "Music", "Nature"
    ]
    
    // MARK: - Difficulty Levels
    static let difficultyLevels = [
        "Beginner", "Intermediate", "Advanced", "Expert", "Master"
    ]
}

// MARK: - Color Extension
extension Color {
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
            (a, r, g, b) = (1, 1, 1, 0)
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

// MARK: - Glassmorphism View Modifier
struct GlassmorphismModifier: ViewModifier {
    let cornerRadius: CGFloat
    let opacity: Double
    
    init(cornerRadius: CGFloat = Constants.Design.cornerRadius, opacity: Double = 0.1) {
        self.cornerRadius = cornerRadius
        self.opacity = opacity
    }
    
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(Color.white.opacity(opacity))
                    .background(
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .stroke(Constants.Colors.glassBorder, lineWidth: Constants.Design.borderWidth)
                    )
                    .blur(radius: 0.5)
            )
            .shadow(color: Constants.Colors.shadowColor, radius: Constants.Design.shadowRadius, x: 0, y: 5)
    }
}

extension View {
    func glassmorphism(cornerRadius: CGFloat = Constants.Design.cornerRadius, opacity: Double = 0.1) -> some View {
        self.modifier(GlassmorphismModifier(cornerRadius: cornerRadius, opacity: opacity))
    }
}
