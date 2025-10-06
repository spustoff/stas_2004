//
//  QuizService.swift
//  QuizWorldRoad
//
//  Created by Вячеслав on 10/6/25.
//

import Foundation

class QuizService: ObservableObject {
    static let shared = QuizService()
    
    @Published var availableQuizzes: [Quiz] = []
    @Published var dailyChallenge: DailyChallenge?
    @Published var leaderboard: [LeaderboardEntry] = []
    
    private init() {
        generateSampleQuizzes()
        generateDailyChallenge()
        generateLeaderboard()
    }
    
    // MARK: - Quiz Generation
    func generateQuizzes(for topics: [String], difficulty: Int, count: Int = 5) -> [Quiz] {
        var quizzes: [Quiz] = []
        
        for topic in topics.prefix(count) {
            let quiz = generateQuiz(topic: topic, difficulty: difficulty)
            quizzes.append(quiz)
        }
        
        return quizzes
    }
    
    private func generateQuiz(topic: String, difficulty: Int) -> Quiz {
        let questions = generateQuestions(for: topic, difficulty: difficulty, count: Constants.Quiz.questionsPerQuiz)
        
        return Quiz(
            title: "\(topic) Challenge",
            topic: topic,
            difficulty: difficulty,
            questions: questions,
            timeLimit: Constants.Quiz.timePerQuestion * questions.count,
            maxScore: questions.reduce(0) { $0 + $1.points }
        )
    }
    
    private func generateQuestions(for topic: String, difficulty: Int, count: Int) -> [Question] {
        let questionBank = getQuestionBank(for: topic, difficulty: difficulty)
        return Array(questionBank.shuffled().prefix(count))
    }
    
    private func getQuestionBank(for topic: String, difficulty: Int) -> [Question] {
        switch topic.lowercased() {
        case "science":
            return generateScienceQuestions(difficulty: difficulty)
        case "history":
            return generateHistoryQuestions(difficulty: difficulty)
        case "geography":
            return generateGeographyQuestions(difficulty: difficulty)
        case "sports":
            return generateSportsQuestions(difficulty: difficulty)
        case "entertainment":
            return generateEntertainmentQuestions(difficulty: difficulty)
        case "technology":
            return generateTechnologyQuestions(difficulty: difficulty)
        case "art":
            return generateArtQuestions(difficulty: difficulty)
        case "literature":
            return generateLiteratureQuestions(difficulty: difficulty)
        case "music":
            return generateMusicQuestions(difficulty: difficulty)
        case "nature":
            return generateNatureQuestions(difficulty: difficulty)
        default:
            return generateGeneralQuestions(difficulty: difficulty)
        }
    }
    
    // MARK: - Question Banks
    private func generateScienceQuestions(difficulty: Int) -> [Question] {
        let basePoints = Constants.Quiz.pointsPerCorrectAnswer + (difficulty - 1) * 5
        
        return [
            Question(
                text: "What is the chemical symbol for gold?",
                options: ["Au", "Ag", "Fe", "Cu"],
                correctAnswerIndex: 0,
                explanation: "Au comes from the Latin word 'aurum' meaning gold.",
                points: basePoints,
                timeLimit: Constants.Quiz.timePerQuestion
            ),
            Question(
                text: "Which planet is known as the Red Planet?",
                options: ["Venus", "Mars", "Jupiter", "Saturn"],
                correctAnswerIndex: 1,
                explanation: "Mars appears red due to iron oxide (rust) on its surface.",
                points: basePoints,
                timeLimit: Constants.Quiz.timePerQuestion
            ),
            Question(
                text: "What is the speed of light in vacuum?",
                options: ["299,792,458 m/s", "300,000,000 m/s", "299,000,000 m/s", "298,792,458 m/s"],
                correctAnswerIndex: 0,
                explanation: "The speed of light in vacuum is exactly 299,792,458 meters per second.",
                points: basePoints + 5,
                timeLimit: Constants.Quiz.timePerQuestion
            ),
            Question(
                text: "Which gas makes up about 78% of Earth's atmosphere?",
                options: ["Oxygen", "Carbon Dioxide", "Nitrogen", "Argon"],
                correctAnswerIndex: 2,
                explanation: "Nitrogen makes up about 78% of Earth's atmosphere, while oxygen is about 21%.",
                points: basePoints,
                timeLimit: Constants.Quiz.timePerQuestion
            ),
            Question(
                text: "What is the smallest unit of matter?",
                options: ["Molecule", "Atom", "Proton", "Electron"],
                correctAnswerIndex: 1,
                explanation: "An atom is the smallest unit of matter that retains the properties of an element.",
                points: basePoints,
                timeLimit: Constants.Quiz.timePerQuestion
            )
        ]
    }
    
    private func generateHistoryQuestions(difficulty: Int) -> [Question] {
        let basePoints = Constants.Quiz.pointsPerCorrectAnswer + (difficulty - 1) * 5
        
        return [
            Question(
                text: "In which year did World War II end?",
                options: ["1944", "1945", "1946", "1947"],
                correctAnswerIndex: 1,
                explanation: "World War II ended in 1945 with the surrender of Japan in September.",
                points: basePoints,
                timeLimit: Constants.Quiz.timePerQuestion
            ),
            Question(
                text: "Who was the first person to walk on the moon?",
                options: ["Buzz Aldrin", "Neil Armstrong", "John Glenn", "Alan Shepard"],
                correctAnswerIndex: 1,
                explanation: "Neil Armstrong was the first person to walk on the moon on July 20, 1969.",
                points: basePoints,
                timeLimit: Constants.Quiz.timePerQuestion
            ),
            Question(
                text: "Which ancient wonder of the world was located in Alexandria?",
                options: ["Hanging Gardens", "Lighthouse", "Colossus", "Mausoleum"],
                correctAnswerIndex: 1,
                explanation: "The Lighthouse of Alexandria was one of the Seven Wonders of the Ancient World.",
                points: basePoints + 5,
                timeLimit: Constants.Quiz.timePerQuestion
            ),
            Question(
                text: "The Berlin Wall fell in which year?",
                options: ["1987", "1988", "1989", "1990"],
                correctAnswerIndex: 2,
                explanation: "The Berlin Wall fell on November 9, 1989, marking the beginning of German reunification.",
                points: basePoints,
                timeLimit: Constants.Quiz.timePerQuestion
            ),
            Question(
                text: "Who painted the ceiling of the Sistine Chapel?",
                options: ["Leonardo da Vinci", "Raphael", "Michelangelo", "Donatello"],
                correctAnswerIndex: 2,
                explanation: "Michelangelo painted the ceiling of the Sistine Chapel between 1508 and 1512.",
                points: basePoints,
                timeLimit: Constants.Quiz.timePerQuestion
            )
        ]
    }
    
    private func generateGeographyQuestions(difficulty: Int) -> [Question] {
        let basePoints = Constants.Quiz.pointsPerCorrectAnswer + (difficulty - 1) * 5
        
        return [
            Question(
                text: "What is the capital of Australia?",
                options: ["Sydney", "Melbourne", "Canberra", "Perth"],
                correctAnswerIndex: 2,
                explanation: "Canberra is the capital city of Australia, not Sydney or Melbourne.",
                points: basePoints,
                timeLimit: Constants.Quiz.timePerQuestion
            ),
            Question(
                text: "Which is the longest river in the world?",
                options: ["Amazon", "Nile", "Mississippi", "Yangtze"],
                correctAnswerIndex: 1,
                explanation: "The Nile River is generally considered the longest river in the world at about 6,650 km.",
                points: basePoints,
                timeLimit: Constants.Quiz.timePerQuestion
            ),
            Question(
                text: "Mount Everest is located in which mountain range?",
                options: ["Andes", "Rocky Mountains", "Alps", "Himalayas"],
                correctAnswerIndex: 3,
                explanation: "Mount Everest is located in the Himalayas on the border between Nepal and Tibet.",
                points: basePoints,
                timeLimit: Constants.Quiz.timePerQuestion
            ),
            Question(
                text: "Which country has the most time zones?",
                options: ["Russia", "United States", "China", "France"],
                correctAnswerIndex: 3,
                explanation: "France has 12 time zones due to its overseas territories, more than any other country.",
                points: basePoints + 5,
                timeLimit: Constants.Quiz.timePerQuestion
            ),
            Question(
                text: "What is the smallest country in the world?",
                options: ["Monaco", "Nauru", "Vatican City", "San Marino"],
                correctAnswerIndex: 2,
                explanation: "Vatican City is the smallest country in the world with an area of just 0.17 square miles.",
                points: basePoints,
                timeLimit: Constants.Quiz.timePerQuestion
            )
        ]
    }
    
    private func generateGeneralQuestions(difficulty: Int) -> [Question] {
        let basePoints = Constants.Quiz.pointsPerCorrectAnswer + (difficulty - 1) * 5
        
        return [
            Question(
                text: "What is 2 + 2?",
                options: ["3", "4", "5", "6"],
                correctAnswerIndex: 1,
                explanation: "Basic arithmetic: 2 + 2 = 4",
                points: basePoints,
                timeLimit: Constants.Quiz.timePerQuestion
            ),
            Question(
                text: "How many days are in a leap year?",
                options: ["365", "366", "367", "364"],
                correctAnswerIndex: 1,
                explanation: "A leap year has 366 days, with an extra day added to February.",
                points: basePoints,
                timeLimit: Constants.Quiz.timePerQuestion
            )
        ]
    }
    
    // Add other topic question generators...
    private func generateSportsQuestions(difficulty: Int) -> [Question] {
        return generateGeneralQuestions(difficulty: difficulty) // Simplified for now
    }
    
    private func generateEntertainmentQuestions(difficulty: Int) -> [Question] {
        return generateGeneralQuestions(difficulty: difficulty) // Simplified for now
    }
    
    private func generateTechnologyQuestions(difficulty: Int) -> [Question] {
        return generateGeneralQuestions(difficulty: difficulty) // Simplified for now
    }
    
    private func generateArtQuestions(difficulty: Int) -> [Question] {
        return generateGeneralQuestions(difficulty: difficulty) // Simplified for now
    }
    
    private func generateLiteratureQuestions(difficulty: Int) -> [Question] {
        return generateGeneralQuestions(difficulty: difficulty) // Simplified for now
    }
    
    private func generateMusicQuestions(difficulty: Int) -> [Question] {
        return generateGeneralQuestions(difficulty: difficulty) // Simplified for now
    }
    
    private func generateNatureQuestions(difficulty: Int) -> [Question] {
        return generateGeneralQuestions(difficulty: difficulty) // Simplified for now
    }
    
    // MARK: - Daily Challenge
    private func generateDailyChallenge() {
        let today = Date()
        let randomTopic = Constants.availableTopics.randomElement() ?? "General"
        let quiz = generateQuiz(topic: randomTopic, difficulty: Int.random(in: 2...4))
        
        dailyChallenge = DailyChallenge(
            date: today,
            quiz: quiz,
            bonusMultiplier: 1.5,
            isCompleted: false,
            result: nil
        )
    }
    
    // MARK: - Leaderboard
    private func generateLeaderboard() {
        let sampleNames = ["Alex", "Sarah", "Mike", "Emma", "David", "Lisa", "John", "Anna", "Chris", "Maya"]
        
        leaderboard = sampleNames.enumerated().map { index, name in
            LeaderboardEntry(
                userName: name,
                totalScore: Int.random(in: 500...5000),
                completedQuizzes: Int.random(in: 10...100),
                averageScore: Double.random(in: 60...95),
                streak: Int.random(in: 1...30),
                rank: index + 1,
                isCurrentUser: false
            )
        }.sorted { $0.totalScore > $1.totalScore }
        
        // Update ranks after sorting
        for i in 0..<leaderboard.count {
            leaderboard[i] = LeaderboardEntry(
                userName: leaderboard[i].userName,
                totalScore: leaderboard[i].totalScore,
                completedQuizzes: leaderboard[i].completedQuizzes,
                averageScore: leaderboard[i].averageScore,
                streak: leaderboard[i].streak,
                rank: i + 1,
                isCurrentUser: leaderboard[i].isCurrentUser
            )
        }
    }
    
    // MARK: - Sample Data
    private func generateSampleQuizzes() {
        availableQuizzes = Constants.availableTopics.map { topic in
            generateQuiz(topic: topic, difficulty: Int.random(in: 1...3))
        }
    }
    
    // MARK: - Quiz Results
    func submitQuizResult(_ result: QuizResult) {
        // In a real app, this would save to a backend or local storage
        print("Quiz result submitted: \(result.score)/\(result.maxScore)")
    }
    
    func getQuizHistory() -> [QuizResult] {
        // In a real app, this would fetch from storage
        return []
    }
}
