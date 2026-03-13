# SkiTrack — iPhone App

A full-featured ski tracking app for iPhone built with SwiftUI.

## Features

### 🎿 Live Tracking
- Real-time GPS speed tracking (km/h or mph)
- Live altitude & vertical drop measurement
- Distance tracking per run
- Run timer with pause/resume
- GPS accuracy indicator
- Background location tracking (continue tracking when screen is off)

### 🗺 Map View
- Live map showing your run path as you ski
- Full run map replay on completion
- Standard / Satellite / Hybrid map modes
- Start (🟢) and end (🔴) pin markers
- Altitude profile chart per run

### 📊 Stats & History
- Full run history with search & filter
- Sort by date, speed, distance, or vertical
- Filter by run type (Downhill, Freeride, Park, etc.)
- Detailed run card: max speed, vertical, distance, duration
- Per-run detail view with all metrics

### 📈 Statistics Dashboard
- Time period filter: Today / This Week / Month / Season / All Time
- Bar charts: speed per run, distance per run (iOS 16+ Charts)
- Top speeds leaderboard
- Snow conditions breakdown
- Achievements & badges (Speed Demon, Vertical King, etc.)
- Total runs, vertical, distance, time, calories

### 💾 Save Run
- Name your run
- Tag resort name
- Select run type, weather condition, snow condition
- Set temperature
- Rate 1–5 stars
- Add notes
- Auto-calculated calories

### ⚙️ Settings
- Metric (km/h, m) or Imperial (mph, ft) unit switching
- Body weight for accurate calorie calculation
- Location permission management
- Export all runs as CSV
- Delete all data

## Requirements
- iOS 16.0+
- iPhone with GPS
- Xcode 15+

## Project Structure
```
SkiTrack/
├── App/
│   ├── SkiTrackApp.swift       # App entry point
│   ├── ContentView.swift       # Tab navigation
│   └── AppState.swift          # Global state + persistence
├── Models/
│   ├── SkiRun.swift            # Run data model
│   └── TrackLocation.swift     # GPS point model
├── Services/
│   ├── LocationManager.swift   # CoreLocation GPS manager
│   └── CalorieCalculator.swift # MET-based calorie formula
├── ViewModels/
│   └── TrackingViewModel.swift # Tracking session logic
└── Views/
    ├── Tracking/
    │   ├── TrackingView.swift   # Main tracking screen
    │   └── SaveRunSheet.swift   # Post-run save form
    ├── Map/
    │   └── RunMapView.swift     # Map + live tracking map
    ├── History/
    │   ├── HistoryView.swift    # Run list
    │   ├── RunDetailView.swift  # Run detail + altitude profile
    │   └── StatsView.swift     # Statistics dashboard
    ├── Settings/
    │   └── SettingsView.swift  # Settings + About
    └── Components/
        └── ColorExtensions.swift
```

## Setup
1. Open `SkiTrack.xcodeproj` in Xcode
2. Set your Development Team in target settings
3. Run on a physical iPhone (GPS required for tracking)

> Note: Simulator can be used for UI development but GPS tracking requires a real device.
