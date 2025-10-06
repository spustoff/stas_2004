//
//  OnboardingView.swift
//  QuizWorldRoad
//
//  Created by Вячеслав on 10/6/25.
//

import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @State private var currentStep: UserViewModel.OnboardingStep = .welcome
    
    var body: some View {
        ZStack {
            Constants.Colors.background
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Progress Indicator
                progressIndicator
                
                // Content
                TabView(selection: $currentStep) {
                    WelcomeStepView()
                        .environmentObject(userViewModel)
                        .tag(UserViewModel.OnboardingStep.welcome)
                    
                    PersonalizationStepView()
                        .environmentObject(userViewModel)
                        .tag(UserViewModel.OnboardingStep.personalization)
                    
                    WalkthroughStepView()
                        .environmentObject(userViewModel)
                        .tag(UserViewModel.OnboardingStep.walkthrough)
                    
                    CompletionStepView()
                        .environmentObject(userViewModel)
                        .tag(UserViewModel.OnboardingStep.completion)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.3), value: currentStep)
                
                // Navigation Buttons
                navigationButtons
            }
        }
        .onReceive(userViewModel.$currentOnboardingStep) { step in
            currentStep = step
        }
    }
    
    private var progressIndicator: some View {
        HStack(spacing: 8) {
            ForEach(Array(UserViewModel.OnboardingStep.allCases.enumerated()), id: \.element) { index, step in
                Circle()
                    .fill(
                        index <= UserViewModel.OnboardingStep.allCases.firstIndex(of: currentStep) ?? 0 ?
                        Constants.Colors.primaryAccent : Constants.Colors.glassBackground
                    )
                    .frame(width: 8, height: 8)
                    .animation(.easeInOut(duration: 0.3), value: currentStep)
            }
        }
        .padding(.top, Constants.Design.largeSpacing)
        .padding(.bottom, Constants.Design.spacing)
    }
    
    private var navigationButtons: some View {
        HStack(spacing: Constants.Design.spacing) {
            // Back Button
            if currentStep != .welcome {
                Button(action: {
                    userViewModel.previousOnboardingStep()
                }) {
                    Text("Back")
                        .font(.headline)
                        .foregroundColor(Constants.Colors.textPrimary)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Constants.Colors.glassBackground)
                        .cornerRadius(Constants.Design.cornerRadius)
                }
                .glassmorphism()
            }
            
            // Next/Complete Button
            Button(action: {
                if currentStep == .completion {
                    userViewModel.completeOnboarding()
                } else {
                    userViewModel.nextOnboardingStep()
                }
            }) {
                Text(currentStep == .completion ? "Get Started" : "Next")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Constants.Colors.primaryAccent)
                    .cornerRadius(Constants.Design.cornerRadius)
            }
            .glassmorphism()
        }
        .padding(Constants.Design.spacing)
    }
}

struct WelcomeStepView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    
    var body: some View {
        VStack(spacing: Constants.Design.largeSpacing) {
            Spacer()
            
            // App Icon/Logo
            VStack(spacing: Constants.Design.spacing) {
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 100))
                    .foregroundColor(Constants.Colors.primaryAccent)
                
                Text("QuizWorldRoad")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(Constants.Colors.textPrimary)
                
                Text("Your journey to knowledge and fun begins here!")
                    .font(.title3)
                    .foregroundColor(Constants.Colors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Constants.Design.spacing)
            }
            
            Spacer()
            
            // Features Preview
            VStack(spacing: Constants.Design.spacing) {
                FeatureRow(
                    icon: "questionmark.circle.fill",
                    title: "Dynamic Quizzes",
                    description: "Personalized quizzes that adapt to your interests"
                )
                
                FeatureRow(
                    icon: "puzzlepiece.fill",
                    title: "Brain Puzzles",
                    description: "Challenge your mind with engaging puzzles"
                )
                
                FeatureRow(
                    icon: "trophy.fill",
                    title: "Compete & Achieve",
                    description: "Climb leaderboards and unlock achievements"
                )
            }
            .padding(Constants.Design.spacing)
            .glassmorphism()
            
            Spacer()
            
            // Skip Option
            Button(action: {
                userViewModel.skipOnboarding()
            }) {
                Text("Continue as Guest")
                    .font(.subheadline)
                    .foregroundColor(Constants.Colors.textSecondary)
            }
        }
        .padding(Constants.Design.spacing)
    }
}

struct PersonalizationStepView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @State private var userName: String = ""
    @State private var userEmail: String = ""
    @State private var isGuest: Bool = false
    @State private var selectedTopics: Set<String> = []
    @State private var difficultyLevel: Int = 1
    
    var body: some View {
        ScrollView {
            VStack(spacing: Constants.Design.largeSpacing) {
                // Header
                VStack(spacing: Constants.Design.spacing) {
                    Text("Personalize Your Experience")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(Constants.Colors.textPrimary)
                        .multilineTextAlignment(.center)
                    
                    Text("Help us customize your quiz journey")
                        .font(.body)
                        .foregroundColor(Constants.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                }
                
                // Account Setup
                VStack(alignment: .leading, spacing: Constants.Design.spacing) {
                    Text("Account Setup")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(Constants.Colors.textPrimary)
                    
                    VStack(spacing: Constants.Design.spacing) {
                        // Guest Toggle
                        HStack {
                            Text("Continue as Guest")
                                .font(.body)
                                .foregroundColor(Constants.Colors.textPrimary)
                            
                            Spacer()
                            
                            Toggle("", isOn: $isGuest)
                                .toggleStyle(SwitchToggleStyle())
                                .accentColor(Constants.Colors.primaryAccent)
                        }
                        
                        if !isGuest {
                            // Name Field
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Name")
                                    .font(.subheadline)
                                    .foregroundColor(Constants.Colors.textSecondary)
                                
                                TextField("Enter your name", text: $userName)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                            }
                            
                            // Email Field
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Email (Optional)")
                                    .font(.subheadline)
                                    .foregroundColor(Constants.Colors.textSecondary)
                                
                                TextField("Enter your email", text: $userEmail)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                                    .keyboardType(.emailAddress)
                                    .autocapitalization(.none)
                            }
                        } else {
                            // Guest Name Field
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Display Name")
                                    .font(.subheadline)
                                    .foregroundColor(Constants.Colors.textSecondary)
                                
                                TextField("Guest User", text: $userName)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                            }
                        }
                    }
                    .padding(Constants.Design.spacing)
                    .glassmorphism()
                }
                
                // Topic Selection
                VStack(alignment: .leading, spacing: Constants.Design.spacing) {
                    Text("Choose Your Interests")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(Constants.Colors.textPrimary)
                    
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: Constants.Design.smallSpacing) {
                        ForEach(Constants.availableTopics, id: \.self) { topic in
                            TopicSelectionCard(
                                topic: topic,
                                isSelected: selectedTopics.contains(topic)
                            ) {
                                if selectedTopics.contains(topic) {
                                    selectedTopics.remove(topic)
                                } else {
                                    selectedTopics.insert(topic)
                                }
                            }
                        }
                    }
                    .padding(Constants.Design.spacing)
                    .glassmorphism()
                }
                
                // Difficulty Selection
                VStack(alignment: .leading, spacing: Constants.Design.spacing) {
                    Text("Difficulty Level")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(Constants.Colors.textPrimary)
                    
                    VStack(spacing: Constants.Design.smallSpacing) {
                        ForEach(Array(Constants.difficultyLevels.enumerated()), id: \.offset) { index, level in
                            DifficultySelectionRow(
                                level: level,
                                index: index + 1,
                                isSelected: difficultyLevel == index + 1
                            ) {
                                difficultyLevel = index + 1
                            }
                        }
                    }
                    .padding(Constants.Design.spacing)
                    .glassmorphism()
                }
            }
            .padding(Constants.Design.spacing)
        }
        .onChange(of: userName) { _ in updateUserData() }
        .onChange(of: userEmail) { _ in updateUserData() }
        .onChange(of: isGuest) { _ in updateUserData() }
        .onChange(of: selectedTopics) { _ in updateUserData() }
        .onChange(of: difficultyLevel) { _ in updateUserData() }
        .onAppear {
            loadCurrentData()
        }
    }
    
    private func loadCurrentData() {
        userName = userViewModel.onboardingData.userName
        userEmail = userViewModel.onboardingData.email ?? ""
        isGuest = userViewModel.onboardingData.isGuest
        selectedTopics = Set(userViewModel.onboardingData.selectedTopics)
        difficultyLevel = userViewModel.onboardingData.difficultyLevel
    }
    
    private func updateUserData() {
        userViewModel.updateUserName(userName)
        userViewModel.updateUserEmail(userEmail)
        userViewModel.toggleGuestMode(isGuest)
        userViewModel.updateSelectedTopics(Array(selectedTopics))
        userViewModel.updateDifficultyLevel(difficultyLevel)
    }
}

struct WalkthroughStepView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    @State private var currentFeature = 0
    
    private let features = [
        WalkthroughFeature(
            icon: "house.fill",
            title: "Home Dashboard",
            description: "Track your progress, take daily challenges, and see personalized quiz recommendations all in one place."
        ),
        WalkthroughFeature(
            icon: "questionmark.circle.fill",
            title: "Smart Quizzes",
            description: "Answer questions across multiple topics with real-time feedback and detailed explanations."
        ),
        WalkthroughFeature(
            icon: "puzzlepiece.fill",
            title: "Brain Puzzles",
            description: "Challenge yourself with word searches, memory games, math problems, and more cognitive puzzles."
        ),
        WalkthroughFeature(
            icon: "trophy.fill",
            title: "Compete & Achieve",
            description: "Climb global leaderboards, unlock achievements, and maintain your daily streak."
        )
    ]
    
    var body: some View {
        VStack(spacing: Constants.Design.largeSpacing) {
            // Header
            VStack(spacing: Constants.Design.spacing) {
                Text("Let's Take a Tour")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(Constants.Colors.textPrimary)
                
                Text("Discover all the amazing features")
                    .font(.body)
                    .foregroundColor(Constants.Colors.textSecondary)
            }
            
            Spacer()
            
            // Feature Showcase
            TabView(selection: $currentFeature) {
                ForEach(Array(features.enumerated()), id: \.offset) { index, feature in
                    FeatureShowcaseCard(feature: feature)
                        .tag(index)
                }
            }
            .tabViewStyle(PageTabViewStyle())
            .frame(height: 400)
            
            // Feature Indicators
            HStack(spacing: 8) {
                ForEach(0..<features.count, id: \.self) { index in
                    Circle()
                        .fill(index == currentFeature ? Constants.Colors.primaryAccent : Constants.Colors.glassBackground)
                        .frame(width: 8, height: 8)
                        .animation(.easeInOut(duration: 0.3), value: currentFeature)
                }
            }
            
            Spacer()
        }
        .padding(Constants.Design.spacing)
    }
}

struct CompletionStepView: View {
    @EnvironmentObject var userViewModel: UserViewModel
    
    var body: some View {
        VStack(spacing: Constants.Design.largeSpacing) {
            Spacer()
            
            // Success Animation
            VStack(spacing: Constants.Design.spacing) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 100))
                    .foregroundColor(Constants.Colors.secondaryAccent)
                
                Text("You're All Set!")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(Constants.Colors.textPrimary)
                
                Text("Ready to start your quiz adventure?")
                    .font(.title3)
                    .foregroundColor(Constants.Colors.textSecondary)
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
            
            // Summary Card
            VStack(spacing: Constants.Design.spacing) {
                Text("Your Profile")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(Constants.Colors.textPrimary)
                
                VStack(spacing: Constants.Design.smallSpacing) {
                    HStack {
                        Text("Name:")
                            .foregroundColor(Constants.Colors.textSecondary)
                        Spacer()
                        Text(userViewModel.onboardingData.userName.isEmpty ? "Guest User" : userViewModel.onboardingData.userName)
                            .foregroundColor(Constants.Colors.textPrimary)
                    }
                    
                    HStack {
                        Text("Topics:")
                            .foregroundColor(Constants.Colors.textSecondary)
                        Spacer()
                        Text("\(userViewModel.onboardingData.selectedTopics.count) selected")
                            .foregroundColor(Constants.Colors.textPrimary)
                    }
                    
                    HStack {
                        Text("Difficulty:")
                            .foregroundColor(Constants.Colors.textSecondary)
                        Spacer()
                        Text(Constants.difficultyLevels[userViewModel.onboardingData.difficultyLevel - 1])
                            .foregroundColor(Constants.Colors.textPrimary)
                    }
                }
            }
            .padding(Constants.Design.spacing)
            .glassmorphism()
            
            Spacer()
        }
        .padding(Constants.Design.spacing)
    }
}

// MARK: - Supporting Views

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: Constants.Design.spacing) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(Constants.Colors.primaryAccent)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(Constants.Colors.textPrimary)
                
                Text(description)
                    .font(.subheadline)
                    .foregroundColor(Constants.Colors.textSecondary)
            }
            
            Spacer()
        }
    }
}

struct TopicSelectionCard: View {
    let topic: String
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            Text(topic)
                .font(.body)
                .fontWeight(.medium)
                .foregroundColor(isSelected ? .white : Constants.Colors.textPrimary)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    isSelected ? Constants.Colors.primaryAccent : Constants.Colors.glassBackground
                )
                .overlay(
                    RoundedRectangle(cornerRadius: Constants.Design.cornerRadius)
                        .stroke(
                            isSelected ? Constants.Colors.primaryAccent : Constants.Colors.glassBorder,
                            lineWidth: Constants.Design.borderWidth
                        )
                )
                .cornerRadius(Constants.Design.cornerRadius)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct DifficultySelectionRow: View {
    let level: String
    let index: Int
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: Constants.Design.spacing) {
                // Difficulty Indicator
                HStack(spacing: 2) {
                    ForEach(1...5, id: \.self) { dotIndex in
                        Circle()
                            .fill(dotIndex <= index ? Constants.Colors.primaryAccent : Constants.Colors.glassBackground)
                            .frame(width: 8, height: 8)
                    }
                }
                
                Text(level)
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundColor(Constants.Colors.textPrimary)
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title3)
                        .foregroundColor(Constants.Colors.primaryAccent)
                }
            }
            .padding(Constants.Design.spacing)
            .background(
                isSelected ? Constants.Colors.primaryAccent.opacity(0.1) : Constants.Colors.glassBackground
            )
            .overlay(
                RoundedRectangle(cornerRadius: Constants.Design.cornerRadius)
                    .stroke(
                        isSelected ? Constants.Colors.primaryAccent : Constants.Colors.glassBorder,
                        lineWidth: Constants.Design.borderWidth
                    )
            )
            .cornerRadius(Constants.Design.cornerRadius)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct WalkthroughFeature {
    let icon: String
    let title: String
    let description: String
}

struct FeatureShowcaseCard: View {
    let feature: WalkthroughFeature
    
    var body: some View {
        VStack(spacing: Constants.Design.largeSpacing) {
            // Icon
            Image(systemName: feature.icon)
                .font(.system(size: 80))
                .foregroundColor(Constants.Colors.primaryAccent)
            
            // Content
            VStack(spacing: Constants.Design.spacing) {
                Text(feature.title)
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(Constants.Colors.textPrimary)
                    .multilineTextAlignment(.center)
                
                Text(feature.description)
                    .font(.body)
                    .foregroundColor(Constants.Colors.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(nil)
            }
        }
        .padding(Constants.Design.largeSpacing)
        .glassmorphism()
    }
}

#Preview {
    OnboardingView()
        .environmentObject(UserViewModel())
}
