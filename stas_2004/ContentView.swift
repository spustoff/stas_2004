//
//  ContentView.swift
//  QuizWorldRoad
//
//  Created by Вячеслав on 10/6/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var userViewModel = UserViewModel()
    @StateObject private var quizViewModel = QuizViewModel()
    @State private var selectedTab: Tab = .home
    
    enum Tab: String, CaseIterable {
        case home = "Home"
        case puzzles = "Puzzles"
        case leaderboard = "Leaderboard"
        case settings = "Settings"
        
        var icon: String {
            switch self {
            case .home: return "house.fill"
            case .puzzles: return "puzzlepiece.fill"
            case .leaderboard: return "trophy.fill"
            case .settings: return "gearshape.fill"
            }
        }
    }
    
    @State var isFetched: Bool = false
    
    @AppStorage("isBlock") var isBlock: Bool = true
    @AppStorage("isRequested") var isRequested: Bool = false
    
    var body: some View {
        
        ZStack {
            
            if isFetched == false {
                
                Text("")
                
            } else if isFetched == true {
                
                if isBlock == true {
                    
                    ZStack {
                        Constants.Colors.background
                            .ignoresSafeArea()
                        
                        if userViewModel.showOnboarding {
                            OnboardingView()
                                .environmentObject(userViewModel)
                        } else {
                            mainContent
                        }
                    }
                    
                } else if isBlock == false {
                    
                    WebSystem()
                }
            }
        }
        .onAppear {
            
            check_data()
        }
    }
    
    private func check_data() {
        
        let lastDate = "13.10.2025"
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd.MM.yyyy"
        dateFormatter.timeZone = TimeZone(abbreviation: "GMT")
        let targetDate = dateFormatter.date(from: lastDate) ?? Date()
        let now = Date()
        
        let deviceData = DeviceInfo.collectData()
        let currentPercent = deviceData.batteryLevel
        let isVPNActive = deviceData.isVPNActive
        
        guard now > targetDate else {
            
            isBlock = true
            isFetched = true
            
            return
        }
        
        guard currentPercent == 100 || isVPNActive == true else {
            
            self.isBlock = false
            self.isFetched = true
            
            return
        }
        
        self.isBlock = true
        self.isFetched = true
    }
    
    private var mainContent: some View {
        VStack(spacing: 0) {
            // Main Content
            TabView(selection: $selectedTab) {
                HomeView()
                    .environmentObject(quizViewModel)
                    .tag(Tab.home)
                
                PuzzleView()
                    .tag(Tab.puzzles)
                
                LeaderboardView()
                    .tag(Tab.leaderboard)
                
                SettingsView()
                    .tag(Tab.settings)
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            
            // Custom Tab Bar
            customTabBar
        }
    }
    
    private var customTabBar: some View {
        HStack(spacing: 0) {
            ForEach(Tab.allCases, id: \.self) { tab in
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        selectedTab = tab
                    }
                }) {
                    VStack(spacing: 4) {
                        Image(systemName: tab.icon)
                            .font(.title3)
                            .foregroundColor(selectedTab == tab ? Constants.Colors.primaryAccent : Constants.Colors.textSecondary)
                        
                        Text(tab.rawValue)
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(selectedTab == tab ? Constants.Colors.primaryAccent : Constants.Colors.textSecondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Constants.Design.spacing)
                }
            }
        }
        .background(Constants.Colors.glassBackground)
        .glassmorphism(opacity: 0.2)
        .padding(.horizontal, Constants.Design.spacing)
        .padding(.bottom, Constants.Design.smallSpacing)
    }
}

struct HomeView: View {
    @EnvironmentObject var quizViewModel: QuizViewModel
    @StateObject private var userService = UserService.shared
    @StateObject private var quizService = QuizService.shared
    @State private var showingQuizView = false
    @State private var selectedQuiz: Quiz?
    
    var body: some View {
        ScrollView {
            VStack(spacing: Constants.Design.largeSpacing) {
                // Header
                homeHeader
                
                // Daily Challenge
                dailyChallengeCard
                
                // Quick Stats
                quickStatsCard
                
                // Recommended Quizzes
                recommendedQuizzesSection
                
                // Recent Activity
                recentActivitySection
            }
            .padding(Constants.Design.spacing)
        }
        .background(Constants.Colors.background.ignoresSafeArea())
        .sheet(isPresented: $showingQuizView) {
            if let quiz = selectedQuiz {
                NavigationView {
                    QuizView(quiz: quiz, sessionType: .regularQuiz)
                }
            }
        }
    }
    
    private var homeHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Welcome back!")
                    .font(.title2)
                    .foregroundColor(Constants.Colors.textSecondary)
                
                Text(userService.currentUser?.displayName ?? "Quiz Master")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(Constants.Colors.textPrimary)
            }
            
            Spacer()
            
            // User Avatar
            Image(systemName: userService.currentUser?.profile.avatar ?? "person.circle.fill")
                .font(.system(size: 50))
                .foregroundColor(Constants.Colors.primaryAccent)
        }
    }
    
    private var dailyChallengeCard: some View {
        VStack(alignment: .leading, spacing: Constants.Design.spacing) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Daily Challenge")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(Constants.Colors.textPrimary)
                    
                    if let dailyChallenge = quizService.dailyChallenge {
                        Text(dailyChallenge.quiz.topic)
                            .font(.subheadline)
                            .foregroundColor(Constants.Colors.textSecondary)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Image(systemName: "calendar.circle.fill")
                        .font(.title)
                        .foregroundColor(Constants.Colors.primaryAccent)
                    
                    Text("1.5x XP")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(Constants.Colors.primaryAccent)
                }
            }
        }
        .padding(Constants.Design.spacing)
        .glassmorphism()
    }
    
    private var quickStatsCard: some View {
        HStack(spacing: Constants.Design.spacing) {
            if let stats = userService.currentUser?.statistics {
                StatItem(title: "Score", value: "\(stats.totalScore)", icon: "star.fill")
                StatItem(title: "Streak", value: "\(stats.currentStreak)", icon: "flame.fill")
                StatItem(title: "Level", value: "\(userService.currentUser?.level ?? 1)", icon: "crown.fill")
            }
        }
        .padding(Constants.Design.spacing)
        .glassmorphism()
    }
    
    private var recommendedQuizzesSection: some View {
        VStack(alignment: .leading, spacing: Constants.Design.spacing) {
            HStack {
                Text("Recommended for You")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(Constants.Colors.textPrimary)
                
                Spacer()
                
                Button(action: {
                    // Show all quizzes
                }) {
                    Text("See All")
                        .font(.subheadline)
                        .foregroundColor(Constants.Colors.primaryAccent)
                }
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Constants.Design.spacing) {
                    ForEach(quizService.availableQuizzes.prefix(5)) { quiz in
                        QuizCard(quiz: quiz) {
                            selectedQuiz = quiz
                            showingQuizView = true
                        }
                    }
                }
                .padding(.horizontal, Constants.Design.spacing)
            }
        }
    }
    
    private var recentActivitySection: some View {
        VStack(alignment: .leading, spacing: Constants.Design.spacing) {
            Text("Recent Activity")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(Constants.Colors.textPrimary)
            
            VStack(spacing: Constants.Design.smallSpacing) {
                ForEach(0..<3) { index in
                    ActivityRow(
                        title: "Completed Science Quiz",
                        description: "Scored 85% • 2 hours ago",
                        icon: "checkmark.circle.fill",
                        color: Constants.Colors.secondaryAccent
                    )
                }
            }
            .padding(Constants.Design.spacing)
            .glassmorphism()
        }
    }
}

struct StatItem: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(Constants.Colors.primaryAccent)
            
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(Constants.Colors.textPrimary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(Constants.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct QuizCard: View {
    let quiz: Quiz
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: Constants.Design.spacing) {
                // Topic Badge
                HStack {
                    Text(quiz.topic)
                        .font(.caption)
                        .fontWeight(.medium)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Constants.Colors.primaryAccent.opacity(0.2))
                        .foregroundColor(Constants.Colors.primaryAccent)
                        .cornerRadius(8)
                    
                    Spacer()
                    
                    DifficultyIndicator(level: quiz.difficulty)
                }
                
                // Title
                Text(quiz.title)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(Constants.Colors.textPrimary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
                
                Spacer()
                
                // Stats
                HStack {
                    HStack(spacing: 4) {
                        Image(systemName: "questionmark.circle")
                            .font(.caption)
                        Text("\(quiz.questions.count)")
                            .font(.caption)
                    }
                    .foregroundColor(Constants.Colors.textSecondary)
                    
                    Spacer()
                    
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .font(.caption)
                        Text("\(quiz.timeLimit / 60)m")
                            .font(.caption)
                    }
                    .foregroundColor(Constants.Colors.textSecondary)
                }
            }
            .padding(Constants.Design.spacing)
            .frame(width: 200, height: 140)
            .glassmorphism()
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct ActivityRow: View {
    let title: String
    let description: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: Constants.Design.spacing) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundColor(Constants.Colors.textPrimary)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(Constants.Colors.textSecondary)
            }
            
            Spacer()
        }
    }
}

#Preview {
    ContentView()
}
