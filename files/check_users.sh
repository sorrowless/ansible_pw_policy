#!/bin/bash
DAYS_BETWEEN=$1
DAYS_WARNING=$2
EXCLUDED_USER=$3
MIN_DAYS=$4
INACTIVE=$5

CHANGED=0

if [ "$#" -ne 5 ]; then
    echo "Illegal number of parameters"
    exit 1
fi

for user in $(egrep -v '(nologin|false)$' /etc/passwd | egrep -v "^${EXCLUDED_USER}" | awk -F':' '$3>=1000 {print $1}'); do
  res=$(chage -l "$user")

  if echo "$res" | egrep -q "Password expires.*never"; then
    echo -n "password of $user never expires, that's wrong... "
    chage -d 0 "$user"
    echo "Fixed."
    CHANGED=2
  fi

  if ! echo "$res" | egrep -q "Maximum number of days between password change.*${DAYS_BETWEEN}"; then
    echo -n "password max days for $user is wrong... "
    chage -M "$DAYS_BETWEEN" "$user" 2>/dev/null
    echo "Fixed."
    CHANGED=2
  fi

  if ! echo "$res" | egrep -q "Number of days of warning before password expires.*${DAYS_WARNING}"; then
    echo -n "password warning days for $user is wrong... "
    chage -W "$DAYS_WARNING" "$user" 2>/dev/null
    echo "Fixed."
    CHANGED=2
  fi

  if ! echo "$res" | egrep -q "Minimum number of days between password change.*${MIN_DAYS}"; then
    echo -n "password min days for $user is wrong... "
    chage -m "$MIN_DAYS" "$user" 2>/dev/null
    echo "Fixed."
    CHANGED=2
  fi

  inactive_now=$(awk -F: -v u="$user" '$1 == u { print $7 }' /etc/shadow)
  if [ "$inactive_now" != "$INACTIVE" ]; then
    echo -n "password inactive for $user is wrong... "
    chage -I "$INACTIVE" "$user" 2>/dev/null
    echo "Fixed."
    CHANGED=2
  fi
done

exit $CHANGED
