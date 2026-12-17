# Samsung Galaxy Tab POS Debloat & RAM Optimization (One UI 8.5 / Android 16)

A tested, reversible ADB debloat toolkit, benchmark report, and token-efficient AI agent prompt for turning a **Samsung Galaxy Tab** into a fast, low-RAM **Point of Sale (POS)** tablet.

> **Tested on:** Samsung Galaxy Tab A11+ Wi-Fi (`SM-X230` / `gta11pwifi`) · Android 16 (SDK 36) · One UI 8.5 (`80500`) · 6 GB RAM  
> **Inspired by & cross-referenced with:** [itxjobe/samsungdebloat](https://github.com/itxjobe/samsungdebloat)

---

## Benchmark Report

| Metric | Before | After | Improvement |
| :--- | ---: | ---: | ---: |
| **Enabled Packages (user 0)** | 437 | **325** | **-112 packages** |
| **Used RAM (`dumpsys meminfo`)** | 3.73 GB | **2.69 GB** | **~1.04 GB freed** |
| **Free RAM (`dumpsys meminfo`)** | 2.44 GB | **2.72 GB** | **+289 MB** |
| **UI Animations & Blur** | `1x` + Blur ON | **`0x` + Blur OFF** | Instant UI transitions |

---

## Quick Start (Manual)

1. Enable **Developer Options → USB Debugging** on the tablet and connect via USB.
2. Run the POS debloat script:
   ```bash
   chmod +x debloat_pos.sh restore.sh
   ./debloat_pos.sh
   ```
3. Reboot the tablet so RAM Plus = 0 and cached processes clear:
   ```bash
   adb reboot
   ```
4. To undo everything (packages + settings):
   ```bash
   ./restore.sh
   ```

---

## Copy-Paste AI Agent Prompt (Token-Saver)

Want an AI coding agent (Antigravity, Claude Code, Codex, Cursor, etc.) to do this safely on your own Samsung Tab in minimal turns? Copy the prompt in **[PROMPT.md](./PROMPT.md)**.

---

## What Was Removed vs. Kept for POS

### Removed (Safe for Wi-Fi POS Tablets)
- **Preinstalled adware & regional bloat:** AppCloud (`com.aura.oobe.samsung.gl`), preinstalled games (Block Blast, Vita Mahjong), Shopee, TikTok, Smart Tutor (`rsupport`), Samsung Shop, SRIN regional apps (`com.srin.garut`, `com.srin.indramayu`).
- **High-RAM background services:** Google App (`com.google.android.googlequicksearchbox`, ~225 MB), Google Messages (`com.google.android.apps.messaging`, ~72 MB), Android System Intelligence (`com.google.android.as` + `.oss`, ~47 MB), Galaxy Store (`com.sec.android.app.samsungapps`, ~42 MB), Samsung Phone UI (`com.samsung.android.dialer`, ~31 MB), Network Diagnostics, Digital Wellbeing (`com.samsung.android.forest`), Setup Wizard.
- **Samsung bloat & telemetry:** Kids Mode, Free/Daily Board, Members, Game Launcher/GOS, Customization Service (`rubin`), DiagMonAgent, Smart Suggestions, Edge Panels, Multi-device continuity/Quick Share/Second Screen/Buds/Smart Switch, Sticker Center, AR Core, AdServices, unused TTS language packs.
- **Consumer & streaming apps:** Microsoft 365/Outlook/OneDrive/Link to Windows, Netflix, Spotify, Samsung Notes/Calendar/Browser/Health/Voice Recorder/SmartThings/Find/Cloud/Billing, Gemini, YouTube/Music, Google TV/Docs/Photos/Meet/Maps.

### Intentionally Kept (POS Essentials)
- **Printing & Peripherals:** `com.android.printspooler`, `com.android.bluetooth`, Wi-Fi, USB.
- **WebView & Payments:** `com.android.chrome`, `com.android.vending` (Play Store), `com.google.android.gms` (Play Services), core location (`com.sec.location.nsflp2`).
- **Camera & OCR:** `com.sec.android.app.camera`, `com.sec.android.gallery3d`, `com.samsung.android.sdk.ocr` *(Samsung Gallery's Extract Text `T` feature stays working!)*.
- **Counter Utilities & Security:** Calculator, Clock, My Files, Keyboard, Knox, `kgclient`, core `com.samsung.SMT`.

### System Settings Applied
```bash
# Disable all Android + One UI animations and GPU blur
settings put global window_animation_scale 0
settings put global transition_animation_scale 0
settings put global animator_duration_scale 0
settings put system remove_animations 1
settings put global accessibility_reduce_transparency 1

# Reduce background RAM & wakeup overhead
settings put global ram_expand_size 0
settings put global cached_apps_freezer enabled
settings put global wifi_scan_always_enabled 0
settings put global ble_scan_always_enabled 0
settings put system nearby_scanning_enabled 0
settings put global send_action_app_error 0
```

---

## Post-Debloat POS Tips
- **Disable Play Store auto-updates** (*Play Store → Settings → Network preferences → Auto-update apps → Don't auto-update*) so updates don't spike CPU/RAM mid-shift.
- **Disable Master Auto-Sync** (*Settings → Accounts and backup → Manage accounts → Auto sync data → Off*).
- **Whitelist your POS app from Doze/sleep:**
  ```bash
  adb shell dumpsys deviceidle whitelist +<your.pos.package.name>
  ```

## Files in This Repo
- `debloat_pos.sh` — Portable POS debloat & RAM optimization script (auto-detects ADB device, uses two-pass uninstall for updated system apps)
- `restore.sh` — Reverses all package removals and setting changes
- `PROMPT.md` — Ready-to-paste AI agent prompt for fast, low-token execution
- `packages_enabled_before.txt` / `packages_enabled_after.txt` — Exact before/after package snapshots from `SM-X230`
- `packages_removed.txt` / `debloat_log.txt` — Complete removal record
