#!/bin/bash
EXCLUDED_USER=$1

CHANGED=0

if [ "$#" -ne 1 ]; then
    echo "Illegal number of parameters"
    exit 1
fi

res=$(chage -l "$EXCLUDED_USER")
if ! echo "$res" | egrep -q "Password expires.*never"; then
  echo -n "password of $EXCLUDED_USER expires but it shouldn't. Let's fix it."
  chage -d 2020-01-01 -m 0 -M 99999 -W 7 -I -1 "$EXCLUDED_USER"
  echo "Fixed."
  CHANGED=2
else
  inactive_now=$(awk -F: -v u="$EXCLUDED_USER" '$1 == u { print $7 }' /etc/shadow)
  if [ -n "$inactive_now" ] && [ "$inactive_now" != "-1" ]; then
    echo -n "inactive for $EXCLUDED_USER should be disabled... "
    chage -I -1 "$EXCLUDED_USER"
    echo "Fixed."
    CHANGED=2
  fi
fi

exit $CHANGED
