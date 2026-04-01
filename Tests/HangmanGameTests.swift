import XCTest
@testable import GamesApp

@MainActor
final class HangmanGameTests: XCTestCase {
    func testInitialization() {
        let state = HangmanGameState()
        
        XCTAssertFalse(state.currentWord.isEmpty)
        XCTAssertTrue(state.guessedLetters.isEmpty)
        XCTAssertEqual(state.wrongGuesses, 0)
        XCTAssertEqual(state.score, 0)
        XCTAssertFalse(state.isGameOver)
        XCTAssertFalse(state.hasWon)
    }
    
    func testCorrectGuess() {
        let state = HangmanGameState()
        let word = state.currentWord
        let firstLetter = word.first!
        
        state.guessLetter(firstLetter)
        
        XCTAssertTrue(state.guessedLetters.contains(firstLetter))
        XCTAssertEqual(state.wrongGuesses, 0) // Should not increment wrong guesses
    }
    
    func testWrongGuess() {
        let state = HangmanGameState()
        let word = state.currentWord
        
        // Find a letter not in the word
        let alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
        let wrongLetter = alphabet.first { letter in
            !word.contains(letter)
        }!
        
        state.guessLetter(wrongLetter)
        
        XCTAssertTrue(state.guessedLetters.contains(wrongLetter))
        XCTAssertEqual(state.wrongGuesses, 1)
    }
    
    func testWinCondition() {
        let state = HangmanGameState()
        let word = state.currentWord
        
        // Guess all letters in the word
        let uniqueLetters = Set(word)
        for letter in uniqueLetters {
            state.guessLetter(letter)
        }
        
        XCTAssertTrue(state.hasWon)
        XCTAssertTrue(state.isGameOver)
        XCTAssertEqual(state.gamesWon, 1)
        XCTAssertEqual(state.score, 10)
    }
    
    func testLoseCondition() {
        let state = HangmanGameState()
        let word = state.currentWord
        
        // Find 8 wrong letters
        let alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
        var wrongCount = 0
        
        for letter in alphabet {
            if !word.contains(letter) && wrongCount < 8 {
                state.guessLetter(letter)
                wrongCount += 1
            }
        }
        
        XCTAssertFalse(state.hasWon)
        XCTAssertTrue(state.isGameOver)
        XCTAssertEqual(state.gamesLost, 1)
        XCTAssertEqual(state.wrongGuesses, 8)
    }
    
    func testDisplayWord() {
        let state = HangmanGameState()
        state.currentWord = "CAT"
        
        // No guesses yet
        XCTAssertEqual(state.getDisplayWord(), "_ _ _")
        
        // Guess 'C'
        state.guessLetter("C")
        XCTAssertEqual(state.getDisplayWord(), "C _ _")
        
        // Guess 'T'
        state.guessLetter("T")
        XCTAssertEqual(state.getDisplayWord(), "C _ T")
        
        // Guess 'A'
        state.guessLetter("A")
        XCTAssertEqual(state.getDisplayWord(), "C A T")
    }
    
    func testCategoryChange() {
        let state = HangmanGameState()
        let initialWord = state.currentWord

        state.setCategory(.food)

        XCTAssertEqual(state.selectedCategory, .food)
        // Word should change when category changes
        XCTAssertNotEqual(state.currentWord, initialWord)
        // Stats should reset
        XCTAssertTrue(state.guessedLetters.isEmpty)
        XCTAssertEqual(state.wrongGuesses, 0)
    }

    func testDuplicateGuessIgnored() {
        let state = HangmanGameState()
        let word = state.currentWord

        // Find a letter not in the word so the first guess is a wrong guess
        let alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
        let wrongLetter = alphabet.first { !word.contains($0) }!

        state.guessLetter(wrongLetter)
        XCTAssertEqual(state.wrongGuesses, 1)
        XCTAssertTrue(state.guessedLetters.contains(wrongLetter))

        // Guess the same letter again — should be ignored entirely
        state.guessLetter(wrongLetter)
        XCTAssertEqual(state.wrongGuesses, 1, "wrongGuesses must not increment on a duplicate guess")
        XCTAssertEqual(state.guessedLetters.filter { $0 == wrongLetter }.count, 1,
                       "guessedLetters must not contain duplicates")
    }

    func testNoGuessAfterGameOver() {
        let state = HangmanGameState()
        let word = state.currentWord

        // Lose the game by making 8 wrong guesses
        let alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
        var wrongCount = 0
        for letter in alphabet {
            if !word.contains(letter) && wrongCount < 8 {
                state.guessLetter(letter)
                wrongCount += 1
            }
        }
        XCTAssertTrue(state.isGameOver)
        XCTAssertEqual(state.wrongGuesses, 8)

        let letterCountBeforeExtra = state.guessedLetters.count

        // Any further guess — even a correct letter — must be ignored
        if let correctLetter = word.first {
            state.guessLetter(correctLetter)
        }

        XCTAssertEqual(state.wrongGuesses, 8, "wrongGuesses must stay at 8 after game over")
        XCTAssertEqual(state.guessedLetters.count, letterCountBeforeExtra,
                       "no new letters should be added after game over")
    }

    func testAllCategoriesProduceWords() {
        let state = HangmanGameState()

        for category in WordCategory.allCases {
            state.setCategory(category)
            XCTAssertFalse(state.currentWord.isEmpty,
                           "currentWord must be non-empty for category \(category.rawValue)")
        }
    }

    func testScoreIncreasesOnWin() {
        let state = HangmanGameState()

        // Win the first game
        for letter in Set(state.currentWord) {
            state.guessLetter(letter)
        }
        XCTAssertTrue(state.hasWon)
        XCTAssertEqual(state.score, 10)

        // Start a second game and win it too
        state.startNewGame()
        for letter in Set(state.currentWord) {
            state.guessLetter(letter)
        }
        XCTAssertTrue(state.hasWon)
        XCTAssertEqual(state.score, 20, "score should be 20 after two wins")
    }

    func testWordExhaustionResetsPool() {
        let state = HangmanGameState()
        state.setCategory(.colors) // 18 words in this category

        // Call startNewGame 25 times (more than one full pass through the 18-word pool)
        // and verify each time that a non-empty word is produced
        for i in 1...25 {
            state.startNewGame()
            XCTAssertFalse(state.currentWord.isEmpty,
                           "currentWord must be non-empty on iteration \(i)")
        }
    }

    func testResetStatsResetsScoreAndCounts() {
        let state = HangmanGameState()

        // Win a game so gamesWon > 0 and score > 0
        for letter in Set(state.currentWord) {
            state.guessLetter(letter)
        }
        XCTAssertGreaterThan(state.gamesWon, 0)
        XCTAssertGreaterThan(state.score, 0)

        state.resetStats()

        XCTAssertEqual(state.score, 0, "score must be 0 after resetStats")
        XCTAssertEqual(state.gamesWon, 0, "gamesWon must be 0 after resetStats")
        XCTAssertEqual(state.gamesLost, 0, "gamesLost must be 0 after resetStats")
    }
}
