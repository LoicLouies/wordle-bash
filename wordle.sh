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
      draw ${#ENTRY} $ENTRY
    done  
  done
}

drawLine() {
  for (( i = 0; i < $1; i++ )); do
    echo -n "+---"
  done
  echo "+"
}

draw() {
  echo
  drawLine $1
  for (( i = 0; i < $1; i++ )); do
    echo -n "│ ${ENTRY:i:1} "
  done
  echo "│"

  drawLine $1
}

main