#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

MIN=1
MAX=1000
RANDOM_NUM=$((MIN + RANDOM % (MAX - MIN + 1)))
GUESSES_COUNT=0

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

GUESS_LOOP () {
  if [[ $1 ]]
  then
    echo -e "$1"
  else
    echo -e "Guess the secret number between $MIN and $MAX:"
  fi

  read GUESS
  ((GUESSES_COUNT++))

  if [[ ! $GUESS =~ ^[0-9]{1,4}$ ]]
  then
    GUESS_LOOP "That is not an integer, guess again:"
  else
    if [[ $GUESS -gt $RANDOM_NUM ]]
    then
      GUESS_LOOP "It's lower than that, guess again:"
    elif [[ $GUESS -lt $RANDOM_NUM ]]
    then
      GUESS_LOOP "It's higher than that, guess again:"
    elif [[ $GUESS == $RANDOM_NUM ]]
    then
      INSERT_RESULT=$($PSQL "INSERT INTO games(username,guesses) VALUES('$USERNAME',$GUESSES_COUNT)")
      echo "You guessed it in $GUESSES_COUNT tries. The secret number was $RANDOM_NUM. Nice job!"
      exit 0
    fi
  fi
}
