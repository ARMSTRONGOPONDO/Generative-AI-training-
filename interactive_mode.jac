"""
Interactive mode extension for Number Guessing Game
This file contains the interactive mode implementation where a real player
can make guesses and play the game through console input.
"""

# User interaction walker
walker UserPlayer {
    has name: str = "You";
    has total_attempts: int = 0;
    has wins: int = 0;
    has best_score: int = 100;  # Lower is better
    has start_time: float;
    has current_round: int = 1;
    
    # Start interactive game
    can start_game with `root entry {
        # Set difficulty
        print("🎮 Number Guessing Game - Interactive Mode 🎮");
        print("Select difficulty:");
        print("1. Easy (1-10)");
        print("2. Medium (1-20)");
        print("3. Hard (1-50)");
        
        difficulty_choice = std.input("Enter your choice (1-3): ");
        
        for cfg in -->node::GAME_CONFIG {
            if (difficulty_choice == "1") {
                cfg.difficulty = "easy";
                cfg.max_number = 10;
            } elif (difficulty_choice == "2") {
                cfg.difficulty = "medium";
                cfg.max_number = 20;
            } elif (difficulty_choice == "3") {
                cfg.difficulty = "hard";
                cfg.max_number = 50;
            } else {
                print("Invalid choice. Using easy difficulty.");
                cfg.difficulty = "easy";
                cfg.max_number = 10;
            }
        }
        
        # Set game mode
        print("\nSelect game mode:");
        print("1. Single round");
        print("2. Multi-round");
        print("3. Timed challenge");
        
        mode_choice = std.input("Enter your choice (1-3): ");
        if (mode_choice == "1") {
            config.game_mode = "single";
            config.max_rounds = 1;
        } elif (mode_choice == "2") {
            config.game_mode = "multi";
            rounds = std.input("How many rounds? (1-10): ");
            try {
                config.max_rounds = int(rounds);
                if (config.max_rounds < 1) config.max_rounds = 3;
                if (config.max_rounds > 10) config.max_rounds = 10;
            } catch {
                print("Invalid input. Using 3 rounds.");
                config.max_rounds = 3;
            }
        } elif (mode_choice == "3") {
            config.game_mode = "timed";
            time_input = std.input("Time limit in seconds (10-60): ");
            try {
                config.time_limit = float(time_input);
                if (config.time_limit < 10) config.time_limit = 10;
                if (config.time_limit > 60) config.time_limit = 60;
            } catch {
                print("Invalid input. Using 30 seconds.");
                config.time_limit = 30.0;
            }
        } else {
            print("Invalid choice. Using single round mode.");
            config.game_mode = "single";
            config.max_rounds = 1;
        }
        
        # Get player name
        self.name = std.input("\nEnter your name: ");
        if (!self.name) self.name = "Player";
        
        # Start game loop
        print("\n" + "="*40);
        print(f"Game starting! Difficulty: {config.difficulty}, Mode: {config.game_mode}");
        print("="*40 + "\n");
        
        self.start_time = time.time();
        self.play_round();
    }
    
    # Play a single round
    can play_round {
        # Get config
        config = -->node::GAME_CONFIG;
        
        # Create a new turn node for this round
        root ++> turn();
        
        # Show round info
        print(f"\nRound {self.current_round}/{config.max_rounds}");
        print(f"Guess a number between {config.min_number} and {config.max_number}");
        
        # Game loop for current round
        attempts = 0;
        has_won = false;
        round_start_time = time.time();
        
        # Get config again
        config = -->node::GAME_CONFIG;
        
        while (!has_won) {
            # Check time limit for timed mode
            if (config.game_mode == "timed") {
                elapsed = time.time() - self.start_time;
                remaining = config.time_limit - elapsed;
                
                if (remaining <= 0) {
                    print("\n⏰ Time's up! Game over!");
                    self.show_final_score();
                    return;
                }
                
                print(f"Time remaining: {remaining:.1f} seconds");
            }
            
            # Get user guess
            guess_input = std.input("Your guess: ");
            try {
                guess = int(guess_input);
            } catch {
                print("Invalid input. Please enter a number.");
                continue;
            }
            
            # Check if guess is in range
            if (guess < config.min_number || guess > config.max_number) {
                print(f"Please enter a number between {config.min_number} and {config.max_number}");
                continue;
            }
            
            # Process guess
            attempts += 1;
            self.total_attempts += 1;
            
            # Visit the turn node with the guess
            g_walker = spawn GuessGame(guess, player_name=self.name);
            correct_num = g_walker.visit_node(-->);
            
            # Check if won
            if (g_walker.result == "win") {
                has_won = true;
                self.wins += 1;
                
                # Update best score
                if (attempts < self.best_score) {
                    self.best_score = attempts;
                }
                
                # Update high scores
                if (!config.high_scores[self.name] || 
                    attempts < config.high_scores[self.name]) {
                    config.high_scores[self.name] = attempts;
                    print("🏆 New personal best!");
                }
            }
        }
        
        # Round complete
        round_time = time.time() - round_start_time;
        print(f"Round completed in {round_time:.1f} seconds with {attempts} attempts");
        
        # Check if game should continue
        self.current_round += 1;
        if (config.game_mode == "multi" && self.current_round <= config.max_rounds) {
            print("\nMoving to next round...");
            self.play_round();
        } elif (config.game_mode == "timed" && 
               (time.time() - self.start_time) < config.time_limit) {
            print("\nMoving to next round...");
            self.play_round();
        } else {
            self.show_final_score();
        }
    }
    
    # Show final score and stats
    can show_final_score {
        # Get config
        config = -->[-1];
        
        total_time = time.time() - self.start_time;
        
        print("\n" + "="*40);
        print("🏁 Game Over! 🏁");
        print(f"Player: {self.name}");
        print(f"Rounds played: {self.current_round - 1}");
        print(f"Total attempts: {self.total_attempts}");
        print(f"Wins: {self.wins}");
        if (self.wins > 0) {
            print(f"Best score: {self.best_score} attempts");
        }
        print(f"Total time: {total_time:.1f} seconds");
        
        # Show high scores
        if (config.high_scores) {
            print("\n🏆 High Scores 🏆");
            sorted_scores = [];
            for player, score in config.high_scores {
                sorted_scores.append([player, score]);
            }
            sorted_scores = sorted(sorted_scores, key=lambda x: x[1]);
            
            for i=0 to min(5, len(sorted_scores)) {
                player = sorted_scores[i][0];
                score = sorted_scores[i][1];
                print(f"{i+1}. {player}: {score} attempts");
            }
        }
        
        print("="*40);
        
        # Ask to play again
        play_again = std.input("\nPlay again? (y/n): ");
        if (play_again.lower() == "y") {
            # Reset game state
            self.current_round = 1;
            self.total_attempts = 0;
            self.wins = 0;
            # Start new game
            self.start_game();
        } else {
            print("Thanks for playing!");
        }
    }
}

# AI player walker
walker AIPlayer {
    has name: str;
    has min_val: int;
    has max_val: int;
    has guesses: list = [];
    has last_result: str;
    
    # Make a strategic guess
    can make_guess with `root entry {
        # First guess is in the middle of the range
        if (!self.guesses) {
            guess = int((self.max_val + self.min_val) / 2);
        } else {
            # Binary search strategy
            if (self.last_result == "too_low") {
                self.min_val = self.guesses[-1] + 1;
            } elif (self.last_result == "too_high") {
                self.max_val = self.guesses[-1] - 1;
            }
            
            # Calculate next guess
            guess = int((self.max_val + self.min_val) / 2);
            
            # If range is invalid, reset
            if (self.min_val > self.max_val) {
                # Get config
                config = -->node::GAME_CONFIG;
                self.min_val = config.min_number;
                self.max_val = config.max_number;
                guess = random.randint(self.min_val, self.max_val);
            }
        }
        
        self.guesses.append(guess);
        return guess;
    }
}

# Test walker to validate game functionality
walker TestGuessGame {
    has tests_run: int = 0;
    has tests_passed: int = 0;
    
    can run_tests with `root entry {
        print("🧪 Running tests for Guess Game 🧪");
        
        # Get config
        config = -->node::GAME_CONFIG;
        
        # Test 1: Correct number in range
        print("\nTest 1: Correct number in range");
        for i=0 to 10 {
            root ++> turn();
            turn_node = -->[-1];
            correct = turn_node.correct_number;
            if (correct >= config.min_number && correct <= config.max_number) {
                print(f"✓ Correct number {correct} is in range {config.min_number}-{config.max_number}");
                self.tests_passed += 1;
            } else {
                print(f"✗ Correct number {correct} is NOT in range {config.min_number}-{config.max_number}");
            }
            self.tests_run += 1;
        }
        
        # Test 2: Guess processing
        print("\nTest 2: Guess processing");
        root ++> turn();
        turn_node = -->[-1];
        correct = turn_node.correct_number;
        
        # Test too low
        g_walker = spawn GuessGame(correct - 1, player_name="Tester");
        g_walker.visit_node(turn_node);
        if (g_walker.result == "too_low") {
            print("✓ Too low guess correctly identified");
            self.tests_passed += 1;
        } else {
            print("✗ Too low guess not correctly identified");
        }
        self.tests_run += 1;
        
        # Test too high
        g_walker = spawn GuessGame(correct + 1, player_name="Tester");
        g_walker.visit_node(turn_node);
        if (g_walker.result == "too_high") {
            print("✓ Too high guess correctly identified");
            self.tests_passed += 1;
        } else {
            print("✗ Too high guess not correctly identified");
        }
        self.tests_run += 1;
        
        # Test correct
        g_walker = spawn GuessGame(correct, player_name="Tester");
        g_walker.visit_node(turn_node);
        if (g_walker.result == "win") {
            print("✓ Correct guess correctly identified");
            self.tests_passed += 1;
        } else {
            print("✗ Correct guess not correctly identified");
        }
        self.tests_run += 1;
        
        # Test 3: Game statistics
        print("\nTest 3: Game statistics");
        if (turn_node.total_games == 3) {
            print("✓ Game statistics correctly tracking number of games");
            self.tests_passed += 1;
        } else {
            print(f"✗ Game statistics not correctly tracking number of games (found {turn_node.total_games}, expected 3)");
        }
        self.tests_run += 1;
        
        # Test 4: AI player
        print("\nTest 4: AI Player");
        ai = spawn AIPlayer("TestAI", config.min_number, config.max_number);
        guess = ai.make_guess();
        if (guess >= config.min_number && guess <= config.max_number) {
            print("✓ AI player makes valid guesses");
            self.tests_passed += 1;
        } else {
            print("✗ AI player makes invalid guesses");
        }
        self.tests_run += 1;
        
        # Summary
        print("\n" + "="*40);
        print(f"Tests completed: {self.tests_run}");
        print(f"Tests passed: {self.tests_passed}");
        print(f"Success rate: {(self.tests_passed/self.tests_run)*100:.1f}%");
        print("="*40);
    }
}

# Demo AI game simulation
can simulate_ai_game {
    print("🤖 AI Game Simulation 🤖");
    
    # Get config
    config = -->node::GAME_CONFIG;
    
    # Create a game turn
    root ++> turn();
    turn_node = -->[-1];
    correct = turn_node.correct_number;
    
    # Create AI players
    ai1 = spawn AIPlayer("BinaryAI", config.min_number, config.max_number);
    ai2 = spawn AIPlayer("RandomAI", config.min_number, config.max_number);
    
    print(f"Secret number is: {correct}");
    
    # Simulation loop
    max_turns = 10;
    ai1_turns = 0;
    ai2_turns = 0;
    ai1_won = false;
    ai2_won = false;
    
    # AI 1 uses binary search
    while (!ai1_won && ai1_turns < max_turns) {
        guess = ai1.make_guess();
        g_walker = spawn GuessGame(guess, player_name=ai1.name);
        g_walker.visit_node(turn_node);
        ai1.last_result = g_walker.result;
        ai1_turns += 1;
        
        print(f"{ai1.name} guessed {guess} - {g_walker.result}");
        
        if (g_walker.result == "win") {
            ai1_won = true;
            print(f"{ai1.name} won in {ai1_turns} turns!");
        }
    }
    
    # Reset turn for AI 2
    root ++> turn();
    turn_node = -->[-1];
    correct = turn_node.correct_number;
    
    # AI 2 uses random guessing with memory
    used_guesses = {};
    while (!ai2_won && ai2_turns < max_turns) {
        # Random guess that hasn't been tried
        guess = random.randint(config.min_number, config.max_number);
        while (str(guess) in used_guesses) {
            guess = random.randint(config.min_number, config.max_number);
        }
        used_guesses[str(guess)] = true;
        
        ai2.guesses.append(guess);
        g_walker = spawn GuessGame(guess, player_name=ai2.name);
        g_walker.visit_node(turn_node);
        ai2_turns += 1;
        
        print(f"{ai2.name} guessed {guess} - {g_walker.result}");
        
        if (g_walker.result == "win") {
            ai2_won = true;
            print(f"{ai2.name} won in {ai2_turns} turns!");
        }
    }
    
    # Compare performance
    print("\n" + "="*40);
    print("AI Performance Comparison");
    print(f"BinaryAI: {ai1_turns} turns, {'Won' if ai1_won else 'Lost'}");
    print(f"RandomAI: {ai2_turns} turns, {'Won' if ai2_won else 'Lost'}");
    print("="*40);
}