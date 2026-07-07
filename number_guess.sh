#!/bin/bash
NUMBER_TO_GUESS=$(( (RANDOM % 1000) + 1 ))

DB_USER="freecodecamp"
DB_NAME="number_guess"
PSQL="psql -U $DB_USER -d $DB_NAME -t -A -c"

# echo $RANDOM

# echo "Enter your username:"

while [[ -z $USER_INPUT ]] || [[ ${#USER_INPUT} -gt 22 ]] 
do 
  # Prompt user for input
  echo "Enter your username: "
  read -r USER_INPUT

  # Get the length
  # echo ${#USER_INPUT} $USER_INPUT
done 


USER_INFO_REQ="SELECT * FROM users WHERE name = '$USER_INPUT'"
# echo "$PSQL \"$USER_INFO_REQ;\""

USER_INFO_RES=$($PSQL "$USER_INFO_REQ;")
# echo -e "Request result:\n$USER_INFO_RES"
# USER_INFO_RES="Vit|10|20"

if [[ -z $USER_INFO_RES ]]
then
  echo "Welcome, $USER_INPUT! It looks like this is your first time here."
  CREATE_USER_REQ="INSERT INTO users(name) VALUES('$USER_INPUT');"
  CREATE_USER_RES=$($PSQL "$CREATE_USER_REQ;")
  if [[ $CREATE_USER_RES == 'INSERT 0 1' ]]
  then
    IFS="|" read -r user_id username <<< $($PSQL "SELECT * FROM users WHERE name = '$USER_INPUT';") 
    echo "$user_id $username"
  fi
else
  USER_HISTORY_REQ="SELECT user_id, name, COALESCE(count(game_id),0) as games_played, COALESCE(min(guess_count),0) as best_game FROM users LEFT JOIN games USING(user_ID) WHERE name = '$USER_INPUT' GROUP BY user_id, name"
  # echo $USER_HISTORY_REQ
  USER_HISTORY_RES=$($PSQL "$USER_HISTORY_REQ;")
  # echo $USER_HISTORY_RES

  IFS="|" read -r user_id username games_played best_game <<< "$USER_HISTORY_RES" 

  echo "Welcome back, $username! You have played $games_played games, and your best game took $best_game guesses."
  # Welcome back, <username>! You have played <games_played> games, and your best game took <best_game> guesses.
fi

# echo "guess this: $NUMBER_TO_GUESS"
echo "Guess the secret number between 1 and 1000:"
read NUMBER_INPUT 
number_of_guesses=1

while [[ $NUMBER_INPUT -ne $NUMBER_TO_GUESS ]] 
do  
  if [[ $NUMBER_INPUT =~ ^[0-9]+$ ]]
  then
    if [[ $NUMBER_INPUT -gt $NUMBER_TO_GUESS ]] 
    then 
      echo "It's lower than that, guess again: " 
    elif [[ $NUMBER_INPUT -lt $NUMBER_TO_GUESS ]] 
    then
      echo "It's higher than that, guess again: " 
    fi
  else 
    echo "That is not an integer, guess again: "
  fi
  read NUMBER_INPUT
  ((number_of_guesses++))

done
echo "You guessed it in $number_of_guesses tries. The secret number was $NUMBER_TO_GUESS. Nice job!"
INSERT_GAME_REQ="INSERT INTO games(user_id, guess_count) VALUES($user_id, $number_of_guesses)"
# echo $INSERT_GAME_REQ
INSERT_GAME_RES=$($PSQL "$INSERT_GAME_REQ";)
# echo $INSERT_GAME_RES

