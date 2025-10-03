# Number Guessing Game

![Game Preview](image.png)

## Overview
This repository contains a sophisticated interactive number guessing game implemented in Jaseci (JAC). The game showcases advanced Jaseci programming patterns including walker-node architecture, multiple game modes, AI players, user interaction, and statistics tracking.

## Features
- Multiple game modes (single round, multi-round, timed challenge)
- Interactive player input with real-time feedback
- AI players with different guessing strategies
- Comprehensive statistics tracking and high score system
- Difficulty levels (easy, medium, hard)
- Hot/cold proximity feedback
- Testing suite for game validation

## How to Run
1. Make sure you have Jaseci installed:
   ```
   pip install jaseci
   ```

2. Run the game:
   ```
   jac run geuss_game5.jac
   ```

3. Select from available modes:
   - Demo mode: Watch AI players compete
   - Interactive mode: Play yourself
   - Quick demo: See multiple walkers guess at once
   - Run tests: Validate game functionality

## Game Mechanics
- The game creates a turn node with a random number based on difficulty level
- In interactive mode, players can:
  - Select difficulty (easy: 1-10, medium: 1-20, hard: 1-50)
  - Choose game mode (single round, multi-round, timed)
  - Get "hot/cold" feedback based on proximity to answer
  - Track personal high scores
- AI players demonstrate different strategic approaches
  - BinaryAI uses binary search algorithm (efficient)
  - RandomAI uses random guessing with memory (less efficient)
- Game statistics track win rates, common numbers, and more

## Code Architecture
The game is structured in a modular design:
- `geuss_game5.jac`: Core game logic and entry point
- `interactive_mode.jac`: Extended features for user interaction and AI
- Global configuration system for game settings
- Multiple specialized walkers:
  - `GuessGame`: Core game walker for guessing logic
  - `GameStats`: Statistics tracking walker
  - `UserPlayer`: Interactive player interface
  - `AIPlayer`: Computer player with strategic thinking
  - `TestGuessGame`: Test suite for validation

## Technical Features
- Dynamic difficulty settings
- Time-based challenges
- Binary search vs. random search AI comparison
- Multi-round gameplay
- Persistent high scores
- Comprehensive test suite
- Hot/cold proximity feedback

## License
Open source under MIT license

## Author
Armstrong Opondo