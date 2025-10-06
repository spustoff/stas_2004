//
//  UserModel.swift
//  QuizWorldRoad
//
//  Created by Вячеслав on 10/6/25.
//

import Foundation

// MARK: - User Models
struct User: Identifiable, Codable {
    let id = UUID()
    var name: String
    var email: String?
    var isGuest: Bool
    var createdAt: Date
    var profile: UserProfile
    var statistics: UserStatistics
    var preferences: UserPreferences
    var achievements: [Achievement]
    
    var displayName: String {
        isGuest ? "Guest User" : name
    }
    
    var level: Int {
        statistics.totalScore / 1000 + 1
    }
    
    var experienceProgress: Double {
        let currentLevelScore = (level - 1) * 1000
        let nextLevelScore = level * 1000
        let progress = Double(statistics.totalScore - currentLevelScore) / Double(nextLevelScore - currentLevelScore)
        return min(max(progress, 0), 1)
    }
}

struct UserProfile: Codable {
    var avatar: String? // System image name or custom avatar identifier
    var favoriteTopics: [String]
    var preferredDifficulty: Int
    var bio: String?
    var joinedDate: Date
    
    init() {
        self.avatar = "person.circle.fill"
        self.favoriteTopics = []
        self.preferredDifficulty = 1
        self.bio = nil
        self.joinedDate = Date()
    }
}

struct UserStatistics: Codable {
    var totalScore: Int
    var completedQuizzes: Int
    var completedPuzzles: Int
    var correctAnswers: Int
    var totalAnswers: Int
    var averageScore: Double
    var bestStreak: Int
    var currentStreak: Int
    var totalTimeSpent: Int // in seconds
    var dailyChallengesCompleted: Int
    var lastActivityDate: Date
    
    var accuracy: Double {
        totalAnswers > 0 ? Double(correctAnswers) / Double(totalAnswers) * 100 : 0
    }
    
    var averageTimePerQuiz: Double {
        completedQuizzes > 0 ? Double(totalTimeSpent) / Double(completedQuizzes) : 0
    }
    
    init() {
        self.totalScore = 0
        self.completedQuizzes = 0
        self.completedPuzzles = 0
        self.correctAnswers = 0
        self.totalAnswers = 0
        self.averageScore = 0
        self.bestStreak = 0
        self.currentStreak = 0
        self.totalTimeSpent = 0
        self.dailyChallengesCompleted = 0
        self.lastActivityDate = Date()
    }
}

struct UserPreferences: Codable {
    var soundEnabled: Bool
    var notificationsEnabled: Bool
    var darkModeEnabled: Bool
    var autoPlayNextQuiz: Bool
    var showExplanations: Bool
    var preferredQuizLength: QuizLength
    var difficultyProgression: Bool
    
    init() {
        self.soundEnabled = true
        self.notificationsEnabled = true
        self.darkModeEnabled = false
        self.autoPlayNextQuiz = false
        self.showExplanations = true
        self.preferredQuizLength = .medium
        self.difficultyProgression = true
    }
}

enum QuizLength: String, CaseIterable, Codable {
    case short = "Short (5 questions)"
    case medium = "Medium (10 questions)"
    case long = "Long (15 questions)"
    
    var questionCount: Int {
        switch self {
        case .short: return 5
        case .medium: return 10
        case .long: return 15
        }
    }
}

// MARK: - Session Models
struct GameSession: Identifiable, Codable {
    let id = UUID()
    let startTime: Date
    var endTime: Date?
    let type: SessionType
    var currentQuestionIndex: Int
    var answers: [QuestionAnswer]
    var score: Int
    var timeRemaining: Int
    let quiz: Quiz
    
    var isCompleted: Bool {
        endTime != nil
    }
    
    var duration: TimeInterval {
        if let endTime = endTime {
            return endTime.timeIntervalSince(startTime)
        }
        return Date().timeIntervalSince(startTime)
    }
    
    var progress: Double {
        Double(currentQuestionIndex) / Double(quiz.questions.count)
    }
}

enum SessionType: String, Codable {
    case regularQuiz = "Regular Quiz"
    case dailyChallenge = "Daily Challenge"
    case puzzle = "Puzzle"
    case practiceMode = "Practice Mode"
}

// MARK: - Onboarding Models
struct OnboardingData: Codable {
    var selectedTopics: [String]
    var difficultyLevel: Int
    var userName: String
    var email: String?
    var isGuest: Bool
    var hasCompletedWalkthrough: Bool
    
    init() {
        self.selectedTopics = []
        self.difficultyLevel = 1
        self.userName = ""
        self.email = nil
        self.isGuest = true
        self.hasCompletedWalkthrough = false
    }
}
