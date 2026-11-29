#!/bin/bash

main() {
  WORD="SWEATER"
  FOUND=false
  CHECKLIST=$(setInitialCheckList ${#WORD})

  while ! $FOUND; do
    clear
    draw ${#WORD} $WORD
    echo "Enter your guess:"
    read -p "> " GUESS
  done
}

drawLine() {
  for (( i = 0; i < $1; i++ )); do
    echo -n "+---"
  done
  echo "+"
}

draw() {
  drawLine $1

  for (( i = 0; i < $1; i++ )); do
    echo -n "│ ${WORD:i:1} "
  done
  echo "│"

  drawLine $1
}

setInitialCheckList() {
  TEMP=()
  for (( i = 0; i < $1; i++)); do
    TEMP+=(0)
  done
  echo ${TEMP[@]}
}

main