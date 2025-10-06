//
//  QuizModel.swift
//  QuizWorldRoad
//
//  Created by Вячеслав on 10/6/25.
//

import Foundation

// MARK: - Quiz Models
struct Quiz: Identifiable, Codable {
    let id = UUID()
    let title: String
    let topic: String
    let difficulty: Int
    let questions: [Question]
    let timeLimit: Int
    let maxScore: Int
    
    var description: String {
        "\(questions.count) questions • \(difficulty) difficulty • \(timeLimit)s"
    }
    
    enum CodingKeys: String, CodingKey {
        case title, topic, difficulty, questions, timeLimit, maxScore
    }
}

struct Question: Identifiable, Codable {
    let id = UUID()
    let text: String
    let options: [String]
    let correctAnswerIndex: Int
    let explanation: String
    let points: Int
    let timeLimit: Int
    
    var correctAnswer: String {
        options[correctAnswerIndex]
    }
    
    enum CodingKeys: String, CodingKey {
        case text, options, correctAnswerIndex, explanation, points, timeLimit
    }
}

struct QuizResult: Identifiable, Codable {
    let id = UUID()
    let quizId: UUID
    let quizTitle: String
    let topic: String
    let score: Int
    let maxScore: Int
    let correctAnswers: Int
    let totalQuestions: Int
    let timeSpent: Int
    let completedAt: Date
    let answers: [QuestionAnswer]
    
    var percentage: Double {
        Double(score) / Double(maxScore) * 100
    }
    
    var accuracy: Double {
        Double(correctAnswers) / Double(totalQuestions) * 100
    }
    
    enum CodingKeys: String, CodingKey {
        case quizId, quizTitle, topic, score, maxScore, correctAnswers, totalQuestions, timeSpent, completedAt, answers
    }
}

struct QuestionAnswer: Identifiable, Codable {
    let id = UUID()
    let questionId: UUID
    let selectedAnswerIndex: Int
    let isCorrect: Bool
    let timeSpent: Int
    let pointsEarned: Int
    
    enum CodingKeys: String, CodingKey {
        case questionId, selectedAnswerIndex, isCorrect, timeSpent, pointsEarned
    }
}

// MARK: - Puzzle Models
struct Puzzle: Identifiable, Codable {
    let id = UUID()
    let title: String
    let type: PuzzleType
    let difficulty: Int
    let description: String
    let data: PuzzleData
    let timeLimit: Int?
    let maxScore: Int
}

enum PuzzleType: String, CaseIterable, Codable {
    case wordSearch = "Word Search"
    case crossword = "Crossword"
    case sudoku = "Sudoku"
    case memoryMatch = "Memory Match"
    case logicPuzzle = "Logic Puzzle"
    case mathChallenge = "Math Challenge"
    
    var icon: String {
        switch self {
        case .wordSearch: return "textformat.abc"
        case .crossword: return "grid"
        case .sudoku: return "number.square"
        case .memoryMatch: return "brain.head.profile"
        case .logicPuzzle: return "puzzlepiece"
        case .mathChallenge: return "function"
        }
    }
}

struct PuzzleData: Codable {
    let content: [String: String] // Flexible data structure for different puzzle types
}

struct PuzzleResult: Identifiable, Codable {
    let id = UUID()
    let puzzleId: UUID
    let puzzleTitle: String
    let type: PuzzleType
    let score: Int
    let maxScore: Int
    let timeSpent: Int
    let completedAt: Date
    let isCompleted: Bool
    
    var percentage: Double {
        Double(score) / Double(maxScore) * 100
    }
}

// MARK: - Daily Challenge Models
struct DailyChallenge: Identifiable, Codable {
    let id = UUID()
    let date: Date
    let quiz: Quiz
    let bonusMultiplier: Double
    let isCompleted: Bool
    let result: QuizResult?
    
    var isAvailable: Bool {
        Calendar.current.isDate(date, inSameDayAs: Date())
    }
    
    var isExpired: Bool {
        date < Calendar.current.startOfDay(for: Date())
    }
}

// MARK: - Leaderboard Models
struct LeaderboardEntry: Identifiable, Codable {
    let id = UUID()
    let userName: String
    let totalScore: Int
    let completedQuizzes: Int
    let averageScore: Double
    let streak: Int
    let rank: Int
    let isCurrentUser: Bool
    
    var displayName: String {
        isCurrentUser ? "\(userName) (You)" : userName
    }
}

struct Achievement: Identifiable, Codable {
    let id = UUID()
    let title: String
    let description: String
    let icon: String
    let points: Int
    let isUnlocked: Bool
    let unlockedAt: Date?
    let category: AchievementCategory
}

enum AchievementCategory: String, CaseIterable, Codable {
    case quiz = "Quiz Master"
    case puzzle = "Puzzle Solver"
    case streak = "Consistency"
    case speed = "Speed Demon"
    case accuracy = "Perfectionist"
    
    var color: String {
        switch self {
        case .quiz: return "#fcc418"
        case .puzzle: return "#3cc45b"
        case .streak: return "#ff6b6b"
        case .speed: return "#4ecdc4"
        case .accuracy: return "#45b7d1"
        }
    }
}
