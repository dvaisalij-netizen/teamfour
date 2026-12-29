# EvacuationFlow

**Plan Safe. Evacuate Smart.**

Building emergency evacuation planning mobile application built with Flutter (Material 3 — Blue, Red, White, and Light Grey theme with Light/Dark mode and English/Tamil language support).

## Folder Structure

| Folder | Purpose |
| :--- | :--- |
| `Source-Code/` | Complete Flutter application (`com.example.evacuation_flow`) |
| `assets/screenshots/` | App screenshots |
| `setup/` | Commit-progression skill (`setup/.agents/`), `AGENTS.md`, `COMMIT_COMMAND.md`, Windows keylogger, and [FIREBASE_SETUP.md](setup/FIREBASE_SETUP.md) |
| `apk/` | Target output directory for `EvacuationFlow-release.apk` |

## Features Implemented

- **Splash, Onboarding & Auth:** Animated EvacuationFlow splash screen, 3-slide onboarding, local SHA-256 hashed register/login, plus Demo Safety Manager login.
- **Dashboard & Multi-Building Management:** KPI summary cards, building safety readiness comparison, search, full CRUD for buildings and floors, and **5 editable sample templates** (Office, Apartment, School, College, Hospital).
- **Interactive Floor Map Editor:** Custom-painted floor canvas with pinch/zoom, optional floor plan image upload (`image_picker`), rooms, corridors, accessible paths, and restricted zones (`blocked`, `locked`, `unsafe`).
- **Emergency Exits & Safety Gear:** Place, edit, delete, filter, and toggle blocked/accessible state for exits, staircases, fire extinguishers, first aid kits, fire alarms, and assembly points.
- **Safe Evacuation Route Planner (A*):** Computes primary and alternative routes with directional arrows while strictly avoiding blocked, locked, and unsafe zones and blocked exits. Supports **Fire**, **Earthquake**, and **Gas Leak** plans plus accessible-route preference.
- **Safety Review & Approval:** Auto-generated routes are labeled as *Draft — Needs Approval* until explicitly approved by authorized safety staff. Persistent warning banner reminds occupants to follow emergency personnel instructions.
- **Insights, History & PDF Reports:** Smart safety analyzer (missing/blocked exits, equipment gaps, unapproved plans), floor-wise breakdowns, plan history, and PDF report generation/sharing (`pdf` + `printing`).
- **Localization & Theme:** Persistent Light/Dark mode and **English / Tamil** language toggle.
- **Offline-first + Firebase-Ready:** Runs fully offline with `shared_preferences`; optional Firebase setup documented in [setup/FIREBASE_SETUP.md](setup/FIREBASE_SETUP.md).

## Verification Status (Local Machine)

- `flutter analyze --no-fatal-infos`: **0 errors, 0 warnings** (24 deprecation infos for `package:flutter/material.dart` → `package:material_ui/material_ui.dart` on Flutter 3.50.4).
- `flutter test`: **6/6 tests passed**.
- **Android APK build:** Not yet generated locally — this machine is missing Android SDK `cmdline-tools`, `platforms;android-36`, and `build-tools;36.0.0`, and downloading `commandlinetools-win-17093898_latest.zip` from `dl.google.com` ran at ~15 KB/s (~2h 45m ETA).

## Build the Release APK

Once Android SDK (`cmdline-tools`, `platform-tools`, `platforms;android-36`, `build-tools;36.0.0`) is installed and licenses are accepted:

```powershell
flutter config --android-sdk "C:\Users\acer\AppData\Local\Android\Sdk"
cd Source-Code
flutter pub get
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\EvacuationFlow-release.apk
```
