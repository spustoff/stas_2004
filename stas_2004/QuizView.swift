//
//  QuizView.swift
//  QuizWorldRoad
//
//  Created by Вячеслав on 10/6/25.
//

import SwiftUI

struct QuizView: View {
    @StateObject private var viewModel = QuizViewModel()
    @Environment(\.dismiss) private var dismiss
    
    let quiz: Quiz
    let sessionType: SessionType
    
    var body: some View {
        ZStack {
            // Background
            Constants.Colors.background
                .ignoresSafeArea()
            
            if viewModel.isQuizCompleted {
                QuizResultView(result: viewModel.quizResult!)
            } else {
                quizContent
            }
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.startQuiz(quiz, type: sessionType)
        }
    }
    
    private var quizContent: some View {
        VStack(spacing: Constants.Design.spacing) {
            // Header
            quizHeader
            
            // Progress Bar
            progressBar
            
            // Question Card
            if let question = viewModel.currentQuestion {
                QuestionCard(
                    question: question,
                    selectedAnswerIndex: viewModel.selectedAnswerIndex,
                    showExplanation: viewModel.showExplanation,
                    onAnswerSelected: viewModel.selectAnswer
                )
            }
            
            Spacer()
            
            // Bottom Controls
            bottomControls
        }
        .padding(Constants.Design.spacing)
    }
    
    private var quizHeader: some View {
        HStack {
            Button(action: {
                dismiss()
            }) {
                Image(systemName: "xmark.circle.fill")
                    .font(.title2)
                    .foregroundColor(Constants.Colors.textSecondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("Score: \(viewModel.score)")
                    .font(.headline)
                    .foregroundColor(Constants.Colors.primaryAccent)
                
                if viewModel.timeRemaining > 0 {
                    HStack(spacing: 4) {
                        Image(systemName: "clock.fill")
                            .font(.caption)
                        Text("\(viewModel.timeRemaining)s")
                            .font(.caption)
                            .monospacedDigit()
                    }
                    .foregroundColor(viewModel.timeRemaining <= 10 ? .red : Constants.Colors.textSecondary)
                }
            }
        }
    }
    
    private var progressBar: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Question \(viewModel.currentQuestionIndex + 1) of \(quiz.questions.count)")
                    .font(.subheadline)
                    .foregroundColor(Constants.Colors.textSecondary)
                
                Spacer()
                
                Text(quiz.topic)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Constants.Colors.primaryAccent.opacity(0.2))
                    .foregroundColor(Constants.Colors.primaryAccent)
                    .cornerRadius(8)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Constants.Colors.glassBackground)
                        .frame(height: 6)
                        .cornerRadius(3)
                    
                    Rectangle()
                        .fill(Constants.Colors.primaryAccent)
                        .frame(width: geometry.size.width * viewModel.progress, height: 6)
                        .cornerRadius(3)
                        .animation(.easeInOut(duration: 0.3), value: viewModel.progress)
                }
            }
            .frame(height: 6)
        }
    }
    
    private var bottomControls: some View {
        VStack(spacing: Constants.Design.spacing) {
            if viewModel.showExplanation {
                Button(action: {
                    viewModel.nextQuestion()
                }) {
                    HStack {
                        Text(viewModel.isLastQuestion ? "Complete Quiz" : "Next Question")
                            .font(.headline)
                        
                        Image(systemName: viewModel.isLastQuestion ? "checkmark.circle.fill" : "arrow.right.circle.fill")
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Constants.Colors.secondaryAccent)
                    .cornerRadius(Constants.Design.cornerRadius)
                }
                .glassmorphism()
            }
        }
    }
}

struct QuestionCard: View {
    let question: Question
    let selectedAnswerIndex: Int?
    let showExplanation: Bool
    let onAnswerSelected: (Int) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: Constants.Design.spacing) {
            // Question Text
            Text(question.text)
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(Constants.Colors.textPrimary)
                .multilineTextAlignment(.leading)
                .padding(.bottom, Constants.Design.smallSpacing)
            
            // Answer Options
            VStack(spacing: Constants.Design.smallSpacing) {
                ForEach(Array(question.options.enumerated()), id: \.offset) { index, option in
                    AnswerOptionView(
                        text: option,
                        index: index,
                        isSelected: selectedAnswerIndex == index,
                        isCorrect: index == question.correctAnswerIndex,
                        showResult: showExplanation,
                        onTap: {
                            if selectedAnswerIndex == nil {
                                onAnswerSelected(index)
                            }
                        }
                    )
                }
            }
            
            // Explanation
            if showExplanation {
                VStack(alignment: .leading, spacing: 8) {
                    Divider()
                        .background(Constants.Colors.glassBorder)
                    
                    HStack {
                        Image(systemName: "lightbulb.fill")
                            .foregroundColor(Constants.Colors.primaryAccent)
                        Text("Explanation")
                            .font(.headline)
                            .foregroundColor(Constants.Colors.primaryAccent)
                    }
                    
                    Text(question.explanation)
                        .font(.body)
                        .foregroundColor(Constants.Colors.textSecondary)
                }
                .padding(.top, Constants.Design.smallSpacing)
            }
        }
        .padding(Constants.Design.spacing)
        .glassmorphism()
    }
}

struct AnswerOptionView: View {
    let text: String
    let index: Int
    let isSelected: Bool
    let isCorrect: Bool
    let showResult: Bool
    let onTap: () -> Void
    
    private var backgroundColor: Color {
        if showResult {
            if isCorrect {
                return Constants.Colors.secondaryAccent.opacity(0.3)
            } else if isSelected {
                return Color.red.opacity(0.3)
            } else {
                return Constants.Colors.glassBackground
            }
        } else if isSelected {
            return Constants.Colors.primaryAccent.opacity(0.3)
        } else {
            return Constants.Colors.glassBackground
        }
    }
    
    private var borderColor: Color {
        if showResult {
            if isCorrect {
                return Constants.Colors.secondaryAccent
            } else if isSelected {
                return .red
            } else {
                return Constants.Colors.glassBorder
            }
        } else if isSelected {
            return Constants.Colors.primaryAccent
        } else {
            return Constants.Colors.glassBorder
        }
    }
    
    private var iconName: String? {
        if showResult {
            if isCorrect {
                return "checkmark.circle.fill"
            } else if isSelected {
                return "xmark.circle.fill"
            }
        }
        return nil
    }
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                Text("\(["A", "B", "C", "D"][index])")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(Constants.Colors.textPrimary)
                    .frame(width: 30, height: 30)
                    .background(Constants.Colors.primaryAccent.opacity(0.2))
                    .cornerRadius(15)
                
                Text(text)
                    .font(.body)
                    .foregroundColor(Constants.Colors.textPrimary)
                    .multilineTextAlignment(.leading)
                
                Spacer()
                
                if let iconName = iconName {
                    Image(systemName: iconName)
                        .font(.title2)
                        .foregroundColor(isCorrect ? Constants.Colors.secondaryAccent : .red)
                }
            }
            .padding(Constants.Design.spacing)
            .background(backgroundColor)
            .overlay(
                RoundedRectangle(cornerRadius: Constants.Design.cornerRadius)
                    .stroke(borderColor, lineWidth: Constants.Design.borderWidth)
            )
            .cornerRadius(Constants.Design.cornerRadius)
        }
        .disabled(showResult)
        .animation(.easeInOut(duration: 0.3), value: showResult)
    }
}

struct QuizResultView: View {
    let result: QuizResult
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: Constants.Design.largeSpacing) {
            // Header
            VStack(spacing: Constants.Design.spacing) {
                Image(systemName: result.percentage >= 70 ? "star.fill" : "star")
                    .font(.system(size: 60))
                    .foregroundColor(Constants.Colors.primaryAccent)
                
                Text("Quiz Complete!")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(Constants.Colors.textPrimary)
                
                Text(result.quizTitle)
                    .font(.title2)
                    .foregroundColor(Constants.Colors.textSecondary)
            }
            
            // Score Card
            VStack(spacing: Constants.Design.spacing) {
                HStack {
                    VStack {
                        Text("\(result.score)")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(Constants.Colors.primaryAccent)
                        Text("Score")
                            .font(.caption)
                            .foregroundColor(Constants.Colors.textSecondary)
                    }
                    
                    Spacer()
                    
                    VStack {
                        Text(String(format: "%.0f%%", result.percentage))
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(Constants.Colors.secondaryAccent)
                        Text("Accuracy")
                            .font(.caption)
                            .foregroundColor(Constants.Colors.textSecondary)
                    }
                    
                    Spacer()
                    
                    VStack {
                        Text("\(result.correctAnswers)/\(result.totalQuestions)")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(Constants.Colors.textPrimary)
                        Text("Correct")
                            .font(.caption)
                            .foregroundColor(Constants.Colors.textSecondary)
                    }
                }
                .padding(Constants.Design.spacing)
                .glassmorphism()
            }
            
            Spacer()
            
            // Action Buttons
            VStack(spacing: Constants.Design.spacing) {
                Button(action: {
                    dismiss()
                }) {
                    Text("Continue")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Constants.Colors.primaryAccent)
                        .cornerRadius(Constants.Design.cornerRadius)
                }
                .glassmorphism()
                
                Button(action: {
                    // Restart quiz logic would go here
                    dismiss()
                }) {
                    Text("Try Again")
                        .font(.headline)
                        .foregroundColor(Constants.Colors.textPrimary)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Constants.Colors.glassBackground)
                        .cornerRadius(Constants.Design.cornerRadius)
                }
                .glassmorphism()
            }
        }
        .padding(Constants.Design.spacing)
    }
}

#Preview {
    QuizView(
        quiz: Quiz(
            title: "Sample Quiz",
            topic: "Science",
            difficulty: 2,
            questions: [
                Question(
                    text: "What is the chemical symbol for gold?",
                    options: ["Au", "Ag", "Fe", "Cu"],
                    correctAnswerIndex: 0,
                    explanation: "Au comes from the Latin word 'aurum' meaning gold.",
                    points: 10,
                    timeLimit: 30
                )
            ],
            timeLimit: 300,
            maxScore: 100
        ),
        sessionType: .regularQuiz
    )
}
