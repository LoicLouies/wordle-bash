#!/bin/bash
#
# Wordle in the terminal, written in Bash.
# Guess the hidden English word (5 to 10 letters) in 6 tries.
# The length of the word changes every game, and the grid adapts to it.
#
# Files used (must be in the same folder as this script):
#   words.txt       500 common English words of 5 to 10 letters,
#                   one of them is picked at random each game
#   dictionary.txt  every allowed English word, used to validate guesses

# --- Configuration ----------------------------------------------------------

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORDS_FILE="$SCRIPT_DIR/words.txt"
DICT_FILE="$SCRIPT_DIR/dictionary.txt"
MAX_TRIES=6   # same for every length: longer words give more clues per guess

# ANSI color codes for the tiles
GREEN=$'\e[30;42m'   # right letter, right spot
YELLOW=$'\e[30;43m'  # right letter, wrong spot
GRAY=$'\e[97;100m'   # letter not in the word
RESET=$'\e[0m'

# --- Game state -------------------------------------------------------------

WORD=""      # the secret word, in uppercase
GUESSES=()   # previous guesses
RESULTS=()   # their results, e.g. "GYXXG" (G = green, Y = yellow, X = gray)
MESSAGE=""   # info shown under the grid (invalid word, etc.)

# --- Main loop --------------------------------------------------------------

main() {
  local entry key

  checkFiles
  WORD=$(pickWord)

  while (( ${#GUESSES[@]} < MAX_TRIES )); do
    entry=""

    # Read one guess, key by key
    while true; do
      drawBoard "$entry"
      IFS= read -rsn 1 key || exit 1   # quit if input is closed
      MESSAGE=""

      if [[ -z $key ]]; then
        # Enter: only submit a complete word that exists in the dictionary
        if (( ${#entry} == ${#WORD} )); then
          if isValidWord "$entry"; then
            break
          fi
          MESSAGE="\"$entry\" is not in the dictionary, try another word."
          entry=""
        fi
      elif [[ $key == $'\x7f' || $key == $'\b' ]]; then
        # Backspace: remove the last letter
        entry=${entry%?}
      elif [[ $key =~ ^[a-zA-Z]$ ]] && (( ${#entry} < ${#WORD} )); then
        # A letter: add it in uppercase (tr works on old Bash versions too)
        entry+=$(tr '[:lower:]' '[:upper:]' <<< "$key")
      fi
    done

    GUESSES+=("$entry")
    RESULTS+=("$(evaluate "$entry")")

    if [[ $entry == "$WORD" ]]; then
      drawBoard ""
      local n=${#GUESSES[@]}
      echo "Well done! You found it in $n $( (( n == 1 )) && echo try || echo tries)."
      return
    fi
  done

  drawBoard ""
  echo "Game over! The word was $WORD."
}

# --- Word files -------------------------------------------------------------

# Stop with an error if one of the word files is missing.
checkFiles() {
  local f
  for f in "$WORDS_FILE" "$DICT_FILE"; do
    if [[ ! -f $f ]]; then
      echo "Error: missing file $f" >&2
      exit 1
    fi
  done
}

# Print a random word from words.txt, in uppercase.
pickWord() {
  local count line
  count=$(grep -c . "$WORDS_FILE")
  line=$(( RANDOM % count + 1 ))
  sed -n "${line}p" "$WORDS_FILE" | tr -d '\r' | tr '[:lower:]' '[:upper:]'
}

# Succeed if $1 is an exact line of dictionary.txt (case-insensitive).
isValidWord() {
  grep -qixF "$1" "$DICT_FILE"
}

# --- Game logic -------------------------------------------------------------

# Compare a guess with the secret word and print one status letter per tile.
# Two passes so that repeated letters are handled correctly.
evaluate() {
  local guess=$1 remaining="" c i
  local -a res

  # Pass 1: letters in the right spot
  for (( i = 0; i < ${#WORD}; i++ )); do
    if [[ ${guess:i:1} == "${WORD:i:1}" ]]; then
      res[i]=G
    else
      res[i]=X
      remaining+=${WORD:i:1}   # letters of the word still "available"
    fi
  done

  # Pass 2: letters in the word but in the wrong spot
  for (( i = 0; i < ${#WORD}; i++ )); do
    [[ ${res[i]} == G ]] && continue
    c=${guess:i:1}
    if [[ $remaining == *"$c"* ]]; then
      res[i]=Y
      remaining=${remaining/"$c"/}   # each letter can only be used once
    fi
  done

  printf '%s' "${res[@]}"
}

# --- Display ----------------------------------------------------------------

# Clear the screen and draw the full grid.
# $1 = the word currently being typed
drawBoard() {
  local current=$1 row left=$(( MAX_TRIES - ${#GUESSES[@]} ))
  clear
  echo "Guess the ${#WORD}-letter word ($left $( (( left == 1 )) && echo try || echo tries) left)"
  echo
  drawLine ${#WORD}
  for (( row = 0; row < MAX_TRIES; row++ )); do
    if (( row < ${#GUESSES[@]} )); then
      drawRow "${GUESSES[row]}" "${RESULTS[row]}"   # previous guess, colored
    elif (( row == ${#GUESSES[@]} )); then
      drawRow "$current" ""                         # row being typed
    else
      drawRow "" ""                                 # empty row
    fi
    drawLine ${#WORD}
  done
  echo
  [[ -n $MESSAGE ]] && echo "$MESSAGE"
}

# Draw a horizontal border: +---+---+...+
# $1 = number of tiles
drawLine() {
  local i
  for (( i = 0; i < $1; i++ )); do
    echo -n "+---"
  done
  echo "+"
}

# Draw one row of tiles.
# $1 = the letters of the row, $2 = their statuses (empty if not submitted yet)
drawRow() {
  local letters=$1 statuses=$2 c color i
  for (( i = 0; i < ${#WORD}; i++ )); do
    c=${letters:i:1}
    case ${statuses:i:1} in
      G) color=$GREEN ;;
      Y) color=$YELLOW ;;
      X) color=$GRAY ;;
      *) color="" ;;
    esac
    echo -n "|${color} ${c:- } ${RESET}"
  done
  echo "|"
}

main
