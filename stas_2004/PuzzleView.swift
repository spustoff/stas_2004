//
//  PuzzleView.swift
//  QuizWorldRoad
//
//  Created by Вячеслав on 10/6/25.
//

import SwiftUI

struct PuzzleView: View {
    @StateObject private var viewModel = PuzzleViewModel()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            Constants.Colors.background
                .ignoresSafeArea()
            
            VStack(spacing: Constants.Design.spacing) {
                // Header
                puzzleHeader
                
                // Puzzle Grid
                if viewModel.availablePuzzles.isEmpty {
                    loadingView
                } else {
                    puzzleGrid
                }
                
                Spacer()
            }
            .padding(Constants.Design.spacing)
        }
        .navigationBarBackButtonHidden(true)
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var puzzleHeader: some View {
        HStack {
            Button(action: {
                dismiss()
            }) {
                Image(systemName: "arrow.left.circle.fill")
                    .font(.title2)
                    .foregroundColor(Constants.Colors.textSecondary)
            }
            
            Spacer()
            
            Text("Puzzles")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(Constants.Colors.textPrimary)
            
            Spacer()
            
            // Placeholder for balance
            Color.clear
                .frame(width: 30, height: 30)
        }
    }
    
    private var puzzleGrid: some View {
        ScrollView {
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: Constants.Design.spacing),
                GridItem(.flexible(), spacing: Constants.Design.spacing)
            ], spacing: Constants.Design.spacing) {
                ForEach(viewModel.availablePuzzles) { puzzle in
                    PuzzleCard(puzzle: puzzle) {
                        // Navigate to specific puzzle view
                        viewModel.startPuzzle(puzzle)
                    }
                }
            }
        }
    }
    
    private var loadingView: some View {
        VStack(spacing: Constants.Design.spacing) {
            ProgressView()
                .scaleEffect(1.5)
                .accentColor(Constants.Colors.primaryAccent)
            
            Text("Loading Puzzles...")
                .font(.headline)
                .foregroundColor(Constants.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct PuzzleCard: View {
    let puzzle: Puzzle
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: Constants.Design.spacing) {
                // Icon and Difficulty
                HStack {
                    Image(systemName: puzzle.type.icon)
                        .font(.title)
                        .foregroundColor(Constants.Colors.primaryAccent)
                    
                    Spacer()
                    
                    DifficultyIndicator(level: puzzle.difficulty)
                }
                
                // Title and Description
                VStack(alignment: .leading, spacing: 4) {
                    Text(puzzle.title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(Constants.Colors.textPrimary)
                        .multilineTextAlignment(.leading)
                    
                    Text(puzzle.description)
                        .font(.caption)
                        .foregroundColor(Constants.Colors.textSecondary)
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                }
                
                Spacer()
                
                // Stats
                HStack {
                    if let timeLimit = puzzle.timeLimit {
                        HStack(spacing: 4) {
                            Image(systemName: "clock")
                                .font(.caption)
                            Text("\(timeLimit / 60)m")
                                .font(.caption)
                        }
                        .foregroundColor(Constants.Colors.textSecondary)
                    }
                    
                    Spacer()
                    
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.caption)
                        Text("\(puzzle.maxScore)")
                            .font(.caption)
                    }
                    .foregroundColor(Constants.Colors.primaryAccent)
                }
            }
            .padding(Constants.Design.spacing)
            .frame(height: 160)
            .glassmorphism()
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct DifficultyIndicator: View {
    let level: Int
    
    var body: some View {
        HStack(spacing: 2) {
            ForEach(1...5, id: \.self) { index in
                Circle()
                    .fill(index <= level ? Constants.Colors.secondaryAccent : Constants.Colors.glassBackground)
                    .frame(width: 6, height: 6)
            }
        }
    }
}

// MARK: - Specific Puzzle Views

struct WordSearchView: View {
    @ObservedObject var viewModel: PuzzleViewModel
    let puzzle: Puzzle
    
    var body: some View {
        VStack(spacing: Constants.Design.spacing) {
            // Header with score and time
            puzzleHeader
            
            // Word list
            wordList
            
            // Grid
            wordGrid
            
            Spacer()
        }
        .padding(Constants.Design.spacing)
        .background(Constants.Colors.background.ignoresSafeArea())
    }
    
    private var puzzleHeader: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(puzzle.title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(Constants.Colors.textPrimary)
                
                Text("Score: \(viewModel.score)")
                    .font(.headline)
                    .foregroundColor(Constants.Colors.primaryAccent)
            }
            
            Spacer()
            
            if viewModel.timeRemaining > 0 {
                VStack {
                    Text("Time")
                        .font(.caption)
                        .foregroundColor(Constants.Colors.textSecondary)
                    
                    Text("\(viewModel.timeRemaining)")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(viewModel.timeRemaining <= 30 ? .red : Constants.Colors.textPrimary)
                        .monospacedDigit()
                }
            }
        }
    }
    
    private var wordList: some View {
        let words = ["SWIFT", "CODE", "QUIZ", "GAME", "PUZZLE", "BRAIN", "LOGIC", "THINK"]
        
        return VStack(alignment: .leading, spacing: 8) {
            Text("Find these words:")
                .font(.headline)
                .foregroundColor(Constants.Colors.textPrimary)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 8) {
                ForEach(words, id: \.self) { word in
                    Text(word)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            viewModel.foundWords.contains(word) ?
                            Constants.Colors.secondaryAccent.opacity(0.3) :
                            Constants.Colors.glassBackground
                        )
                        .foregroundColor(
                            viewModel.foundWords.contains(word) ?
                            Constants.Colors.secondaryAccent :
                            Constants.Colors.textSecondary
                        )
                        .cornerRadius(8)
                        .overlay(
                            viewModel.foundWords.contains(word) ?
                            Rectangle()
                                .frame(height: 1)
                                .foregroundColor(Constants.Colors.secondaryAccent)
                                .offset(y: 0) : nil
                        )
                }
            }
        }
        .padding(Constants.Design.spacing)
        .glassmorphism()
    }
    
    private var wordGrid: some View {
        let gridSize = viewModel.wordSearchGrid.count
        
        return VStack(spacing: 2) {
            ForEach(0..<gridSize, id: \.self) { row in
                HStack(spacing: 2) {
                    ForEach(0..<gridSize, id: \.self) { col in
                        let position = GridPosition(row: row, col: col)
                        let isSelected = viewModel.selectedCells.contains(position)
                        let isCurrentSelection = viewModel.currentSelection.contains(position)
                        
                        Button(action: {
                            viewModel.selectCell(row: row, col: col)
                        }) {
                            Text(String(viewModel.wordSearchGrid[row][col]))
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(
                                    isSelected ? Constants.Colors.secondaryAccent :
                                    isCurrentSelection ? Constants.Colors.primaryAccent :
                                    Constants.Colors.textPrimary
                                )
                                .frame(width: 30, height: 30)
                                .background(
                                    isSelected ? Constants.Colors.secondaryAccent.opacity(0.3) :
                                    isCurrentSelection ? Constants.Colors.primaryAccent.opacity(0.3) :
                                    Constants.Colors.glassBackground
                                )
                                .cornerRadius(6)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }
        }
        .padding(Constants.Design.spacing)
        .glassmorphism()
    }
}

struct MemoryMatchView: View {
    @ObservedObject var viewModel: PuzzleViewModel
    let puzzle: Puzzle
    
    var body: some View {
        VStack(spacing: Constants.Design.spacing) {
            // Header
            HStack {
                Text(puzzle.title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(Constants.Colors.textPrimary)
                
                Spacer()
                
                Text("Score: \(viewModel.score)")
                    .font(.headline)
                    .foregroundColor(Constants.Colors.primaryAccent)
            }
            
            // Cards Grid
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 8) {
                ForEach(Array(viewModel.memoryCards.enumerated()), id: \.offset) { index, card in
                    MemoryCardView(
                        card: card,
                        isFlipped: card.isFlipped || card.isMatched
                    ) {
                        viewModel.flipCard(at: index)
                    }
                }
            }
            .padding(Constants.Design.spacing)
            .glassmorphism()
            
            Spacer()
        }
        .padding(Constants.Design.spacing)
        .background(Constants.Colors.background.ignoresSafeArea())
    }
}

struct MemoryCardView: View {
    let card: MemoryCard
    let isFlipped: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            ZStack {
                RoundedRectangle(cornerRadius: Constants.Design.smallCornerRadius)
                    .fill(
                        card.isMatched ? Constants.Colors.secondaryAccent.opacity(0.3) :
                        Constants.Colors.glassBackground
                    )
                    .frame(height: 80)
                
                if isFlipped {
                    Text(card.symbol)
                        .font(.title)
                } else {
                    Image(systemName: "questionmark")
                        .font(.title2)
                        .foregroundColor(Constants.Colors.textSecondary)
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
        .rotation3DEffect(
            .degrees(isFlipped ? 0 : 180),
            axis: (x: 0, y: 1, z: 0)
        )
        .animation(.easeInOut(duration: 0.3), value: isFlipped)
    }
}

struct MathChallengeView: View {
    @ObservedObject var viewModel: PuzzleViewModel
    let puzzle: Puzzle
    
    var body: some View {
        VStack(spacing: Constants.Design.largeSpacing) {
            // Header
            HStack {
                Text(puzzle.title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(Constants.Colors.textPrimary)
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text("Score: \(viewModel.score)")
                        .font(.headline)
                        .foregroundColor(Constants.Colors.primaryAccent)
                    
                    Text("Problem \(viewModel.currentProblemIndex + 1)/\(viewModel.mathProblems.count)")
                        .font(.caption)
                        .foregroundColor(Constants.Colors.textSecondary)
                }
            }
            
            // Math Problem
            if let problem = viewModel.currentMathProblem {
                VStack(spacing: Constants.Design.spacing) {
                    Text(problem.displayString)
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(Constants.Colors.textPrimary)
                        .multilineTextAlignment(.center)
                    
                    TextField("Your answer", text: $viewModel.userAnswer)
                        .font(.title)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.center)
                    
                    Button(action: {
                        viewModel.submitMathAnswer()
                    }) {
                        Text("Submit")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Constants.Colors.primaryAccent)
                            .cornerRadius(Constants.Design.cornerRadius)
                    }
                    .disabled(viewModel.userAnswer.isEmpty)
                }
                .padding(Constants.Design.spacing)
                .glassmorphism()
            }
            
            Spacer()
        }
        .padding(Constants.Design.spacing)
        .background(Constants.Colors.background.ignoresSafeArea())
    }
}

#Preview {
    PuzzleView()
}
