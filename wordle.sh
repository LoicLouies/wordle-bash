#!/bin/bash

WORD="SWEATER"
MAX_TRIES=6

GREEN=$'\e[30;42m'   # bonne lettre, bonne place
YELLOW=$'\e[30;43m'  # bonne lettre, mauvaise place
GRAY=$'\e[97;100m'   # lettre absente du mot
RESET=$'\e[0m'

GUESSES=()   # les mots déjà proposés
RESULTS=()   # leur résultat, ex : "GYXXGXX" (G = vert, Y = jaune, X = gris)

main() {
  local entry key

  while (( ${#GUESSES[@]} < MAX_TRIES )); do
    entry=""

    # Saisie d'un mot, lettre par lettre
    while true; do
      drawBoard "$entry"
      IFS= read -rsn 1 key || exit 1   # quitte si l'entrée est fermée

      if [[ -z $key ]]; then
        # Entrée : on valide seulement si le mot est complet
        (( ${#entry} == ${#WORD} )) && break
      elif [[ $key == $'\x7f' || $key == $'\b' ]]; then
        # Retour arrière : on efface la dernière lettre
        entry=${entry%?}
      elif [[ $key =~ ^[a-zA-Z]$ ]] && (( ${#entry} < ${#WORD} )); then
        # Une lettre : on l'ajoute en majuscule
        entry+=$(tr '[:lower:]' '[:upper:]' <<< "$key")
      fi
    done

    GUESSES+=("$entry")
    RESULTS+=("$(evaluate "$entry")")

    if [[ $entry == "$WORD" ]]; then
      drawBoard ""
      echo "Bravo ! Trouvé en ${#GUESSES[@]} essai(s)."
      return
    fi
  done

  drawBoard ""
  echo "Perdu ! Le mot était $WORD."
}

# Compare un essai au mot secret et renvoie une lettre de statut par case.
# Deux passes pour gérer correctement les lettres en double.
evaluate() {
  local guess=$1 remaining="" c i
  local -a res

  # 1re passe : les lettres bien placées
  for (( i = 0; i < ${#WORD}; i++ )); do
    if [[ ${guess:i:1} == "${WORD:i:1}" ]]; then
      res[i]=G
    else
      res[i]=X
      remaining+=${WORD:i:1}   # lettres du mot encore "disponibles"
    fi
  done

  # 2e passe : les lettres présentes mais mal placées
  for (( i = 0; i < ${#WORD}; i++ )); do
    [[ ${res[i]} == G ]] && continue
    c=${guess:i:1}
    if [[ $remaining == *"$c"* ]]; then
      res[i]=Y
      remaining=${remaining/"$c"/}   # on consomme cette lettre une seule fois
    fi
  done

  printf '%s' "${res[@]}"
}

drawBoard() {
  local current=$1 row
  clear
  echo
  drawLine ${#WORD}
  for (( row = 0; row < MAX_TRIES; row++ )); do
    if (( row < ${#GUESSES[@]} )); then
      drawRow "${GUESSES[row]}" "${RESULTS[row]}"   # essai précédent, en couleur
    elif (( row == ${#GUESSES[@]} )); then
      drawRow "$current" ""                         # ligne en cours de saisie
    else
      drawRow "" ""                                 # ligne vide
    fi
    drawLine ${#WORD}
  done
  echo
}

drawLine() {
  local i
  for (( i = 0; i < $1; i++ )); do
    echo -n "+---"
  done
  echo "+"
}

# $1 = les lettres de la ligne, $2 = leurs statuts (vide si pas encore validé)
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