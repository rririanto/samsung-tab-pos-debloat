#!/usr/bin/env bash
# Restore all packages and system settings modified by debloat_pos.sh
# Usage: ./restore.sh [ADB_SERIAL]
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SERIAL="${1:-$(adb devices | awk 'NR>1 && $2=="device" {print $1; exit}')}"

if [[ -z "$SERIAL" ]]; then
  echo "Error: No authorized ADB device found."
  exit 1
fi

REMOVED="$SCRIPT_DIR/packages_removed.txt"
echo "Restoring packages on $SERIAL..."
while IFS= read -r entry; do
  [[ -z "$entry" ]] && continue
  if [[ "$entry" == DISABLED:* ]]; then
    pkg="${entry#DISABLED:}"
    adb -s "$SERIAL" shell pm enable --user 0 "$pkg"
  else
    adb -s "$SERIAL" shell cmd package install-existing --user 0 "$entry"
  fi
done < "$REMOVED"

echo "Restoring system settings..."
adb -s "$SERIAL" shell "
settings put global window_animation_scale 1
settings put global transition_animation_scale 1
settings put global animator_duration_scale 1
settings put system remove_animations 0
settings put global accessibility_reduce_transparency 0
settings put global ram_expand_size 4096
settings put global wifi_scan_always_enabled 1
settings put global ble_scan_always_enabled 1
settings delete global cached_apps_freezer
settings delete global send_action_app_error
settings put system nearby_scanning_enabled 1
"
echo "Restore complete. Reboot the tablet to fully apply changes: adb -s $SERIAL reboot"
