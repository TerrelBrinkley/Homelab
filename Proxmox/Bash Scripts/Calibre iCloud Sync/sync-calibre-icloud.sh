mkdir -p ~/.scripts
cat << 'EOF' > ~/.scripts/sync-calibre-icloud.sh
#!/bin/zsh

UNRAID_IP="<unraid-ip>"
SHARE_NAME="Plex"
SRC="/Volumes/${SHARE_NAME}/data/media/books/"
DST="$HOME/Library/Mobile Documents/com~apple~CloudDocs/Calibre-Mobile/"

# Auto-mount the Unraid SMB share silently if not already mounted
if [ ! -d "$SRC" ]; then
  /usr/bin/osascript -e "try" -e "mount volume \"smb://${UNRAID_IP}/${SHARE_NAME}\"" -e "end try"
  sleep 3
fi

# Safety check: abort if Unraid share is unreachable so --delete never wipes iCloud
if [ ! -f "${SRC}metadata.db" ]; then
  echo "$(date): Unraid Calibre library not mounted or metadata.db missing. Skipping sync."
  exit 1
fi

mkdir -p "$DST"
/usr/bin/rsync -av --delete --exclude 'CalibReader_*' --exclude '.DS_Store' "$SRC" "$DST"
echo "$(date): Sync completed successfully."
EOF
chmod +x ~/.scripts/sync-calibre-icloud.sh
