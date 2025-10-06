//
//  UserViewModel.swift
//  QuizWorldRoad
//
//  Created by Вячеслав on 10/6/25.
//

import Foundation
import SwiftUI

class UserViewModel: ObservableObject {
    @Published var onboardingData = OnboardingData()
    @Published var showOnboarding: Bool = false
    @Published var currentOnboardingStep: OnboardingStep = .welcome
    @Published var achievements: [Achievement] = []
    @Published var recentActivity: [ActivityItem] = []
    
    private let userService = UserService.shared
    private let quizService = QuizService.shared
    
    var currentUser: User? {
        userService.currentUser
    }
    
    var isLoggedIn: Bool {
        userService.isLoggedIn
    }
    
    var hasCompletedOnboarding: Bool {
        userService.hasCompletedOnboarding
    }
    
    enum OnboardingStep: CaseIterable {
        case welcome
        case personalization
        case walkthrough
        case completion
        
        var title: String {
            switch self {
            case .welcome:
                return "Welcome to QuizWorld"
            case .personalization:
                return "Personalize Your Experience"
            case .walkthrough:
                return "Let's Take a Tour"
            case .completion:
                return "You're All Set!"
            }
        }
        
        var description: String {
            switch self {
            case .welcome:
                return "Your journey to knowledge and fun begins here!"
            case .personalization:
                return "Help us customize your quiz experience"
            case .walkthrough:
                return "Discover all the amazing features"
            case .completion:
                return "Ready to start your quiz adventure?"
            }
        }
    }
    
    init() {
        checkOnboardingStatus()
        loadAchievements()
        generateRecentActivity()
        
        // Listen for new achievements
        NotificationCenter.default.addObserver(
            forName: NSNotification.Name("NewAchievementUnlocked"),
            object: nil,
            queue: .main
        ) { notification in
            if let achievement = notification.object as? Achievement {
                self.achievements.append(achievement)
            }
        }
    }
    
    // MARK: - Onboarding
    private func checkOnboardingStatus() {
        showOnboarding = !hasCompletedOnboarding
    }
    
    func nextOnboardingStep() {
        let currentIndex = OnboardingStep.allCases.firstIndex(of: currentOnboardingStep) ?? 0
        let nextIndex = currentIndex + 1
        
        if nextIndex < OnboardingStep.allCases.count {
            currentOnboardingStep = OnboardingStep.allCases[nextIndex]
        } else {
            completeOnboarding()
        }
    }
    
    func previousOnboardingStep() {
        let currentIndex = OnboardingStep.allCases.firstIndex(of: currentOnboardingStep) ?? 0
        let previousIndex = currentIndex - 1
        
        if previousIndex >= 0 {
            currentOnboardingStep = OnboardingStep.allCases[previousIndex]
        }
    }
    
    func completeOnboarding() {
        userService.completeOnboarding(with: onboardingData)
        showOnboarding = false
        currentOnboardingStep = .welcome
    }
    
    func skipOnboarding() {
        onboardingData.isGuest = true
        onboardingData.userName = "Guest User"
        completeOnboarding()
    }
    
    // MARK: - User Profile Management
    func updateUserName(_ name: String) {
        onboardingData.userName = name
        
        if var user = currentUser {
            user.name = name
            userService.currentUser = user
        }
    }
    
    func updateUserEmail(_ email: String) {
        onboardingData.email = email
        
        if var user = currentUser {
            user.email = email
            userService.currentUser = user
        }
    }
    
    func toggleGuestMode(_ isGuest: Bool) {
        onboardingData.isGuest = isGuest
        
        if isGuest {
            onboardingData.email = nil
        }
    }
    
    func updateSelectedTopics(_ topics: [String]) {
        onboardingData.selectedTopics = topics
    }
    
    func updateDifficultyLevel(_ level: Int) {
        onboardingData.difficultyLevel = level
    }
    
    // MARK: - Achievements
    private func loadAchievements() {
        achievements = currentUser?.achievements ?? []
    }
    
    func getUnlockedAchievements() -> [Achievement] {
        return achievements.filter { $0.isUnlocked }
    }
    
    func getLockedAchievements() -> [Achievement] {
        // Generate all possible achievements and filter out unlocked ones
        let allAchievements = generateAllPossibleAchievements()
        let unlockedIds = Set(achievements.map { $0.id })
        return allAchievements.filter { !unlockedIds.contains($0.id) }
    }
    
    private func generateAllPossibleAchievements() -> [Achievement] {
        return [
            Achievement(
                title: "First Steps",
                description: "Complete your first quiz",
                icon: "star.fill",
                points: 50,
                isUnlocked: false,
                unlockedAt: nil,
                category: .quiz
            ),
            Achievement(
                title: "Quiz Enthusiast",
                description: "Complete 10 quizzes",
                icon: "star.circle.fill",
                points: 100,
                isUnlocked: false,
                unlockedAt: nil,
                category: .quiz
            ),
            Achievement(
                title: "Quiz Master",
                description: "Complete 50 quizzes",
                icon: "crown.fill",
                points: 250,
                isUnlocked: false,
                unlockedAt: nil,
                category: .quiz
            ),
            Achievement(
                title: "Perfectionist",
                description: "Maintain 90% accuracy over 50 questions",
                icon: "target",
                points: 200,
                isUnlocked: false,
                unlockedAt: nil,
                category: .accuracy
            ),
            Achievement(
                title: "Week Warrior",
                description: "Maintain a 7-day streak",
                icon: "flame.fill",
                points: 150,
                isUnlocked: false,
                unlockedAt: nil,
                category: .streak
            ),
            Achievement(
                title: "Consistency Champion",
                description: "Maintain a 30-day streak",
                icon: "trophy.fill",
                points: 500,
                isUnlocked: false,
                unlockedAt: nil,
                category: .streak
            ),
            Achievement(
                title: "Speed Demon",
                description: "Answer 10 questions in under 5 seconds each",
                icon: "bolt.fill",
                points: 300,
                isUnlocked: false,
                unlockedAt: nil,
                category: .speed
            ),
            Achievement(
                title: "Puzzle Solver",
                description: "Complete 5 different puzzle types",
                icon: "puzzlepiece.fill",
                points: 200,
                isUnlocked: false,
                unlockedAt: nil,
                category: .puzzle
            )
        ]
    }
    
    // MARK: - Activity Tracking
    private func generateRecentActivity() {
        // Generate sample recent activity
        recentActivity = [
            ActivityItem(
                title: "Completed Science Quiz",
                description: "Scored 85% on Advanced Science",
                timestamp: Date().addingTimeInterval(-3600),
                type: .quiz,
                points: 170
            ),
            ActivityItem(
                title: "New Achievement Unlocked",
                description: "Quiz Enthusiast - Complete 10 quizzes",
                timestamp: Date().addingTimeInterval(-7200),
                type: .achievement,
                points: 100
            ),
            ActivityItem(
                title: "Daily Challenge Completed",
                description: "Geography Challenge - 7 day streak!",
                timestamp: Date().addingTimeInterval(-86400),
                type: .dailyChallenge,
                points: 150
            ),
            ActivityItem(
                title: "Puzzle Completed",
                description: "Word Search - Memory Master",
                timestamp: Date().addingTimeInterval(-172800),
                type: .puzzle,
                points: 120
            )
        ]
    }
    
    func addActivity(_ item: ActivityItem) {
        recentActivity.insert(item, at: 0)
        
        // Keep only the most recent 20 items
        if recentActivity.count > 20 {
            recentActivity = Array(recentActivity.prefix(20))
        }
    }
    
    // MARK: - Statistics
    func getUserStatistics() -> UserStatistics? {
        return currentUser?.statistics
    }
    
    func getFormattedStatistics() -> [(String, String)] {
        guard let stats = currentUser?.statistics else { return [] }
        
        return [
            ("Total Score", "\(stats.totalScore)"),
            ("Quizzes Completed", "\(stats.completedQuizzes)"),
            ("Accuracy", String(format: "%.1f%%", stats.accuracy)),
            ("Current Streak", "\(stats.currentStreak) days"),
            ("Best Streak", "\(stats.bestStreak) days"),
            ("Time Played", formatTime(stats.totalTimeSpent))
        ]
    }
    
    private func formatTime(_ seconds: Int) -> String {
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
    
    // MARK: - Settings
    func updatePreferences(_ preferences: UserPreferences) {
        userService.updateUserPreferences(preferences)
    }
    
    func resetAccount() {
        userService.resetAccount()
        showOnboarding = true
        currentOnboardingStep = .welcome
        onboardingData = OnboardingData()
        achievements = []
        recentActivity = []
    }
    
    func signOut() {
        userService.signOut()
        showOnboarding = true
        currentOnboardingStep = .welcome
        onboardingData = OnboardingData()
        achievements = []
        recentActivity = []
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

// MARK: - Supporting Types
struct ActivityItem: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let timestamp: Date
    let type: ActivityType
    let points: Int
    
    var timeAgo: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: timestamp, relativeTo: Date())
    }
}

enum ActivityType {
    case quiz
    case puzzle
    case achievement
    case dailyChallenge
    case levelUp
    
    var icon: String {
        switch self {
        case .quiz:
            return "questionmark.circle.fill"
        case .puzzle:
            return "puzzlepiece.fill"
        case .achievement:
            return "star.fill"
        case .dailyChallenge:
            return "calendar.circle.fill"
        case .levelUp:
            return "arrow.up.circle.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .quiz:
            return Constants.Colors.primaryAccent
        case .puzzle:
            return Constants.Colors.secondaryAccent
        case .achievement:
            return .orange
        case .dailyChallenge:
            return .purple
        case .levelUp:
            return .blue
        }
    }
}
