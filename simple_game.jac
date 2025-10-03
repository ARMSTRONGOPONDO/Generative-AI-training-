"""A Number Guessing Game"""

import random;

walker GuessGame {
    has guess: int;

    can start with `root entry {
        print("Welcome to the Number Guessing Game!");
        print(f"Your guess is: {self.guess}");
        visit [-->](`?turn);
    }

    can process_guess with turn entry {
        print(f"The correct number was: {here.correct_number}");
        if self.guess == here.correct_number {
            print("🎉 Congratulations! You guessed correctly!");
        } else {
            print("❌ Sorry, that's not correct. Better luck next time!");
        }
        print("---");
    }
}

node turn {
    has correct_number: int = random.randint(1, 10);
}

# Will run when in CLI mode (not in cloud)
with entry:__main__ {
    root ++> turn();
    root spawn GuessGame(3);
    root spawn GuessGame(4);
    root spawn GuessGame(5);
    root spawn GuessGame(6);
}