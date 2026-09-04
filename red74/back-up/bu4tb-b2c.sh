#!/usr/bin/env bash

# copy cruc4tb to 4tbc. 

# 2026-06-13 skip the backup folder that has copy of root. that seemed to crash ext usb nvme enclosure

# usage:    sudo bash /ap/dkr/732collection/red74/back-up/bu4tb-b2c.sh


crucfunction () {

echo "$(date '+%Y-%m-%d %H:%M:%S') startdg 4tb.." > "$logp/4tbc-fullbu-info.log"

if [[ -f /media/albe/4tbc/z_marker_disk_4tbc.txt ]]; then
    
# check: --bwlimit=50000  is KB/s = 50 MB/s
cd /am/cruc4tb; 
sudo rsync -ah  --itemize-changes  --info=stats2 --info=NAME0 --bwlimit=30000 \
    --exclude='**/SyncTrash/**'  --exclude="*(trashed *"  \
     ap bag-optional copyof crib  koofry iso  mbox old-downloads prg shows \
	/media/albe/4tbc/;

# (trashed


cd /am/cruc4tb; 
sudo rsync -ah  --itemize-changes  --info=stats2  --info=NAME0  --bwlimit=30000    \
      koofry  	/media/albe/4tbc/        --delete     --dry-run ;


else
    echo "$(date '+%Y-%m-%d %H:%M:%S') Marker file missing: /media/albe/4tbc/z_marker_disk_4tbc.txt" > "$logp/4tbc-fullbu-info.log"
fi

	#2026-03-07_Sat_18.41-PM
	# to sudo or not?
	chmod ugo+rx -R /am/cruc4tb/koofry/volums2/vd72-bakup

}

#  --bwlimit=540m --info=progress2 --progress \

# -------------------------------------------------


# main

echo start..

export logp=/ap/log

echo "$(date '+%Y-%m-%d %H:%M:%S') startdg main.." > "$logp/4tbc-fullbu-info.log"

sudo ls /
sleep 4
N=25; for ((i=N; i>=1; i--)); do printf "\rPress key or Wait %d...   " $i; read -rsn1 -t 1 && break; done; echo;
set -vx


crucfunction

echo "$(date '+%Y-%m-%d %H:%M:%S') enddg.." > "$logp/4tbc-fullbu-info.log"

