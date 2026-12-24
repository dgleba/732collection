
#################################################################
#@  
#@   backup key items on red74. some to 4tb and some to koofr
#@  
####################################   2025-11-29[Nov-Sat]08-46AM 

# usage:    bash /ap/dkr/732collection/red74/back-up/backupred74.817.sh



# bash /ap/dkr/732collection/red74/back-up/backupred74.817.sh
# 4 5 * * * bash /ap/dkr/732collection/red74/back-up/backupred74.817.sh
# * * * * * bash /ap/dkr/732collection/red74/back-up/backupred74.817.sh


sv2() {
#crontab
#vbackup/backup-vb01
             #/am/cruc4tb/koofry/volums2/vd72-backup
mkdir -p     /am/cruc4tb/koofry/vbackup/backup-vb01/bak_red74_sys/lastbak
crontab -l > /am/cruc4tb/koofry/vbackup/backup-vb01/bak_red74_sys/lastbak/crontab-red74.bak

#dkps
mkdir -p     /am/cruc4tb/koofry/vbackup/backup-vb01/bak_red74_sys/lastbak
docker ps > /am/cruc4tb/koofry/vbackup/backup-vb01/bak_red74_sys/lastbak/dockerps-red74.bak
docker ps -a > /am/cruc4tb/koofry/vbackup/backup-vb01/bak_red74_sys/lastbak/dockerps-a_red74.bak
}
sv2


sv1() {
#crontab
             #/am/cruc4tb/koofry/volums2/vd72-backup
mkdir -p     /am/cruc4tb/koofry/volums2/vd72-bakup/bak_red74_sys/lastbak
crontab -l > /am/cruc4tb/koofry/volums2/vd72-bakup/bak_red74_sys/lastbak/crontab-red74.bak


#dkps
mkdir -p     /am/cruc4tb/koofry/volums2/vd72-bakup/bak_red74_sys/lastbak
docker ps > /am/cruc4tb/koofry/volums2/vd72-bakup/bak_red74_sys/lastbak/dockerps-red74.bak
docker ps -a > /am/cruc4tb/koofry/volums2/vd72-bakup/bak_red74_sys/lastbak/dockerps-a_red74.bak
}


# -------------------------------------------------
# wfsearch_811

# 58 4,12 * * * bash -c "cd /ap/dkr/732collection/red74/wfsearch_811_yard/wfsearch811/djangosite && /usr/bin/python3 wfsearch.py"
bash -c "cd /ap/dkr/732collection/red74/wfsearch_811_yard/wfsearch811/djangosite && /usr/bin/python3 wfsearch.py"

# -------------------------------------------------

bash "/ap/dkr/732collection/red74/back-up/nerd2red74-mark.sh"


# -------------------------------------------------


