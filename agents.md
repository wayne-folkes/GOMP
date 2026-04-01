# Agent Guidance for GOMP

This document covers best practices for AI coding agents working in this repository.

---

## Commit Messages — Conventional Commits

All commits must follow the [Conventional Commits](https://www.conventionalcommits.org/) specification.

### Format

```
<type>(<optional scope>): <short description>

[optional body]

[optional footer(s)]
```

- The short description must be **imperative, present tense** ("add", "fix", "remove" — not "added" or "fixes")
- Keep the first line at or under **72 characters**
- No trailing period on the first line

### Types

| Type       | When to use                                              |
|------------|----------------------------------------------------------|
| `feat`     | A new feature or capability visible to the user          |
| `fix`      | A bug fix                                                |
| `refactor` | Code restructuring with no behaviour change              |
| `test`     | Adding or updating tests only                            |
| `docs`     | Documentation changes only                               |
| `chore`    | Build config, dependencies, project setup                |
| `style`    | Formatting, whitespace, naming (no logic change)         |
| `perf`     | A change that improves performance                       |

### Scopes

Use one of these established scopes when the change is limited to that area:

`tictactoe` · `memory` · `hangman` · `dictionary` · `math` · `2048` ·
`statistics` · `ui` · `tests` · `ci`

Omit the scope when a change spans multiple areas or is truly project-wide.

### Examples

```
feat(memory): add card-flip animation on match reveal

fix(hangman): prevent guess submission after game is over

fix(2048): correct tile merge when three equal tiles are in a row

refactor(tictactoe): extract win-detection logic into pure function

test(math): add edge-case tests for division-by-zero guard

perf(statistics): cache computed win-rate to avoid recalculation on scroll

chore(ci): add SwiftLint step to GitHub Actions workflow

docs: add setup instructions to README
```

**Multi-paragraph body example** (use when the "why" is non-obvious):

```
fix(dictionary): handle nil result from DictionaryServicesHelper lookup

DictionaryServicesHelper can return nil for words not in the system
dictionary (e.g. proper nouns). The previous code force-unwrapped the
result, causing a crash when the player entered such a word.

Fixes #42
```

### Anti-Patterns to Avoid

These commit messages from this repo's history are examples of what **not** to do:

| Bad                        | Why it fails                                  | Better alternative                                  |
|----------------------------|-----------------------------------------------|-----------------------------------------------------|
| `more fixes`               | No type, no context, meaningless              | `fix(hangman): correct letter-state reset on replay` |
| `update`                   | Describes nothing                             | `feat(ui): update game grid card shadow style`       |
| `changes`                  | Describes nothing                             | `refactor(memory): simplify card-matching state`     |
| `fix swipe issue`          | Missing type prefix; vague                    | `fix(ui): restore swipe-back gesture on game views`  |
| `add polish to new games`  | Vague; bundles unrelated changes              | Split into one commit per game                       |
| `WIP`                      | Never commit work-in-progress to shared branches | Finish the change before committing                |

---

## Branch Naming

Use lowercase kebab-case with a short descriptive label:

```
feat/hangman-keyboard-accessibility
fix/2048-merge-crash
refactor/statistics-cache
test/memory-game-edge-cases
chore/update-swift-package-deps
```

Avoid generic names like `fix-bugs`, `my-branch`, or `update`.

---

## General Agent Practices

- **One logical change per commit.** If you fix a bug and add a feature, that is two commits.
- **Keep PRs focused.** A PR should address one issue or one feature. Reviewers should be able to understand the full change without context-switching.
- **Run tests before committing.** This project has unit tests under `Tests/`. Confirm they pass with `swift test` before creating a commit.
- **Do not bundle refactors with behaviour changes.** Refactor in one commit, then add the feature in the next. This keeps diffs reviewable and bisectable.
- **Prefer explicit scope over no scope.** When a change touches a single game module (e.g., `TicTacToeGameState.swift`), always include the matching scope.
- **Do not amend pushed commits.** Create a new fix commit instead of force-pushing to a shared branch.
