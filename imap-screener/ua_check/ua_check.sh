#!/bin/bash

BASE=$(dirname $(readlink -f $0))

NTFY_HOST=https://ntfy.sh
TF=ntfydata

mkdir -p /tmp/ua_check
cd /tmp/ua_check

rm -f *

good()
{
cat >$TF <<+++
{
    "topic": "$NTFY_TOPIC",
    "title": "unattanded upgrades success",
    "message": ".",
    "tags": ["full_moon", "heavy_check_mark","+1"],
    "priority": 4
}
+++
}

bad()
{
cat >$TF <<+++
{
    "topic": "$NTFY_TOPIC",
    "title": "unattanded upgrades failed",
    "message": "$(< result)",
    "tags": ["full_moon", "rotating_light","-1"],
    "priority": 1
}
+++
}

. $BASE/.ua_env

imapfilter -c $BASE/ua_check.lua

ANZ_OK=$(fgrep SUCCESS result | wc -l)

if [ "$ANZ_OK" == 5 ]
then
    good
else
    bad
fi

curl --silent -d @$TF $NTFY_HOST >curlres.json

