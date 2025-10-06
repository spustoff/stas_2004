//
//  LeaderboardView.swift
//  QuizWorldRoad
//
//  Created by Вячеслав on 10/6/25.
//

import SwiftUI

struct LeaderboardView: View {
    @StateObject private var quizService = QuizService.shared
    @StateObject private var userService = UserService.shared
    @State private var selectedTab: LeaderboardTab = .global
    
    enum LeaderboardTab: String, CaseIterable {
        case global = "Global"
        case friends = "Friends"
        case achievements = "Achievements"
        
        var icon: String {
            switch self {
            case .global: return "globe"
            case .friends: return "person.2.fill"
            case .achievements: return "star.fill"
            }
        }
    }
    
    var body: some View {
        ZStack {
            Constants.Colors.background
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                leaderboardHeader
                
                // Tab Selector
                tabSelector
                
                // Content
                TabView(selection: $selectedTab) {
                    globalLeaderboard
                        .tag(LeaderboardTab.global)
                    
                    friendsLeaderboard
                        .tag(LeaderboardTab.friends)
                    
                    achievementsView
                        .tag(LeaderboardTab.achievements)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var leaderboardHeader: some View {
        VStack(spacing: Constants.Design.spacing) {
            Text("Leaderboard")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(Constants.Colors.textPrimary)
            
            // User's current rank card
            if let currentUser = userService.currentUser {
                UserRankCard(user: currentUser)
            }
        }
        .padding(Constants.Design.spacing)
    }
    
    private var tabSelector: some View {
        HStack(spacing: 0) {
            ForEach(LeaderboardTab.allCases, id: \.self) { tab in
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        selectedTab = tab
                    }
                }) {
                    VStack(spacing: 4) {
                        Image(systemName: tab.icon)
                            .font(.title3)
                        
                        Text(tab.rawValue)
                            .font(.caption)
                            .fontWeight(.medium)
                    }
                    .foregroundColor(selectedTab == tab ? Constants.Colors.primaryAccent : Constants.Colors.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Constants.Design.spacing)
                }
            }
        }
        .background(Constants.Colors.glassBackground)
        .cornerRadius(Constants.Design.cornerRadius)
        .padding(.horizontal, Constants.Design.spacing)
        .glassmorphism(opacity: 0.05)
    }
    
    private var globalLeaderboard: some View {
        ScrollView {
            LazyVStack(spacing: Constants.Design.smallSpacing) {
                ForEach(Array(quizService.leaderboard.enumerated()), id: \.element.id) { index, entry in
                    LeaderboardRow(entry: entry, rank: index + 1)
                }
            }
            .padding(Constants.Design.spacing)
        }
    }
    
    private var friendsLeaderboard: some View {
        VStack(spacing: Constants.Design.spacing) {
            Image(systemName: "person.2.fill")
                .font(.system(size: 60))
                .foregroundColor(Constants.Colors.textSecondary)
            
            Text("Connect with Friends")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(Constants.Colors.textPrimary)
            
            Text("Add friends to see how you compare!")
                .font(.body)
                .foregroundColor(Constants.Colors.textSecondary)
                .multilineTextAlignment(.center)
            
            Button(action: {
                // Add friends functionality
            }) {
                Text("Add Friends")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Constants.Colors.primaryAccent)
                    .cornerRadius(Constants.Design.cornerRadius)
            }
            .glassmorphism()
            
            Spacer()
        }
        .padding(Constants.Design.spacing)
    }
    
    private var achievementsView: some View {
        ScrollView {
            LazyVStack(spacing: Constants.Design.spacing) {
                // Unlocked Achievements
                if !(userService.currentUser?.achievements.isEmpty ?? true) {
                    AchievementSection(
                        title: "Unlocked Achievements",
                        achievements: userService.currentUser?.achievements ?? [],
                        isUnlocked: true
                    )
                }
                
                // Available Achievements
                AchievementSection(
                    title: "Available Achievements",
                    achievements: generateSampleAchievements(),
                    isUnlocked: false
                )
            }
            .padding(Constants.Design.spacing)
        }
    }
    
    private func generateSampleAchievements() -> [Achievement] {
        return [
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
                title: "Speed Demon",
                description: "Answer 10 questions in under 5 seconds each",
                icon: "bolt.fill",
                points: 300,
                isUnlocked: false,
                unlockedAt: nil,
                category: .speed
            ),
            Achievement(
                title: "Perfectionist",
                description: "Maintain 90% accuracy over 50 questions",
                icon: "target",
                points: 200,
                isUnlocked: false,
                unlockedAt: nil,
                category: .accuracy
            )
        ]
    }
}

struct UserRankCard: View {
    let user: User
    
    var body: some View {
        HStack(spacing: Constants.Design.spacing) {
            // Avatar
            Image(systemName: user.profile.avatar ?? "person.circle.fill")
                .font(.system(size: 50))
                .foregroundColor(Constants.Colors.primaryAccent)
            
            // User Info
            VStack(alignment: .leading, spacing: 4) {
                Text(user.displayName)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(Constants.Colors.textPrimary)
                
                Text("Level \(user.level)")
                    .font(.subheadline)
                    .foregroundColor(Constants.Colors.textSecondary)
                
                // Experience Bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Rectangle()
                            .fill(Constants.Colors.glassBackground)
                            .frame(height: 4)
                            .cornerRadius(2)
                        
                        Rectangle()
                            .fill(Constants.Colors.primaryAccent)
                            .frame(width: geometry.size.width * user.experienceProgress, height: 4)
                            .cornerRadius(2)
                    }
                }
                .frame(height: 4)
            }
            
            Spacer()
            
            // Stats
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(user.statistics.totalScore)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(Constants.Colors.primaryAccent)
                
                Text("Total Score")
                    .font(.caption)
                    .foregroundColor(Constants.Colors.textSecondary)
            }
        }
        .padding(Constants.Design.spacing)
        .glassmorphism()
    }
}

struct LeaderboardRow: View {
    let entry: LeaderboardEntry
    let rank: Int
    
    private var rankColor: Color {
        switch rank {
        case 1: return .yellow
        case 2: return .gray
        case 3: return Color(red: 0.8, green: 0.5, blue: 0.2) // Bronze
        default: return Constants.Colors.textSecondary
        }
    }
    
    private var rankIcon: String {
        switch rank {
        case 1: return "crown.fill"
        case 2: return "medal.fill"
        case 3: return "medal.fill"
        default: return "\(rank).circle.fill"
        }
    }
    
    var body: some View {
        HStack(spacing: Constants.Design.spacing) {
            // Rank
            HStack {
                Image(systemName: rankIcon)
                    .font(.title2)
                    .foregroundColor(rankColor)
                
                if rank > 3 {
                    Text("#\(rank)")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(Constants.Colors.textSecondary)
                }
            }
            .frame(width: 60, alignment: .leading)
            
            // User Info
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.displayName)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(entry.isCurrentUser ? Constants.Colors.primaryAccent : Constants.Colors.textPrimary)
                
                HStack(spacing: Constants.Design.smallSpacing) {
                    Text("\(entry.completedQuizzes) quizzes")
                        .font(.caption)
                        .foregroundColor(Constants.Colors.textSecondary)
                    
                    Text("•")
                        .font(.caption)
                        .foregroundColor(Constants.Colors.textSecondary)
                    
                    Text("\(entry.streak) day streak")
                        .font(.caption)
                        .foregroundColor(Constants.Colors.textSecondary)
                }
            }
            
            Spacer()
            
            // Score
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(entry.totalScore)")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(Constants.Colors.primaryAccent)
                
                Text(String(format: "%.1f%% avg", entry.averageScore))
                    .font(.caption)
                    .foregroundColor(Constants.Colors.textSecondary)
            }
        }
        .padding(Constants.Design.spacing)
        .background(
            entry.isCurrentUser ?
            Constants.Colors.primaryAccent.opacity(0.1) :
            Constants.Colors.glassBackground
        )
        .overlay(
            RoundedRectangle(cornerRadius: Constants.Design.cornerRadius)
                .stroke(
                    entry.isCurrentUser ? Constants.Colors.primaryAccent : Constants.Colors.glassBorder,
                    lineWidth: entry.isCurrentUser ? 2 : Constants.Design.borderWidth
                )
        )
        .cornerRadius(Constants.Design.cornerRadius)
    }
}

struct AchievementSection: View {
    let title: String
    let achievements: [Achievement]
    let isUnlocked: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: Constants.Design.spacing) {
            Text(title)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(Constants.Colors.textPrimary)
            
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: Constants.Design.spacing),
                GridItem(.flexible(), spacing: Constants.Design.spacing)
            ], spacing: Constants.Design.spacing) {
                ForEach(achievements) { achievement in
                    AchievementCard(achievement: achievement, isUnlocked: isUnlocked)
                }
            }
        }
    }
}

struct AchievementCard: View {
    let achievement: Achievement
    let isUnlocked: Bool
    
    var body: some View {
        VStack(spacing: Constants.Design.spacing) {
            // Icon
            Image(systemName: achievement.icon)
                .font(.system(size: 30))
                .foregroundColor(isUnlocked ? Color(hex: achievement.category.color) : Constants.Colors.textSecondary)
            
            // Title and Description
            VStack(spacing: 4) {
                Text(achievement.title)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(isUnlocked ? Constants.Colors.textPrimary : Constants.Colors.textSecondary)
                    .multilineTextAlignment(.center)
                
                Text(achievement.description)
                    .font(.caption)
                    .foregroundColor(Constants.Colors.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            
            // Points
            HStack(spacing: 4) {
                Image(systemName: "star.fill")
                    .font(.caption)
                Text("\(achievement.points) pts")
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .foregroundColor(Constants.Colors.primaryAccent)
        }
        .padding(Constants.Design.spacing)
        .frame(height: 140)
        .background(
            isUnlocked ?
            Constants.Colors.glassBackground :
            Constants.Colors.glassBackground.opacity(0.5)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Constants.Design.cornerRadius)
                .stroke(
                    isUnlocked ? Color(hex: achievement.category.color) : Constants.Colors.glassBorder,
                    lineWidth: Constants.Design.borderWidth
                )
        )
        .cornerRadius(Constants.Design.cornerRadius)
        .opacity(isUnlocked ? 1.0 : 0.6)
    }
}

#Preview {
    LeaderboardView()
}
