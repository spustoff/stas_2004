//
//  PuzzleViewModel.swift
//  QuizWorldRoad
//
//  Created by Вячеслав on 10/6/25.
//

import Foundation
import SwiftUI

class PuzzleViewModel: ObservableObject {
    @Published var availablePuzzles: [Puzzle] = []
    @Published var currentPuzzle: Puzzle?
    @Published var puzzleState: PuzzleState = .notStarted
    @Published var score: Int = 0
    @Published var timeRemaining: Int = 0
    @Published var isCompleted: Bool = false
    @Published var puzzleResult: PuzzleResult?
    
    // Word Search specific
    @Published var wordSearchGrid: [[Character]] = []
    @Published var foundWords: Set<String> = []
    @Published var selectedCells: Set<GridPosition> = []
    @Published var currentSelection: [GridPosition] = []
    
    // Memory Match specific
    @Published var memoryCards: [MemoryCard] = []
    @Published var flippedCards: [Int] = []
    @Published var matchedPairs: Set<Int> = []
    
    // Math Challenge specific
    @Published var currentMathProblem: MathProblem?
    @Published var userAnswer: String = ""
    @Published var mathProblems: [MathProblem] = []
    @Published var currentProblemIndex: Int = 0
    
    private var timer: Timer?
    private var startTime: Date?
    
    enum PuzzleState {
        case notStarted
        case inProgress
        case paused
        case completed
        case failed
    }
    
    // MARK: - Initialization
    init() {
        generatePuzzles()
    }
    
    // MARK: - Puzzle Management
    func startPuzzle(_ puzzle: Puzzle) {
        currentPuzzle = puzzle
        puzzleState = .inProgress
        score = 0
        isCompleted = false
        puzzleResult = nil
        startTime = Date()
        
        if let timeLimit = puzzle.timeLimit {
            timeRemaining = timeLimit
            startTimer()
        }
        
        setupPuzzleSpecificData(puzzle)
    }
    
    private func setupPuzzleSpecificData(_ puzzle: Puzzle) {
        switch puzzle.type {
        case .wordSearch:
            setupWordSearch(puzzle)
        case .memoryMatch:
            setupMemoryMatch(puzzle)
        case .mathChallenge:
            setupMathChallenge(puzzle)
        case .sudoku, .crossword, .logicPuzzle:
            // These would be implemented with more complex logic
            break
        }
    }
    
    func pausePuzzle() {
        puzzleState = .paused
        stopTimer()
    }
    
    func resumePuzzle() {
        puzzleState = .inProgress
        if timeRemaining > 0 {
            startTimer()
        }
    }
    
    func completePuzzle() {
        guard let puzzle = currentPuzzle, let startTime = startTime else { return }
        
        stopTimer()
        puzzleState = .completed
        isCompleted = true
        
        let timeSpent = Int(Date().timeIntervalSince(startTime))
        let result = PuzzleResult(
            puzzleId: puzzle.id,
            puzzleTitle: puzzle.title,
            type: puzzle.type,
            score: score,
            maxScore: puzzle.maxScore,
            timeSpent: timeSpent,
            completedAt: Date(),
            isCompleted: true
        )
        
        puzzleResult = result
        
        // Update user statistics (simplified)
        UserService.shared.currentUser?.statistics.completedPuzzles += 1
        UserService.shared.currentUser?.statistics.totalScore += score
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
        puzzleState = .failed
        stopTimer()
    }
    
    // MARK: - Word Search
    private func setupWordSearch(_ puzzle: Puzzle) {
        let gridSize = 10
        let words = ["SWIFT", "CODE", "QUIZ", "GAME", "PUZZLE", "BRAIN", "LOGIC", "THINK"]
        
        // Create empty grid
        wordSearchGrid = Array(repeating: Array(repeating: " ", count: gridSize), count: gridSize)
        foundWords = []
        selectedCells = []
        currentSelection = []
        
        // Place words in grid (simplified implementation)
        for (index, word) in words.enumerated() {
            let row = index
            let col = 0
            
            if row < gridSize && col + word.count <= gridSize {
                for (charIndex, char) in word.enumerated() {
                    if col + charIndex < gridSize {
                        wordSearchGrid[row][col + charIndex] = char
                    }
                }
            }
        }
        
        // Fill empty spaces with random letters
        let alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
        for row in 0..<gridSize {
            for col in 0..<gridSize {
                if wordSearchGrid[row][col] == " " {
                    wordSearchGrid[row][col] = alphabet.randomElement() ?? "A"
                }
            }
        }
    }
    
    func selectCell(row: Int, col: Int) {
        let position = GridPosition(row: row, col: col)
        
        if currentSelection.isEmpty {
            currentSelection.append(position)
        } else {
            currentSelection.append(position)
            checkForWord()
        }
    }
    
    private func checkForWord() {
        // Simplified word checking logic
        let selectedLetters = currentSelection.map { wordSearchGrid[$0.row][$0.col] }
        let word = String(selectedLetters)
        
        let targetWords = ["SWIFT", "CODE", "QUIZ", "GAME", "PUZZLE", "BRAIN", "LOGIC", "THINK"]
        
        if targetWords.contains(word) && !foundWords.contains(word) {
            foundWords.insert(word)
            selectedCells.formUnion(currentSelection)
            score += word.count * 10
            
            if foundWords.count == targetWords.count {
                completePuzzle()
            }
        }
        
        currentSelection.removeAll()
    }
    
    // MARK: - Memory Match
    private func setupMemoryMatch(_ puzzle: Puzzle) {
        let symbols = ["🎯", "🎪", "🎨", "🎭", "🎪", "🎵", "🎲", "🎸"]
        let pairs = symbols + symbols // Duplicate for pairs
        let shuffledPairs = pairs.shuffled()
        
        memoryCards = shuffledPairs.enumerated().map { index, symbol in
            MemoryCard(id: index, symbol: symbol, isFlipped: false, isMatched: false)
        }
        
        flippedCards = []
        matchedPairs = []
    }
    
    func flipCard(at index: Int) {
        guard flippedCards.count < 2,
              !memoryCards[index].isFlipped,
              !memoryCards[index].isMatched else { return }
        
        memoryCards[index].isFlipped = true
        flippedCards.append(index)
        
        if flippedCards.count == 2 {
            checkForMatch()
        }
    }
    
    private func checkForMatch() {
        guard flippedCards.count == 2 else { return }
        
        let firstIndex = flippedCards[0]
        let secondIndex = flippedCards[1]
        
        if memoryCards[firstIndex].symbol == memoryCards[secondIndex].symbol {
            // Match found
            memoryCards[firstIndex].isMatched = true
            memoryCards[secondIndex].isMatched = true
            matchedPairs.insert(firstIndex)
            matchedPairs.insert(secondIndex)
            score += 50
            
            flippedCards.removeAll()
            
            // Check if all pairs are matched
            if matchedPairs.count == memoryCards.count {
                completePuzzle()
            }
        } else {
            // No match, flip back after delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.memoryCards[firstIndex].isFlipped = false
                self.memoryCards[secondIndex].isFlipped = false
                self.flippedCards.removeAll()
            }
        }
    }
    
    // MARK: - Math Challenge
    private func setupMathChallenge(_ puzzle: Puzzle) {
        mathProblems = generateMathProblems(difficulty: puzzle.difficulty)
        currentProblemIndex = 0
        currentMathProblem = mathProblems.first
        userAnswer = ""
    }
    
    private func generateMathProblems(difficulty: Int) -> [MathProblem] {
        var problems: [MathProblem] = []
        
        for _ in 0..<10 {
            let a = Int.random(in: 1...(difficulty * 10))
            let b = Int.random(in: 1...(difficulty * 10))
            let operation = MathOperation.allCases.randomElement() ?? .addition
            
            let problem = MathProblem(
                operand1: a,
                operand2: b,
                operation: operation
            )
            problems.append(problem)
        }
        
        return problems
    }
    
    func submitMathAnswer() {
        guard let problem = currentMathProblem,
              let answer = Int(userAnswer) else { return }
        
        if answer == problem.correctAnswer {
            score += 20
        }
        
        nextMathProblem()
    }
    
    private func nextMathProblem() {
        currentProblemIndex += 1
        
        if currentProblemIndex < mathProblems.count {
            currentMathProblem = mathProblems[currentProblemIndex]
            userAnswer = ""
        } else {
            completePuzzle()
        }
    }
    
    // MARK: - Puzzle Generation
    private func generatePuzzles() {
        availablePuzzles = [
            Puzzle(
                title: "Word Hunt",
                type: .wordSearch,
                difficulty: 2,
                description: "Find hidden words in the grid",
                data: PuzzleData(content: [:]),
                timeLimit: 300,
                maxScore: 500
            ),
            Puzzle(
                title: "Memory Master",
                type: .memoryMatch,
                difficulty: 2,
                description: "Match pairs of cards",
                data: PuzzleData(content: [:]),
                timeLimit: 180,
                maxScore: 400
            ),
            Puzzle(
                title: "Quick Math",
                type: .mathChallenge,
                difficulty: 1,
                description: "Solve math problems quickly",
                data: PuzzleData(content: [:]),
                timeLimit: 120,
                maxScore: 300
            ),
            Puzzle(
                title: "Number Grid",
                type: .sudoku,
                difficulty: 3,
                description: "Complete the number puzzle",
                data: PuzzleData(content: [:]),
                timeLimit: 600,
                maxScore: 800
            ),
            Puzzle(
                title: "Word Cross",
                type: .crossword,
                difficulty: 3,
                description: "Fill in the crossword puzzle",
                data: PuzzleData(content: [:]),
                timeLimit: 900,
                maxScore: 1000
            )
        ]
    }
    
    deinit {
        stopTimer()
    }
}

// MARK: - Supporting Types
struct GridPosition: Hashable {
    let row: Int
    let col: Int
}

struct MemoryCard: Identifiable {
    let id: Int
    let symbol: String
    var isFlipped: Bool
    var isMatched: Bool
}

struct MathProblem {
    let operand1: Int
    let operand2: Int
    let operation: MathOperation
    
    var correctAnswer: Int {
        switch operation {
        case .addition:
            return operand1 + operand2
        case .subtraction:
            return operand1 - operand2
        case .multiplication:
            return operand1 * operand2
        case .division:
            return operand1 / operand2
        }
    }
    
    var displayString: String {
        "\(operand1) \(operation.symbol) \(operand2) = ?"
    }
}

enum MathOperation: CaseIterable {
    case addition, subtraction, multiplication, division
    
    var symbol: String {
        switch self {
        case .addition: return "+"
        case .subtraction: return "-"
        case .multiplication: return "×"
        case .division: return "÷"
        }
    }
}
