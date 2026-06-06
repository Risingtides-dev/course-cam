# CourseCam

**Press record. Get your vlog.** CourseCam automatically films, tracks, and
edits your entire round of golf into a finished vlog — every shot detected,
clipped, stat-overlaid, and (Pro) ball-traced.

See **[CONCEPT.md](CONCEPT.md)** for the full product thesis, architecture, and
the open design decisions.

## Status — v0 scaffold

This is the founding skeleton: a real SwiftUI app you can open in Xcode and run
in the simulator on **mock data**. It establishes the screens, navigation, data
models, and the service interfaces the real pipeline will plug into.

### What's real today

- SwiftUI app shell + tab navigation (Home / Rounds / Stats / Profile)
- All four storyboard screens, end-to-end as a flow:
  **Home → Record → "Creating Your Vlog" (live pipeline) → Round Complete**
- Data models (`Round`, `Hole`, `Shot`, `ShotType`, `TracerStatus`…) with
  derived scoring
- The capture screen: yards-to-pin, GPS/shot-detection status, score, hole
  mini-map, and the **Auto / Shot / B-Roll** control (Auto is the default;
  manual modes are the override)
- Paywall reflecting **CourseCam Pro — $4.99/mo, 7-day trial**
- Service protocols with mock implementations + honest `TODO`s

### What's stubbed (needs a Mac, a device, and training footage)

The hard, differentiated pipeline lives behind `protocol`s in
`CourseCam/Services/Services.swift`:

| Capability | Where it goes |
|---|---|
| Audio "crack" shot detection | `ShotDetectionService` → SoundAnalysis + Core ML |
| Mount detection (tripod vs handheld) | Core Motion |
| Frame-accurate capture | `CaptureService` → AVFoundation |
| GPS pins + camera-offset correction | `LocationService` → Core Location + ARKit |
| Course maps / yardages | `CourseDataService` → OpenGolfAPI → Maps4Golf/Golfbert |
| Ball-flight tracer | `TracerService` → Vision + Metal |

None of these can be built or validated from a Linux box — they need Xcode and a
real iPhone. The scaffold defines the seams so that work drops in cleanly.

## Getting started (on a Mac)

The Xcode project is generated from `project.yml` via
[XcodeGen](https://github.com/yonyz/XcodeGen) so the repo stays diff-friendly
(the `.xcodeproj` is git-ignored).

```sh
brew install xcodegen
xcodegen generate
open CourseCam.xcodeproj
# select an iPhone 15 Pro simulator and run
```

Requires Xcode 15+ / iOS 17 SDK.

## Project layout

```
CourseCam/
  App/            CourseCamApp.swift, RootTabView
  DesignSystem/   Theme, wordmark, reusable components
  Models/         Brand, Models (Round/Hole/Shot…), Pipeline
  Services/       MockData + service protocols (the pipeline seams)
  Features/
    Home/         Start a round, Recent Rounds library, Go Pro
    Record/       The unified GPS + camera capture flow
    Processing/   The fusion pipeline as a live checklist
    RoundComplete/ Vlog preview, highlights, Export / Share / Re-edit
    Paywall/      CourseCam Pro
    Misc/         Rounds / Stats / Profile tabs
```

## Build order (from CONCEPT.md)

1. **Capture + fusion layer** — one camera, GPS + audio shot detection on one timeline
2. **Edit-grammar engine** — auto-assemble the editable draft (this is the first real auto-vlog)
3. **B-roll / narration** — talking-head detection, chapters, captions
4. **Automated tracers** — the Pro moonshot, dropped into the tee-shot slots
