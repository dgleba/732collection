
#run on red74

/usr/bin/rsync -ah -u  --itemize-changes --info=stats2 --info=NAME0  -e ssh \
    --no-perms     --no-owner     --no-group    --modify-window=20  --omit-dir-times \
    --exclude='**/.venv/**' \
    --exclude='**/__pycache__/**' \
    --exclude='**/node_modules' \
    --exclude='**/.git/**' \
    --exclude='**/older/**' --exclude='**/history/**' --exclude='**/old/**' \
    --exclude='**/mark616-old/**' \
    --exclude='**/staticfiles/**' \
    --exclude='**/sysdata/**' \
    --exclude='**/x/**' \
    albe@198.144.183.160:/ap/dkr/dkrcollection617a/   \
    /am/cruc4tb/ap/dkr/copyof/dkrcollection617a/     
	#  --dry-run


    #--exclude='**/frontend/dist/**' \
    #--exclude='.env'       --exclude='docker-compose.yml'    --exclude='package.json'  \

