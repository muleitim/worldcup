#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.
echo $($PSQL "TRUNCATE TABLE games, teams ")
cat games.csv | while IFS="," read year round winner opponent winner_goals opponent_goals
do 

  if [[ $year != year ]]
  then
    

    # get team_id
    winner_id=$($PSQL "select team_id from teams where name = '$winner' ")

    # if not found 
    if [[ -z $winner_id ]]
    then
      insert_winner_id=$($PSQL "insert into teams (name) values ('$winner') ")

      if [[ $insert_winner_id == "INSERT 0 1" ]]  
      then 
        winner_id=$($PSQL "select team_id from teams where name = '$winner' ")
        echo Inserted winner $winner into teams.
      fi
    fi

    # get opponent_id
    opponent_id=$($PSQL "select team_id from teams where name = '$opponent' ")

    # if not found 
    if [[ -z $opponent_id ]]
    then
      insert_opponent_id=$($PSQL "insert into teams (name) values ('$opponent') ")

      if [[ $insert_opponent_id == "INSERT 0 1" ]]  
      then 
        opponent_id=$($PSQL "select team_id from teams where name = '$opponent' ")
        echo Inserted opponent $opponent into teams.
      fi
    fi

    # insert the row into the games table
    insert_row=$($PSQL "insert into games (year, round, winner_id, opponent_id, winner_goals, opponent_goals) values ($year, '$round', $winner_id, $opponent_id, $winner_goals, $opponent_goals ) ")

    if [[ $insert_row == "INSERT 0 1" ]]
    then 
      echo -e "Created games record $year, $round, $winner, $opponent\n"
    fi

  fi
  
done
