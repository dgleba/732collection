#!/usr/bin/env bash

# rclone copy. prevent second instance of .sh
# this: sudo /ap/dkr/732collection/red74/back-up/rclonekoof1.sh
# ~=-=-=-=-=-=~ 

set -euo pipefail

# Purpose: Move older vision PC images and back up smaller files to dock PC via rclone.
# Usage:   nohup bash /ap/script/tools599/movefiles575/rclone-generic-vizpc-dock.sh &

SCRIPT_NAME="$(basename -- "$0")"
LOG_DIR="/ap/log"
LOCK_FILE="/var/lock/lockfile_${SCRIPT_NAME}.lock"
LOG_FILE="${LOG_DIR}/rclonelog_${SCRIPT_NAME}.log"
LOCK_FAIL_LOG="${LOG_DIR}/oneinstance-rclone.log"
CLEANUP_LOG="${LOG_DIR}/cleanup.run.rclone.log"

mkdir -p  "$LOG_DIR"
cd /tmp || exit 1

log_msg() {
  printf '%s %s\n' "$(date '+%Y.%m.%d_%H.%M.%S')" "$*"
}

cleanup() {
  local exit_code=$?
  log_msg "cleanup running (exit=${exit_code})" >> "$CLEANUP_LOG"
}

trap cleanup EXIT

sync_files() {
  local min_age=4
  local src_dir="/mnt/data"
  local dest_root="dock-vi641-ssh"
  local host="${HOSTNAME:-$(hostname)}"

  log_msg "function_one running."

  # rclone	
	sudo /usr/bin/rclone copy /am/cruc4tb/koofry/vbackup/ "koof:vbackup/"  \
	     --config /home/albe/.config/rclone/rclone.conf  \
	     --progress --metadata --stats=30s --copy-links  \
		 --log-level INFO  --stats-one-line --log-file="$LOG_FILE" 

}


log_msg "Starting $0 (base: ${SCRIPT_NAME})"

exec 9>"$LOCK_FILE"
if ! flock -n 9; then
  log_msg "One instance lock attempt failed." >> "$LOCK_FAIL_LOG"
  echo "One instance lock attempt failed. Exiting; another instance may be running." >&2
  exit 1
fi

log_msg "Acquired one-instance lock; running sync_files."
sync_files
log_msg "Reached end of script $0"

