//
//  UserService.swift
//  QuizWorldRoad
//
//  Created by Вячеслав on 10/6/25.
//

import Foundation
import SwiftUI

class UserService: ObservableObject {
    static let shared = UserService()
    
    @Published var currentUser: User?
    @Published var isLoggedIn: Bool = false
    
    // AppStorage properties for persistence
    @AppStorage(AppStorageKeys.hasCompletedOnboarding) var hasCompletedOnboarding: Bool = false
    @AppStorage(AppStorageKeys.userName) var userName: String = ""
    @AppStorage(AppStorageKeys.userEmail) var userEmail: String = ""
    @AppStorage(AppStorageKeys.isGuestUser) var isGuestUser: Bool = true
    @AppStorage(AppStorageKeys.selectedTopics) var selectedTopicsData: Data = Data()
    @AppStorage(AppStorageKeys.difficultyLevel) var difficultyLevel: Int = 1
    @AppStorage(AppStorageKeys.totalScore) var totalScore: Int = 0
    @AppStorage(AppStorageKeys.completedQuizzes) var completedQuizzes: Int = 0
    @AppStorage(AppStorageKeys.dailyChallengeStreak) var dailyChallengeStreak: Int = 0
    @AppStorage(AppStorageKeys.lastDailyChallengeDate) var lastDailyChallengeDate: String = ""
    @AppStorage(AppStorageKeys.soundEnabled) var soundEnabled: Bool = true
    @AppStorage(AppStorageKeys.notificationsEnabled) var notificationsEnabled: Bool = true
    @AppStorage(AppStorageKeys.darkModeEnabled) var darkModeEnabled: Bool = false
    
    private init() {
        loadUser()
    }
    
    // MARK: - User Management
    func createUser(name: String, email: String?, isGuest: Bool = false) {
        let user = User(
            name: name,
            email: email,
            isGuest: isGuest,
            createdAt: Date(),
            profile: UserProfile(),
            statistics: UserStatistics(),
            preferences: UserPreferences(),
            achievements: []
        )
        
        currentUser = user
        isLoggedIn = true
        
        // Save to AppStorage
        userName = name
        userEmail = email ?? ""
        isGuestUser = isGuest
        
        saveUser()
    }
    
    func updateUserProfile(_ profile: UserProfile) {
        currentUser?.profile = profile
        saveUser()
    }
    
    func updateUserPreferences(_ preferences: UserPreferences) {
        currentUser?.preferences = preferences
        
        // Update AppStorage
        soundEnabled = preferences.soundEnabled
        notificationsEnabled = preferences.notificationsEnabled
        darkModeEnabled = preferences.darkModeEnabled
        
        saveUser()
    }
    
    func updateUserStatistics(with result: QuizResult) {
        guard var user = currentUser else { return }
        
        user.statistics.totalScore += result.score
        user.statistics.completedQuizzes += 1
        user.statistics.correctAnswers += result.correctAnswers
        user.statistics.totalAnswers += result.totalQuestions
        user.statistics.totalTimeSpent += result.timeSpent
        user.statistics.lastActivityDate = Date()
        
        // Update average score
        let totalPossibleScore = user.statistics.completedQuizzes * Constants.Quiz.pointsPerCorrectAnswer * Constants.Quiz.questionsPerQuiz
        user.statistics.averageScore = totalPossibleScore > 0 ? Double(user.statistics.totalScore) / Double(totalPossibleScore) * 100 : 0
        
        // Update streak
        let calendar = Calendar.current
        if calendar.isDateInToday(user.statistics.lastActivityDate) {
            user.statistics.currentStreak += 1
            if user.statistics.currentStreak > user.statistics.bestStreak {
                user.statistics.bestStreak = user.statistics.currentStreak
            }
        } else {
            user.statistics.currentStreak = 1
        }
        
        currentUser = user
        
        // Update AppStorage
        totalScore = user.statistics.totalScore
        completedQuizzes = user.statistics.completedQuizzes
        
        saveUser()
        checkForNewAchievements()
    }
    
    func updateDailyChallengeStreak() {
        let today = DateFormatter.shortDate.string(from: Date())
        let lastDate = lastDailyChallengeDate
        
        if lastDate.isEmpty {
            dailyChallengeStreak = 1
        } else if let lastChallengeDate = DateFormatter.shortDate.date(from: lastDate) {
            let calendar = Calendar.current
            if calendar.isDate(lastChallengeDate, inSameDayAs: Date().addingTimeInterval(-86400)) {
                // Yesterday
                dailyChallengeStreak += 1
            } else if !calendar.isDate(lastChallengeDate, inSameDayAs: Date()) {
                // Not today and not yesterday, reset streak
                dailyChallengeStreak = 1
            }
        }
        
        lastDailyChallengeDate = today
        currentUser?.statistics.currentStreak = dailyChallengeStreak
        saveUser()
    }
    
    // MARK: - Onboarding
    func completeOnboarding(with data: OnboardingData) {
        if data.isGuest {
            createUser(name: data.userName.isEmpty ? "Guest User" : data.userName, email: nil, isGuest: true)
        } else {
            createUser(name: data.userName, email: data.email, isGuest: false)
        }
        
        // Update user profile with onboarding data
        var profile = currentUser?.profile ?? UserProfile()
        profile.favoriteTopics = data.selectedTopics
        profile.preferredDifficulty = data.difficultyLevel
        updateUserProfile(profile)
        
        // Save onboarding completion
        hasCompletedOnboarding = true
        difficultyLevel = data.difficultyLevel
        
        // Save selected topics
        if let topicsData = try? JSONEncoder().encode(data.selectedTopics) {
            selectedTopicsData = topicsData
        }
    }
    
    func getSelectedTopics() -> [String] {
        if let topics = try? JSONDecoder().decode([String].self, from: selectedTopicsData) {
            return topics
        }
        return []
    }
    
    // MARK: - Achievements
    private func checkForNewAchievements() {
        guard var user = currentUser else { return }
        
        let newAchievements = generateAchievements(for: user.statistics)
        let unlockedAchievements = newAchievements.filter { achievement in
            !user.achievements.contains { $0.id == achievement.id }
        }
        
        user.achievements.append(contentsOf: unlockedAchievements)
        currentUser = user
        saveUser()
        
        // Notify about new achievements
        for achievement in unlockedAchievements {
            NotificationCenter.default.post(
                name: NSNotification.Name("NewAchievementUnlocked"),
                object: achievement
            )
        }
    }
    
    private func generateAchievements(for statistics: UserStatistics) -> [Achievement] {
        var achievements: [Achievement] = []
        
        // Quiz achievements
        if statistics.completedQuizzes >= 1 {
            achievements.append(Achievement(
                title: "First Steps",
                description: "Complete your first quiz",
                icon: "star.fill",
                points: 50,
                isUnlocked: true,
                unlockedAt: Date(),
                category: .quiz
            ))
        }
        
        if statistics.completedQuizzes >= 10 {
            achievements.append(Achievement(
                title: "Quiz Enthusiast",
                description: "Complete 10 quizzes",
                icon: "star.circle.fill",
                points: 100,
                isUnlocked: true,
                unlockedAt: Date(),
                category: .quiz
            ))
        }
        
        if statistics.completedQuizzes >= 50 {
            achievements.append(Achievement(
                title: "Quiz Master",
                description: "Complete 50 quizzes",
                icon: "crown.fill",
                points: 250,
                isUnlocked: true,
                unlockedAt: Date(),
                category: .quiz
            ))
        }
        
        // Accuracy achievements
        if statistics.accuracy >= 90 && statistics.totalAnswers >= 50 {
            achievements.append(Achievement(
                title: "Perfectionist",
                description: "Maintain 90% accuracy over 50 questions",
                icon: "target",
                points: 200,
                isUnlocked: true,
                unlockedAt: Date(),
                category: .accuracy
            ))
        }
        
        // Streak achievements
        if statistics.currentStreak >= 7 {
            achievements.append(Achievement(
                title: "Week Warrior",
                description: "Maintain a 7-day streak",
                icon: "flame.fill",
                points: 150,
                isUnlocked: true,
                unlockedAt: Date(),
                category: .streak
            ))
        }
        
        if statistics.currentStreak >= 30 {
            achievements.append(Achievement(
                title: "Consistency Champion",
                description: "Maintain a 30-day streak",
                icon: "trophy.fill",
                points: 500,
                isUnlocked: true,
                unlockedAt: Date(),
                category: .streak
            ))
        }
        
        return achievements
    }
    
    // MARK: - Data Persistence
    private func saveUser() {
        guard let user = currentUser else { return }
        
        if let userData = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(userData, forKey: "currentUser")
        }
    }
    
    private func loadUser() {
        if let userData = UserDefaults.standard.data(forKey: "currentUser"),
           let user = try? JSONDecoder().decode(User.self, from: userData) {
            currentUser = user
            isLoggedIn = true
        } else if hasCompletedOnboarding && !userName.isEmpty {
            // Create user from AppStorage data
            createUser(name: userName, email: userEmail.isEmpty ? nil : userEmail, isGuest: isGuestUser)
        }
    }
    
    // MARK: - Account Management
    func resetAccount() {
        // Clear all user data
        currentUser = nil
        isLoggedIn = false
        
        // Clear AppStorage
        hasCompletedOnboarding = false
        userName = ""
        userEmail = ""
        isGuestUser = true
        selectedTopicsData = Data()
        difficultyLevel = 1
        totalScore = 0
        completedQuizzes = 0
        dailyChallengeStreak = 0
        lastDailyChallengeDate = ""
        soundEnabled = true
        notificationsEnabled = true
        darkModeEnabled = false
        
        // Clear UserDefaults
        UserDefaults.standard.removeObject(forKey: "currentUser")
    }
    
    func signOut() {
        currentUser = nil
        isLoggedIn = false
        hasCompletedOnboarding = false
    }
}

// MARK: - Extensions
extension DateFormatter {
    static let shortDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
}
