//
//  SettingsView.swift
//  QuizWorldRoad
//
//  Created by Вячеслав on 10/6/25.
//

import SwiftUI

struct SettingsView: View {
    @StateObject private var userService = UserService.shared
    @StateObject private var userViewModel = UserViewModel()
    @State private var showingResetAlert = false
    @State private var showingSignOutAlert = false
    
    var body: some View {
        ZStack {
            Constants.Colors.background
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: Constants.Design.largeSpacing) {
                    // Header
                    settingsHeader
                    
                    // User Profile Section
                    if let user = userService.currentUser {
                        userProfileSection(user)
                    }
                    
                    // Preferences Section
                    preferencesSection
                    
                    // Statistics Section
                    statisticsSection
                }
                .padding(Constants.Design.spacing)
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarTitleDisplayMode(.inline)
        .alert("Reset Account", isPresented: $showingResetAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                userViewModel.resetAccount()
            }
        } message: {
            Text("This will permanently delete all your progress, achievements, and settings. This action cannot be undone.")
        }
        .alert("Sign Out", isPresented: $showingSignOutAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Sign Out", role: .destructive) {
                userViewModel.signOut()
            }
        } message: {
            Text("Are you sure you want to sign out? Your progress will be saved.")
        }
    }
    
    private var settingsHeader: some View {
        HStack {
            Text("Settings")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(Constants.Colors.textPrimary)
            
            Spacer()
            
            Image(systemName: "gearshape.fill")
                .font(.title2)
                .foregroundColor(Constants.Colors.primaryAccent)
        }
    }
    
    private func userProfileSection(_ user: User) -> some View {
        VStack(alignment: .leading, spacing: Constants.Design.spacing) {
            sectionHeader("Profile", icon: "person.circle.fill")
            
            VStack(spacing: Constants.Design.spacing) {
                // User Avatar and Info
                HStack(spacing: Constants.Design.spacing) {
                    Image(systemName: user.profile.avatar ?? "person.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(Constants.Colors.primaryAccent)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(user.displayName)
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(Constants.Colors.textPrimary)
                        
                        if !user.isGuest, let email = user.email {
                            Text(email)
                                .font(.subheadline)
                                .foregroundColor(Constants.Colors.textSecondary)
                        }
                        
                        Text("Level \(user.level)")
                            .font(.subheadline)
                            .foregroundColor(Constants.Colors.primaryAccent)
                    }
                    
                    Spacer()
                }
                
                // Experience Progress
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("Experience")
                            .font(.caption)
                            .foregroundColor(Constants.Colors.textSecondary)
                        
                        Spacer()
                        
                        Text("\(user.statistics.totalScore) XP")
                            .font(.caption)
                            .foregroundColor(Constants.Colors.textSecondary)
                    }
                    
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            Rectangle()
                                .fill(Constants.Colors.glassBackground)
                                .frame(height: 8)
                                .cornerRadius(4)
                            
                            Rectangle()
                                .fill(Constants.Colors.primaryAccent)
                                .frame(width: geometry.size.width * user.experienceProgress, height: 8)
                                .cornerRadius(4)
                        }
                    }
                    .frame(height: 8)
                }
            }
            .padding(Constants.Design.spacing)
            .glassmorphism()
        }
    }
    
    private var preferencesSection: some View {
        VStack(alignment: .leading, spacing: Constants.Design.spacing) {
            sectionHeader("Preferences", icon: "slider.horizontal.3")
            
            VStack(spacing: 0) {
                SettingsToggleRow(
                    title: "Sound Effects",
                    icon: "speaker.wave.2.fill",
                    isOn: $userService.soundEnabled
                )
                
                Divider()
                    .background(Constants.Colors.glassBorder)
                
                SettingsToggleRow(
                    title: "Push Notifications",
                    icon: "bell.fill",
                    isOn: $userService.notificationsEnabled
                )
                
                Divider()
                    .background(Constants.Colors.glassBorder)
                
                SettingsToggleRow(
                    title: "Dark Mode",
                    icon: "moon.fill",
                    isOn: $userService.darkModeEnabled
                )
            }
            .glassmorphism()
        }
    }
    
    private var statisticsSection: some View {
        VStack(alignment: .leading, spacing: Constants.Design.spacing) {
            sectionHeader("Statistics", icon: "chart.bar.fill")
            
            if let stats = userService.currentUser?.statistics {
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: Constants.Design.spacing) {
                    StatCard(title: "Total Score", value: "\(stats.totalScore)", icon: "star.fill")
                    StatCard(title: "Quizzes", value: "\(stats.completedQuizzes)", icon: "questionmark.circle.fill")
                    StatCard(title: "Accuracy", value: String(format: "%.1f%%", stats.accuracy), icon: "target")
                    StatCard(title: "Streak", value: "\(stats.currentStreak)", icon: "flame.fill")
                }
            }
        }
    }
    
    private var accountSection: some View {
        VStack(alignment: .leading, spacing: Constants.Design.spacing) {
            sectionHeader("Account", icon: "person.crop.circle")
            
            VStack(spacing: 0) {
                SettingsActionRow(
                    title: "Edit Profile",
                    icon: "pencil.circle.fill",
                    action: {
                        // Edit profile action
                    }
                )
                
                Divider()
                    .background(Constants.Colors.glassBorder)
                
                SettingsActionRow(
                    title: "Privacy Policy",
                    icon: "hand.raised.fill",
                    action: {
                        // Privacy policy action
                    }
                )
                
                Divider()
                    .background(Constants.Colors.glassBorder)
                
                SettingsActionRow(
                    title: "Terms of Service",
                    icon: "doc.text.fill",
                    action: {
                        // Terms of service action
                    }
                )
                
                Divider()
                    .background(Constants.Colors.glassBorder)
                
                SettingsActionRow(
                    title: "Reset Account",
                    icon: "arrow.clockwise.circle.fill",
                    textColor: .orange,
                    action: {
                        showingResetAlert = true
                    }
                )
                
                if !userService.isGuestUser {
                    Divider()
                        .background(Constants.Colors.glassBorder)
                    
                    SettingsActionRow(
                        title: "Sign Out",
                        icon: "rectangle.portrait.and.arrow.right.fill",
                        textColor: .red,
                        action: {
                            showingSignOutAlert = true
                        }
                    )
                }
            }
            .glassmorphism()
        }
    }
    
    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: Constants.Design.spacing) {
            sectionHeader("About", icon: "info.circle.fill")
            
            VStack(spacing: Constants.Design.spacing) {
                HStack {
                    Image(systemName: "brain.head.profile")
                        .font(.system(size: 40))
                        .foregroundColor(Constants.Colors.primaryAccent)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("QuizWorldRoad")
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundColor(Constants.Colors.textPrimary)
                        
                        Text("Version 1.0.0")
                            .font(.subheadline)
                            .foregroundColor(Constants.Colors.textSecondary)
                        
                        Text("Your journey to knowledge and fun!")
                            .font(.caption)
                            .foregroundColor(Constants.Colors.textSecondary)
                    }
                    
                    Spacer()
                }
                
                VStack(spacing: Constants.Design.smallSpacing) {
                    SettingsActionRow(
                        title: "Rate App",
                        icon: "star.fill",
                        action: {
                            // Rate app action
                        }
                    )
                    
                    Divider()
                        .background(Constants.Colors.glassBorder)
                    
                    SettingsActionRow(
                        title: "Contact Support",
                        icon: "envelope.fill",
                        action: {
                            // Contact support action
                        }
                    )
                }
            }
            .padding(Constants.Design.spacing)
            .glassmorphism()
        }
    }
    
    private func sectionHeader(_ title: String, icon: String) -> some View {
        HStack(spacing: Constants.Design.smallSpacing) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(Constants.Colors.primaryAccent)
            
            Text(title)
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(Constants.Colors.textPrimary)
        }
    }
}

struct SettingsToggleRow: View {
    let title: String
    let icon: String
    @Binding var isOn: Bool
    
    var body: some View {
        HStack(spacing: Constants.Design.spacing) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(Constants.Colors.primaryAccent)
                .frame(width: 24)
            
            Text(title)
                .font(.body)
                .foregroundColor(Constants.Colors.textPrimary)
            
            Spacer()
            
            Toggle("", isOn: $isOn)
                .toggleStyle(SwitchToggleStyle())
                .accentColor(Constants.Colors.primaryAccent)
        }
        .padding(Constants.Design.spacing)
    }
}

struct SettingsActionRow: View {
    let title: String
    let icon: String
    var textColor: Color = Constants.Colors.textPrimary
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: Constants.Design.spacing) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(textColor == Constants.Colors.textPrimary ? Constants.Colors.primaryAccent : textColor)
                    .frame(width: 24)
                
                Text(title)
                    .font(.body)
                    .foregroundColor(textColor)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(Constants.Colors.textSecondary)
            }
            .padding(Constants.Design.spacing)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(spacing: Constants.Design.smallSpacing) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(Constants.Colors.primaryAccent)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(Constants.Colors.textPrimary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(Constants.Colors.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(height: 100)
        .frame(maxWidth: .infinity)
        .glassmorphism()
    }
}

#Preview {
    SettingsView()
}
