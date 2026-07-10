#!/bin/bash
# Script to query periodic table database by atomic number, symbol, or name

PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

if [[ -z $1 ]]
then
  echo "Please provide an element as an argument."
else
  if [[ $1 =~ ^[0-9]+$ ]]
  then
    ELEMENT_INFO=$($PSQL "SELECT atomic_number, symbol, name FROM elements WHERE atomic_number=$1")
  else
    ELEMENT_INFO=$($PSQL "SELECT atomic_number, symbol, name FROM elements WHERE name='$1' OR symbol='$1'")
  fi

  ATOMIC_NUMBER=$(echo $ELEMENT_INFO | cut -d '|' -f 1)

  if [[ -z $ATOMIC_NUMBER ]]
  then
    echo "I could not find that element in the database."
  else
    SYMBOL=$(echo $ELEMENT_INFO | cut -d '|' -f 2)
    NAME=$(echo $ELEMENT_INFO | cut -d '|' -f 3)

    TYPE_MASS=$($PSQL "SELECT types.type, properties.atomic_mass, properties.melting_point_celsius, properties.boiling_point_celsius FROM properties INNER JOIN types ON properties.type_id = types.type_id WHERE atomic_number=$ATOMIC_NUMBER")

    TYPE=$(echo $TYPE_MASS | cut -d '|' -f 1)
    MASS=$(echo $TYPE_MASS | cut -d '|' -f 2)
    MELTING_POINT=$(echo $TYPE_MASS | cut -d '|' -f 3)
    BOILING_POINT=$(echo $TYPE_MASS | cut -d '|' -f 4)

    echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELTING_POINT celsius and a boiling point of $BOILING_POINT celsius."
  fi
fi
