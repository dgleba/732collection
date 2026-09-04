#!/usr/bin/env bash

# this:  bash /ap/dkr/732collection/red74/bin/atreboot-red74.sh

#cron 
# @reboot bash /ap/dkr/732collection/red74/bin/atreboot-red74.sh >> /ap/log/atbootred74.log 2>&1;

# unused function..
loga() {
    printf "%s — %s\n" "$(date '+%Y-%m-%d %H:%M:%S')" "$*"
}

# timestamp all output....
exec > >(while IFS= read -r line; do printf "%s — %s\n" "$(date '+%Y-%m-%d %H:%M:%S')" "$line"; done) 2>&1

echo "starting mount 4tbc.."
sleep 77
udisksctl mount -b /dev/sdb1

