#!/usr/bin/env bash
# Samsung Galaxy Tab (One UI 8.5 / Android 16) — POS Debloat & RAM Optimization Script
# Tested on: SM-X230 (Galaxy Tab A11+ Wi-Fi, 6 GB RAM)
# Usage: ./debloat_pos.sh [ADB_SERIAL]
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SERIAL="${1:-$(adb devices | awk 'NR>1 && $2=="device" {print $1; exit}')}"

if [[ -z "$SERIAL" ]]; then
  echo "Error: No authorized ADB device found. Connect your tablet with USB debugging enabled."
  exit 1
fi

echo "Target device: $SERIAL"
LOG="$SCRIPT_DIR/debloat_log.txt"
REMOVED="$SCRIPT_DIR/packages_removed.txt"
: > "$LOG"
: > "$REMOVED"

# Snapshot enabled packages before debloat
adb -s "$SERIAL" shell pm list packages -e --user 0 | sed 's/^package://' | tr -d '\r' | sort > "$SCRIPT_DIR/packages_enabled_before.txt"

PACKAGES=(
  # 1. Preinstalled third-party & adware
  com.aura.oobe.samsung.gl
  com.block.juggle
  com.vitastudio.mahjong
  com.shopee.id
  com.ss.android.ugc.trill
  com.rsupport.rs.activity.rsupport.aas2
  com.samsung.ecomm.global.gbr
  com.srin.garut
  com.srin.indramayu

  # 2. Samsung bloat, telemetry & background services
  com.sec.android.app.kidshome
  com.samsung.android.kidsinstaller
  com.samsung.android.app.parentalcare
  com.samsung.android.app.spage
  com.samsung.sree
  com.samsung.android.homemode
  com.samsung.android.voc
  com.samsung.android.game.gamehome
  com.samsung.android.game.gametools
  com.samsung.android.game.gos
  com.samsung.android.rubin.app
  com.sec.android.diagmonagent
  com.samsung.android.stickercenter
  com.google.ar.core
  com.google.android.adservices.api
  com.android.providers.partnerbookmarks
  com.android.bookmarkprovider
  com.android.dreams.basic
  com.android.dreams.phototable
  com.android.egg
  com.samsung.android.app.clipboardedge
  com.samsung.android.app.taskedge
  com.samsung.android.service.peoplestripe
  com.samsung.android.dynamiclock
  com.samsung.storyservice
  com.samsung.android.smartsuggestions
  com.samsung.android.app.routines
  com.samsung.android.appseparation
  com.samsung.android.da.daagent
  com.samsung.petservice
  com.hiya.star
  com.samsung.gpuwatchapp
  com.samsung.android.widget.pictureframe
  com.samsung.android.service.tagservice
  com.samsung.android.bbc.bbcagent
  com.samsung.safetyinformation
  com.google.android.feedback
  com.google.android.apps.aiwallpapers
  com.google.android.gms.location.history
  com.google.android.healthconnect.controller
  com.google.android.health.connect.backuprestore
  com.google.audio.hearing.visualization.accessibility.scribe
  com.google.android.apps.accessibility.voiceaccess
  com.sec.android.easyMover
  com.sec.android.easyMover.Agent
  com.samsung.android.smartswitchassistant
  com.samsung.android.galaxycontinuity
  com.samsung.android.mdecservice
  com.samsung.android.mcfds
  com.samsung.android.mcf.autohotspot
  com.samsung.android.hwresourceshare
  com.samsung.android.easysetup
  com.samsung.android.mydevice
  com.samsung.android.app.sharelive
  com.samsung.android.smartmirroring
  com.samsung.android.audiomirroring
  com.samsung.accessory.budsunitemgr

  # 3. High-RAM background apps unnecessary on a Wi-Fi POS tablet
  com.google.android.googlequicksearchbox
  com.google.android.apps.messaging
  com.google.android.as
  com.google.android.as.oss
  com.sec.android.app.samsungapps
  com.samsung.android.dialer
  com.samsung.android.networkdiagnostic
  com.samsung.android.forest
  com.google.android.setupwizard

  # 4. Unused Samsung TTS voice packs (keeps core com.samsung.SMT + Indonesian id_id)
  com.samsung.SMT.lang_ar_ae_m00
  com.samsung.SMT.lang_de_de_f00
  com.samsung.SMT.lang_en_gb_f00
  com.samsung.SMT.lang_es_es_f00
  com.samsung.SMT.lang_es_mx_f00
  com.samsung.SMT.lang_es_us_f00
  com.samsung.SMT.lang_fr_fr_f00
  com.samsung.SMT.lang_hi_in_f00
  com.samsung.SMT.lang_it_it_f00
  com.samsung.SMT.lang_pl_pl_f00
  com.samsung.SMT.lang_pt_br_f00
  com.samsung.SMT.lang_ru_ru_f00
  com.samsung.SMT.lang_th_th_f00
  com.samsung.SMT.lang_vi_vn_f00

  # 5. Microsoft apps
  com.microsoft.office.officehubrow
  com.microsoft.office.outlook
  com.microsoft.skydrive
  com.microsoft.appmanager
  com.samsung.android.mdx.kit

  # 6. Streaming apps
  com.netflix.mediaclient
  com.spotify.music

  # 7. Unused Samsung consumer apps (keeps Calculator, Clock, Gallery+OCR, Files, Camera)
  com.samsung.android.app.notes
  com.samsung.android.calendar
  com.sec.android.app.sbrowser
  com.sec.android.app.shealth
  com.sec.android.app.voicenote
  com.samsung.android.oneconnect
  com.samsung.android.app.find
  com.samsung.android.scloud
  com.sec.android.app.billing

  # 8. Extra Google & AI consumer apps (keeps Chrome/WebView, Play Store, Play Services)
  com.google.android.apps.bard
  com.google.android.apps.youtube.music
  com.google.android.youtube
  com.google.android.videos
  com.google.android.apps.docs
  com.google.android.apps.photos
  com.google.android.apps.tachyon
  com.google.android.apps.maps
)

ok=0
skip=0
for pkg in "${PACKAGES[@]}"; do
  if ! adb -s "$SERIAL" shell pm list packages --user 0 | tr -d '\r' | grep -qx "package:$pkg"; then
    ((skip++))
    continue
  fi

  out=$(adb -s "$SERIAL" shell pm uninstall --user 0 "$pkg" 2>&1 | tr -d '\r')
  # Updated system apps require a second uninstall pass to remove the base APK
  if adb -s "$SERIAL" shell pm list packages --user 0 | tr -d '\r' | grep -qx "package:$pkg"; then
    out2=$(adb -s "$SERIAL" shell pm uninstall --user 0 "$pkg" 2>&1 | tr -d '\r')
    out="$out -> $out2"
  fi

  if ! adb -s "$SERIAL" shell pm list packages --user 0 | tr -d '\r' | grep -qx "package:$pkg"; then
    echo "$pkg" >> "$REMOVED"
    echo "OK: $pkg ($out)" >> "$LOG"
    ((ok++))
  else
    out3=$(adb -s "$SERIAL" shell pm disable-user --user 0 "$pkg" 2>&1 | tr -d '\r')
    if [[ "$out3" == *"disabled-user"* ]]; then
      echo "DISABLED:$pkg" >> "$REMOVED"
      echo "DISABLED: $pkg" >> "$LOG"
      ((ok++))
    else
      echo "FAIL: $pkg ($out | $out3)" >> "$LOG"
    fi
  fi
done

echo "Applying RAM, animation, and background-scan optimizations..."
adb -s "$SERIAL" shell "
settings put global window_animation_scale 0
settings put global transition_animation_scale 0
settings put global animator_duration_scale 0
settings put system remove_animations 1
settings put global accessibility_reduce_transparency 1
settings put global ram_expand_size 0
settings put global wifi_scan_always_enabled 0
settings put global ble_scan_always_enabled 0
settings put global cached_apps_freezer enabled
settings put global send_action_app_error 0
settings put system nearby_scanning_enabled 0
"

adb -s "$SERIAL" shell pm list packages -e --user 0 | sed 's/^package://' | tr -d '\r' | sort > "$SCRIPT_DIR/packages_enabled_after.txt"
echo "Done: $ok removed/disabled, $skip not installed."
echo "Reboot your tablet for RAM Plus changes to take full effect: adb -s $SERIAL reboot"
