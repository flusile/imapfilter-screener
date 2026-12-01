#!/bin/bash

BASE=$(dirname $(readlink -f $0))

NTFY_HOST=https://ntfy.sh
TF=ntfydata

mkdir -p /tmp/ua_check
cd /tmp/ua_check

rm -f *

good()
{
    NTFY_TITLE="unattanded upgrades"
    NTFY_PRIORITY=1
    NTFY_TAGS="full_moon,heavy_check_mark,+1"
cat >>$TF <<+++
.
+++
}

# MISSING tstrato
# SUCCESS ubuntu
# SUCCESS vdr
# SUCCESS praxis_web
# SUCCESS praxis_client
bad()
{
    NTFY_TITLE="unattanded upgrades"
    NTFY_PRIORITY=3
    NTFY_TAGS="full_moon,rotating_light,-1"
    cat result | while read line
    do
        echo "* $line"
    done >$TF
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

curl --silent \
    -H "Markdown: yes" \
    -H "Title: $NTFY_TITLE" \
    -H "Priority: $NTFY_PRIORITY" \
    -H "Tags: $NTFY_TAGS" \
    -H "Content-Type: text/markdown" \
    --data-binary @$TF $NTFY_HOST/$NTFY_TOPIC >curlres.json

