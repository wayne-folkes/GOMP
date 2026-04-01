import SwiftUI
import Combine

/// A shared protocol describing the common interface for all GOMP mini-games.
///
/// `GOMPGame` captures the subset of state and behaviour that is genuinely shared
/// across the game-state objects in this app (TicTacToe, Hangman, Memory, MathQuiz,
/// 2048, and Dictionary). It intentionally keeps its surface area small so that
/// conformance is natural rather than forced.
///
/// ## Conformance is additive and incremental
/// Existing game-state classes do not yet conform to this protocol.
/// Conformance can be added one game at a time by adding the protocol to each
/// class declaration, e.g.:
///
/// ```swift
/// class HangmanGameState: ObservableObject, GOMPGame { … }
/// ```
///
/// For any game that uses a different reset-method name (e.g. `resetGame()` in
/// TicTacToe, or `startNewQuiz()` in MathQuiz), add a thin forwarding method
/// `func startNewGame() { resetGame() }` to satisfy the requirement without
/// changing existing call sites.
///
/// ## Design notes
/// - `score` is omitted as an absolute requirement because `TicTacToeGameState`
///   has no numeric score. Games that do track a score expose it separately.
/// - The protocol is intentionally narrow: game-specific properties such as
///   `board`, `currentWord`, `grid`, etc. remain on the concrete types.
@MainActor
protocol GOMPGame: ObservableObject {

    // MARK: - Required properties

    /// Whether the current game session has ended (win, loss, or draw).
    ///
    /// Implementations must publish changes to this property so that SwiftUI
    /// views can react automatically. Declaring it `@Published` in the concrete
    /// class satisfies this requirement.
    var isGameOver: Bool { get }

    // MARK: - Required methods

    /// Reset all game state and begin a fresh round.
    ///
    /// The canonical name across the app is `startNewGame()`. Games that
    /// currently use a different name (`resetGame()`, `startNewQuiz()`) should
    /// add a forwarding implementation rather than renaming the existing method.
    func startNewGame()
}

// MARK: - Optional score extension

/// Games that track a numeric score may conform to `GOMPScoredGame` in addition
/// to `GOMPGame`. This keeps `score` out of the base protocol so that
/// score-less games (e.g. TicTacToe) are not forced into an awkward conformance.
@MainActor
protocol GOMPScoredGame: GOMPGame {

    /// The player's current score for this game session.
    var score: Int { get }
}
