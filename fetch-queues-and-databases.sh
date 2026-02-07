#!/bin/bash

RABBIT_USER="zzz"
RABBIT_PASS="zzz"
RABBIT_HOST="some-rabbit-host"

curl -k -u $RABBIT_USER:$RABBIT_PASS \
https://$RABBIT_HOST:15671/api/definitions \
-o definitions.json

cat definitions.json | jq '
  .exchanges |= map(
    if .type == "x-delayed-message"
    then .type = (.arguments["x-delayed-type"] // "direct") | .arguments = {}
    else .
    end
  )
' > definitions.dev.json

queues=$(cat definitions.dev.json | jq -r '.queues[] | .name')

echo $queues
