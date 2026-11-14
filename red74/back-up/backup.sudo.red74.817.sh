
set -vx
#################################################################
#@  
#@   backup key items on red74. some to 4tb and some to koofr
#@  
####################################   2025-11-29[Nov-Sat]08-46AM 

# usage:   sudo  bash /ap/dkr/732collection/red74/back-up/backup.sudo.red74.817.sh

# tail -f /ap/log/rclone-bak_cruc-ap-dkr.log


# -------------------------------------------------
# red74_814_dkr

#/usr/bin/rclone sync /am/cruc4tb/ap/dkr/red74_814_dkr /am/cruc4tb/koofry/volums/vd70-bakup/bak_red74_814_dkr --copy-links --stats=30s --log-level INFO --log-file=/ap/log/rclone-bak_red74_814_dkr.log
# 14 3,12  * * * /usr/bin/rclone sync /am/cruc4tb/ap/dkr/red74_814_dkr /am/cruc4tb/koofry/volums/vd70-bakup/bak_red74_814_dkr --copy-links --stats=30s --log-level INFO --log-file=/ap/log/rclone-bak_red74_814_dkr.log
# /usr/bin/rclone sync /am/cruc4tb/ap/dkr/red74_814_dkr/ /am/cruc4tb/koofry/volums/vd70-bakup/bak_red74_814_dkr/ --copy-links --stats=30s --log-level INFO --log-file=/ap/log/rclone-bak_red74_814_dkr.log


#
# /am/cruc4tb/...
#
/usr/bin/rclone sync /am/cruc4tb/ap/dkr/  /am/cruc4tb/koofry/volums2/vd72-bakup/cruc4tb-ap-dkr/  --metadata --stats=30s --log-level INFO --log-file=/ap/log/rclone-bak_cruc-ap-dkr.log  --bwlimit=5m --copy-links
 
#   tail -f /ap/log/rclone-bak_cruc-ap-dkr.log



# -------------------------------------------------

# /ap/dkr

# /usr/bin/rclone sync /ap/dkr /am/cruc4tb/koofry/volums/vd70-bakup/bak_red74_ap_dkr/ap-dkr --copy-links --stats=30s --log-level INFO --log-file=/ap/log/rclone-bak_red74_ap_dkr.log
# /usr/bin/rsync -aHAX --delete  --info=stats2,progress2  /ap/dkr/  /am/cruc4tb/koofry/volums/vd70-bakup/bak_red74_ap_dkr/ap-dkr/   >> /ap/log/rclone-bak_red74_ap_dkr.log 2>&1

export srcp=/ap/dkr/;
export desp=/am/cruc4tb/koofry/volums2/vd72-bakup/bak_red74_ap_dkr/ap-dkr/;
export logp=/ap/log;
export logf=rsynclog-ap-dkr-koofr.log;
mkdir -p $logp $desp; date;

# 2026-09-19_Sat_14.11-PM i remove -H hard links. and changed options.
  
rsync  -rltD -u  --modify-window=19  --delete --delete-excluded --no-perms  --no-owner --no-group \
  --safe-links --itemize-changes --stats  --info=NAME0 --info=stats2  \
  --omit-dir-times --chmod=D777,F666 \
  --exclude "**/tmp/**" --exclude "**/x/**" \
  --exclude "**/log/**" --exclude "**/logs/**" \
  --exclude "**/venv/**" --exclude "**/lib64**" \
  --bwlimit=30000   --log-file="$logp/$logf"   "$srcp" "$desp"

# find $desp -type d -empty -delete;

# change perms so koofr can back it up..
sudo chmod ugo+rwx -R   /am/cruc4tb/koofry/volums2/vd72-bakup
sudo chown albe:albe -R /am/cruc4tb/koofry/volums2/vd72-bakup

sudo chmod ugo+rwx -R   /am/cruc4tb/koofry/volums2/vd72-bakup/bak_red74_ap_dkr/ap-dkr/732collection/red74/docuseal814f/sysdata/
sudo chown albe:albe -R /am/cruc4tb/koofry/volums2/vd72-bakup/bak_red74_ap_dkr/ap-dkr/732collection/red74/docuseal814f/sysdata/

