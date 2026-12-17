# Copy-Paste AI Agent Prompt (Token-Efficient Samsung Tab POS Debloat)

Copy and paste the prompt below into your AI coding agent (Antigravity, Claude Code, Codex, Cursor, etc.) while your Samsung Galaxy Tab is connected via USB with **USB Debugging** enabled.

```text
Debloat my connected Samsung Galaxy Tab over ADB for dedicated Wi-Fi POS (Point of Sale) use and optimize RAM/responsiveness. Follow these exact steps in minimal turns to save tokens:

1. Verify `adb devices`, detect the serial, and record baseline metrics:
   - Model, Android version, One UI version (`ro.build.version.oneui`)
   - Save enabled packages to `packages_enabled_before.txt`
   - Capture baseline RAM (`dumpsys meminfo | grep -E 'Total RAM|Free RAM|Used RAM'`)

2. Run a safe POS debloat (do NOT touch Knox, `kgclient`, GPU drivers, `com.android.printspooler`, `com.android.bluetooth`, `com.android.chrome`, `com.android.vending`, `com.google.android.gms`, `com.sec.android.app.camera`, `com.sec.android.gallery3d`, `com.samsung.android.sdk.ocr`, `com.sec.android.app.popupcalculator`, `com.sec.android.app.clockpackage`, or core `com.samsung.SMT`):
   - Remove preinstalled adware/regional bloat (`com.aura.oobe.samsung.gl`, preinstalled games, TikTok, Shopee, Smart Tutor `rsupport`, Samsung Shop, `com.srin.*`, Microsoft apps, Netflix, Spotify).
   - Remove Samsung bloat, telemetry, and multi-device services (Kids, Free/Daily Board, Members, Game Launcher/GOS, Customization Service `rubin`, DiagMonAgent, Smart Suggestions, Edge Panels, Continuity/Quick Share/Second Screen/Buds/Smart Switch, Sticker Center, AR Core, AdServices, unused `com.samsung.SMT.lang_*` packs).
   - Remove high-RAM background apps not needed on a Wi-Fi POS tablet: `com.google.android.googlequicksearchbox`, `com.google.android.apps.messaging`, `com.google.android.as`, `com.google.android.as.oss`, `com.sec.android.app.samsungapps`, `com.samsung.android.dialer`, `com.samsung.android.networkdiagnostic`, `com.samsung.android.forest`, `com.google.android.setupwizard`, plus extra consumer Google/Samsung apps (Gemini `bard`, YouTube/Music, Google TV/Docs/Photos/Meet/Maps, Samsung Notes/Calendar/Browser/Health/Voice Recorder/SmartThings/Find/Cloud/Billing).
   - IMPORTANT: For any updated system app that remains in `pm list packages --user 0` after the first `pm uninstall --user 0`, run a second `pm uninstall --user 0` to remove the base APK (fallback to `pm disable-user --user 0` only if blocked).
   - Log every removed/disabled package to `packages_removed.txt` and generate a portable `restore.sh` that restores all packages and settings.

3. Apply RAM & zero-animation settings via `adb shell settings`:
   - `global window_animation_scale 0`
   - `global transition_animation_scale 0`
   - `global animator_duration_scale 0`
   - `system remove_animations 1`
   - `global accessibility_reduce_transparency 1`
   - `global ram_expand_size 0`
   - `global cached_apps_freezer enabled`
   - `global wifi_scan_always_enabled 0`
   - `global ble_scan_always_enabled 0`
   - `system nearby_scanning_enabled 0`
   - `global send_action_app_error 0`

4. Reboot the tablet (`adb reboot`), wait for `sys.boot_completed=1`, then verify:
   - Critical POS packages (print spooler, Bluetooth, Chrome, Play Store/Services, Camera, Gallery + Samsung OCR) are still enabled.
   - Compare before vs. after package count and `dumpsys meminfo` RAM usage in a short table.
```
