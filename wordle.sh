#!/bin/bash

WORD="SWEATER"

main() {
  FOUND=false
  ENTRY=""

  while ! $FOUND; do
    clear

    while [ ${#ENTRY} -lt ${#WORD} ]; do
      IFS= read -rn 1 -s key
      clear
      ENTRY+="$key"
      drawGuess ${#WORD} $ENTRY
      drawEmpty ${#WORD}
      drawEmpty ${#WORD}
      drawEmpty ${#WORD}
      drawEmpty ${#WORD}
    done  
  done
}

drawLine() {
  for (( i = 0; i < $1; i++ )); do
    echo -n "+---"
  done
  echo "+"
}

drawGuess() {
  echo
  drawLine $1
  for (( i = 0; i < $1; i++ )); do
    if [[ -z ${ENTRY:i:1} ]]; then
      echo -n "│   "
    else  
      echo -n "│ ${ENTRY:i:1} "
    fi
  done
  echo "│"

  drawLine $1
}

drawEmpty() {
  drawLine $1
  for (( i = 0; i < $1; i++ )); do
    echo -n "│   "
  done
  echo "│"

  drawLine $1
}

##Faire matrice checklist
##Garder en mémoire les Guess précédents


main