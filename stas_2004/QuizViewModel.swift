//
//  QuizViewModel.swift
//  QuizWorldRoad
//
//  Created by Вячеслав on 10/6/25.
//

import Foundation
import SwiftUI

class QuizViewModel: ObservableObject {
    @Published var currentSession: GameSession?
    @Published var currentQuestionIndex: Int = 0
    @Published var selectedAnswerIndex: Int? = nil
    @Published var showExplanation: Bool = false
    @Published var timeRemaining: Int = 0
    @Published var score: Int = 0
    @Published var isQuizCompleted: Bool = false
    @Published var quizResult: QuizResult?
    @Published var answers: [QuestionAnswer] = []
    
    private var timer: Timer?
    private let quizService = QuizService.shared
    private let userService = UserService.shared
    
    var currentQuestion: Question? {
        guard let session = currentSession,
              currentQuestionIndex < session.quiz.questions.count else { return nil }
        return session.quiz.questions[currentQuestionIndex]
    }
    
    var progress: Double {
        guard let session = currentSession else { return 0 }
        return Double(currentQuestionIndex) / Double(session.quiz.questions.count)
    }
    
    var isLastQuestion: Bool {
        guard let session = currentSession else { return false }
        return currentQuestionIndex >= session.quiz.questions.count - 1
    }
    
    // MARK: - Quiz Management
    func startQuiz(_ quiz: Quiz, type: SessionType = .regularQuiz) {
        let session = GameSession(
            startTime: Date(),
            endTime: nil,
            type: type,
            currentQuestionIndex: 0,
            answers: [],
            score: 0,
            timeRemaining: Constants.Quiz.timePerQuestion,
            quiz: quiz
        )
        
        currentSession = session
        currentQuestionIndex = 0
        selectedAnswerIndex = nil
        showExplanation = false
        timeRemaining = Constants.Quiz.timePerQuestion
        score = 0
        isQuizCompleted = false
        quizResult = nil
        answers = []
        
        startTimer()
    }
    
    func selectAnswer(_ index: Int) {
        guard selectedAnswerIndex == nil else { return }
        selectedAnswerIndex = index
        stopTimer()
        
        // Calculate points
        let timeBonus = timeRemaining > 15 ? Constants.Quiz.bonusPointsForSpeed : 0
        let isCorrect = index == currentQuestion?.correctAnswerIndex
        let points = isCorrect ? (currentQuestion?.points ?? 0) + timeBonus : 0
        
        // Create answer record
        let answer = QuestionAnswer(
            questionId: currentQuestion?.id ?? UUID(),
            selectedAnswerIndex: index,
            isCorrect: isCorrect,
            timeSpent: Constants.Quiz.timePerQuestion - timeRemaining,
            pointsEarned: points
        )
        
        answers.append(answer)
        score += points
        
        // Show explanation after a brief delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.showExplanation = true
        }
    }
    
    func nextQuestion() {
        if isLastQuestion {
            completeQuiz()
        } else {
            currentQuestionIndex += 1
            selectedAnswerIndex = nil
            showExplanation = false
            timeRemaining = Constants.Quiz.timePerQuestion
            startTimer()
        }
    }
    
    private func completeQuiz() {
        guard let session = currentSession else { return }
        
        stopTimer()
        isQuizCompleted = true
        
        // Create quiz result
        let result = QuizResult(
            quizId: session.quiz.id,
            quizTitle: session.quiz.title,
            topic: session.quiz.topic,
            score: score,
            maxScore: session.quiz.maxScore,
            correctAnswers: answers.filter { $0.isCorrect }.count,
            totalQuestions: session.quiz.questions.count,
            timeSpent: Int(Date().timeIntervalSince(session.startTime)),
            completedAt: Date(),
            answers: answers
        )
        
        quizResult = result
        
        // Update user statistics
        userService.updateUserStatistics(with: result)
        
        // Submit result to service
        quizService.submitQuizResult(result)
        
        // Update session
        var updatedSession = session
        updatedSession.endTime = Date()
        updatedSession.score = score
        updatedSession.answers = answers
        currentSession = updatedSession
    }
    
    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if self.timeRemaining > 0 {
                self.timeRemaining -= 1
            } else {
                self.timeOut()
            }
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func timeOut() {
        guard selectedAnswerIndex == nil else { return }
        
        // Auto-select a random wrong answer or no answer
        let wrongAnswers = Array(0..<(currentQuestion?.options.count ?? 4)).filter { $0 != currentQuestion?.correctAnswerIndex }
        let randomWrongAnswer = wrongAnswers.randomElement() ?? 0
        selectAnswer(randomWrongAnswer)
    }
    
    // MARK: - Quiz Generation
    func generatePersonalizedQuiz() -> Quiz? {
        let topics = userService.getSelectedTopics()
        let difficulty = userService.difficultyLevel
        
        guard !topics.isEmpty else { return nil }
        
        let randomTopic = topics.randomElement() ?? "General"
        let quizzes = quizService.generateQuizzes(for: [randomTopic], difficulty: difficulty, count: 1)
        return quizzes.first
    }
    
    func getRecommendedQuizzes() -> [Quiz] {
        let topics = userService.getSelectedTopics()
        let difficulty = userService.difficultyLevel
        
        if topics.isEmpty {
            return Array(quizService.availableQuizzes.prefix(5))
        }
        
        return quizService.generateQuizzes(for: topics, difficulty: difficulty, count: 5)
    }
    
    // MARK: - Daily Challenge
    func startDailyChallenge() {
        guard let dailyChallenge = quizService.dailyChallenge,
              dailyChallenge.isAvailable && !dailyChallenge.isCompleted else { return }
        
        startQuiz(dailyChallenge.quiz, type: .dailyChallenge)
    }
    
    func completeDailyChallenge() {
        userService.updateDailyChallengeStreak()
    }
    
    // MARK: - Cleanup
    deinit {
        stopTimer()
    }
}
