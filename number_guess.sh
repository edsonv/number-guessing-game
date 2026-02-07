#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

MIN=1
MAX=1000
RANDOM_NUM=$((MIN + RANDOM % (MAX - MIN + 1)))

MAIN () {
  echo "Enter your username:"
  read USERNAME
  USERNAME_RESULT=$($PSQL "SELECT COUNT(*) AS games_played, MIN(guesses) AS best_game FROM games WHERE username='$USERNAME' GROUP BY username;")

  if [[ -z $USERNAME_RESULT ]]
  then
    echo "Welcome, $USERNAME! It looks like this is your first time here."
  else
    echo $USERNAME_RESULT | while IFS="|" read GAMES_PLAYED BEST_GAME
    do
      echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
    done
  fi

  GUESS_LOOP
}

GUESS_LOOP () {
  if [[ $1 ]]
  then
    echo -e "$1"
  else
    echo -e "\nGuess the secret number between $MIN and $MAX:"
  fi

  read GUESS

  if [[ ! $GUESS =~ ^[0-9]{1,4}$ ]]
  then
    GUESS_LOOP "\nThat is not an integer, guess again:"
  else
    echo $GUESS
  fi
}

MAIN