# Wordle in Bash

A terminal version of Wordle, written in pure Bash. Guess the hidden English word in 6 tries.

Unlike the original game, the word length changes every game: the secret word has **5 to 10 letters**, and the grid adapts to it. The header shows the length and the number of tries left.

```
Guess the 7-letter word (4 tries left)

+---+---+---+---+---+---+---+
| B | E | T | W | E | E | N |     green  = right letter, right spot
+---+---+---+---+---+---+---+     yellow = right letter, wrong spot
| N | E | T | W | O | R | K |     gray   = letter not in the word
+---+---+---+---+---+---+---+
|   |   |   |   |   |   |   |
+---+---+---+---+---+---+---+
```

## How to play

```bash
chmod +x wordle.sh
./wordle.sh
```

| Key | Action |
|---|---|
| `a`–`z` | type a letter (converted to uppercase) |
| `Backspace` | delete the last letter |
| `Enter` | submit the word (only when every tile is filled) |

A guess is only accepted if it exists in the dictionary. Otherwise, a message is shown and the player has to type another word.

## Files

| File | Content |
|---|---|
| `wordle.sh` | the game |
| `words.txt` | 500 common English words of 5 to 10 letters (100 of 5, 6 and 7 letters, 90 of 8, 60 of 9 and 50 of 10). The secret word is picked from this list at random each game |
| `dictionary.txt` | ~370,000 English words, used to check that a guess is a real word |

The three files must be in the same folder. The script finds them relative to its own location, so it can be launched from anywhere.

Requirements: Bash 3.2 or newer (works with the default Bash on macOS), plus the standard `grep`, `sed` and `tr` commands.

## Game logic

### Activity diagram

```mermaid
flowchart TD
    A([Start]) --> B[checkFiles]
    B -->|file missing| Z1([Exit with error])
    B --> C[pickWord: choose a random word from words.txt<br/>its length sets the width of the grid]
    C --> D{Tries left?}
    D -->|no| L([Game over: reveal the word])
    D -->|yes| E[entry = empty]
    E --> F[drawBoard]
    F --> G[/Read one key/]
    G --> H{Which key?}
    H -->|letter and entry not full| I[Add letter in uppercase] --> F
    H -->|Backspace| J[Remove last letter] --> F
    H -->|other key| F
    H -->|Enter| K{Entry complete?}
    K -->|no| F
    K -->|yes| M{isValidWord?}
    M -->|no| N[Show 'not in the dictionary' message, clear entry] --> F
    M -->|yes| O[evaluate the guess, save guess and result]
    O --> P{guess == WORD?}
    P -->|yes| W([Win: show number of tries])
    P -->|no| D
```

### Sequence of function calls for one guess

```mermaid
sequenceDiagram
    actor Player
    participant main
    participant drawBoard
    participant isValidWord
    participant evaluate

    loop until Enter on a full word
        main->>drawBoard: drawBoard(entry)
        drawBoard->>drawBoard: drawLine / drawRow for each row
        Player->>main: key press
    end
    main->>isValidWord: isValidWord(entry)
    alt word not in dictionary.txt
        isValidWord-->>main: failure
        main->>drawBoard: redraw with error message
    else valid word
        isValidWord-->>main: success
        main->>evaluate: evaluate(entry)
        evaluate-->>main: status string, e.g. "GYXXG"
        main->>main: append to GUESSES and RESULTS
    end
```

### How a guess is scored (`evaluate`)

Each tile gets a status: `G` (green), `Y` (yellow) or `X` (gray). The function makes two passes so that repeated letters are counted correctly:

```mermaid
flowchart LR
    A[Guess + WORD] --> B["Pass 1: same letter at same index → G<br/>otherwise X, and keep the word's letter in 'remaining'"]
    B --> C["Pass 2: for each non-G tile, if its letter is in 'remaining' → Y<br/>and remove that letter from 'remaining'"]
    C --> D[Status string]
```

Example with the secret word `CHEST`:

| Guess | Result | Why |
|---|---|---|
| `TEETH` | `Y X G X Y` | `CHEST` has one `E` (taken by the green tile) and one `T` (taken by the first `T`), so the other `E` and `T` stay gray |
| `CHESS` | `G G G G X` | the first `S` is green, so the second `S` has no `S` left to match |

## Functions

| Function | Arguments | Role |
|---|---|---|
| `main` | none | Runs the game: picks the word, reads the keys, validates and scores each guess, and detects the win or loss |
| `checkFiles` | none | Exits with an error if `words.txt` or `dictionary.txt` is missing |
| `pickWord` | none | Prints a random line of `words.txt`, in uppercase |
| `isValidWord` | `$1` = word | Succeeds (exit code 0) if the word is an exact line of `dictionary.txt`, ignoring case |
| `evaluate` | `$1` = guess | Compares the guess with `WORD` and prints one status letter per tile (`G`, `Y` or `X`) |
| `drawBoard` | `$1` = word being typed | Clears the screen, shows the word length and tries left, then draws the whole grid and the message under it |
| `drawLine` | `$1` = number of tiles | Draws a horizontal border `+---+---+…+` |
| `drawRow` | `$1` = letters, `$2` = statuses | Draws one row of tiles, colored according to the statuses |

### Global variables

| Variable | Role |
|---|---|
| `WORD` | the secret word, in uppercase. Every function uses `${#WORD}` for the number of tiles, so any length works |
| `MAX_TRIES` | number of tries allowed (6, whatever the length: a longer word gives more clues per guess) |
| `GUESSES` | array of previous guesses |
| `RESULTS` | array of their status strings, in the same order |
| `MESSAGE` | text shown under the grid, e.g. when a word is not in the dictionary |
| `GREEN`, `YELLOW`, `GRAY`, `RESET` | ANSI escape codes used to color the tiles |

## Word lists

- `words.txt` was built from the most frequent English words of each length from 5 to 10 letters. Proper nouns, slang, plurals, conjugated verbs (`-ed`, `-ing`) and offensive words were removed.
- `dictionary.txt` comes from the [dwyl/english-words](https://github.com/dwyl/english-words) list (`words_alpha.txt`).
