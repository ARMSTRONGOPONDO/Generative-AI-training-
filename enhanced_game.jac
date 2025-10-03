"""
Enhanced Number Guessing Game
A sophisticated game that demonstrates Jaseci's walker-node architecture.
"""

import random;

# Main game walker
walker GuessGame {
    has guess: int;
    has player_name: str = "Player";
    has attempts: int = 0;
    has result: str = "";

    # Initialize and start the game
    can start with `root entry {
        print("🎮 Welcome to the Number Guessing Game! 🎮");
        print(f"Player: {self.player_name}");
        print(f"Your guess is: {self.guess}");
        print("---");
        
        self.attempts += 1;
        visit [-->](`?turn);
    }

    # Process the guess when visiting a turn node
    can process_guess with turn entry {
        print(f"The correct number was: {here.correct_number}");
        
        # Check if the guess is correct
        if self.guess == here.correct_number {
            self.result = "win";
            print("🎉 Congratulations! You guessed correctly!");
            print(f"It took you {self.attempts} attempt(s).");
        } elif self.guess < here.correct_number {
            self.result = "too_low";
            print("❌ Sorry, your guess is too low!");
        } else {
            self.result = "too_high";
            print("❌ Sorry, your guess is too high!");
        }
        
        # Display feedback based on how close the guess was
        if self.result != "win" {
            diff = abs(here.correct_number - self.guess);
            if diff <= 1 {
                print("🔥 You're burning hot! So close!");
            } elif diff <= 3 {
                print("🔥 You're getting warm!");
            } else {
                print("❄️ You're cold!");
            }
        }
        
        # Update game stats
        here.total_games += 1;
        if self.result == "win" {
            here.correct_guesses += 1;
        }
        
        print("---");
    }
}

# Game statistics keeper
walker GameStats {
    can view_stats with `turn entry {
        print("📊 Game Statistics 📊");
        
        if (here.total_games == 0) {
            print("No games have been played yet.");
            return;
        }
        
        print(f"Total games played: {here.total_games}");
        print(f"Correct guesses: {here.correct_guesses}");
        
        # Calculate win rate safely
        win_rate = 0;
        if here.total_games > 0 {
            win_rate = (here.correct_guesses * 100) / here.total_games;
        }
        print(f"Win rate: {win_rate}%");
    }
}

# Turn node representing a single game round
node turn {
    has correct_number: int = random.randint(1, 10);
    has total_games: int = 0;
    has correct_guesses: int = 0;
}

# Will run when in CLI mode (not in cloud)
with entry:__main__ {
    # Create a game turn node
    root ++> turn();
    
    # Display welcome message
    print("🎲 Enhanced Number Guessing Game 🎲");
    print("===================================");
    print("Try to guess the randomly generated number!");
    print("---");
    
    # Spawn multiple walkers with different guesses
    root spawn GuessGame(3, player_name="Armstrong");
    root spawn GuessGame(4, player_name="Sophia");
    root spawn GuessGame(5, player_name="Jaseci");
    root spawn GuessGame(7, player_name="AI");
    root spawn GuessGame(9, player_name="Random");
    
    # Skip statistics for now as we're having syntax issues
    print("Game complete!");
}