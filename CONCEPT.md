# CourseCam — Concept

> **One sentence:** Strava for your golf round, except the output is a finished
> film with the ball traced — you just play, and by the time you've shaken hands
> on 18, the vlog is rendering.

CourseCam is a golf GPS app whose output is content. It collapses the two
things a golfer does separately today — *track the round* and *film a vlog* —
into a single act. The GPS screen and the camera screen are the same screen.
You play the way you always do; the phone quietly turns the round into a scored,
narrated, traced film.

## Who it's for

One funnel, two depths:

- **Everyday golfer** — auto-vlog + scorecard + GPS yardages. Their round stops
  evaporating into a number on a card and becomes a rewatchable film. (Free.)
- **Serious golf creator** — broadcast-grade automated shot tracers and fine
  editing control on top. (Pro.)

The hardest, most-wanted feature (the tracer) is the natural paywall.

## The core insight: it's a timeline-fusion problem

Everything falls out of aligning **three timelines**:

1. **Video** — the footage of the round.
2. **GPS track** — where you are on the course, shot by shot.
3. **Shot events** — the exact moment of each strike.

If those are synced, every stat derives itself with zero manual tagging: a
detected shot → GPS says which tee → course data says par/yardage → the next
GPS pin says how far the ball travelled. Hole, par, distance, stroke number —
all computed. **The fusion layer is the product.** Everything else is UI on top.

### One camera makes the fusion trivial

The capture model is deliberately **one phone, one continuous stream**:

- Mounted on a tripod **behind the player** for the shot (clean ball-flight
  footage — and a *static* camera is what makes single-camera tracers tractable).
- Picked up **between shots** by the player for B-roll / walk-and-talk.

Because GPS and video come off the **same device on the same clock**, the
fusion-clock problem mostly disappears. The phone *is* the shot-tracking sensor.

## The capture model

A **Shot / B-Roll toggle** on the record screen is the spine:

- Flip to **Shot** → starts recording, drops a GPS pin, and increments the
  stroke count — one gesture is the clip trigger + the pin + the scorecard.
- Flip to **B-Roll** → connective footage, woven between shots by the editor.

**IMU backstop:** the phone's accelerometer/gyro knows whether it's mounted
(dead still) or handheld (micro-motion). If the toggle says "Shot" but the phone
is bouncing in your hand, flag it. (Open decision: lean fully on auto-detection
and drop the toggle, or keep the toggle as the explicit intent signal. Current
build ships the toggle.)

## The detection cascade

```
audio crack (cheap, always-on)
   → "something happened near frame N"          ← coarse trigger
   → analyze frames around N:                   ← precise refine
        • real swing? (reject claps, carts, the next group)
        • exact impact frame (seed the tracer)
        • shot type (drive / approach / chip / putt)
   → buffer the clip by shot type               ← in/out points
```

Audio alone is dumb — it can't tell a driver from a slammed cart door. Vision
confirms and refines. The same impact event feeds **two** consumers: the clip
cutter *and* the tracer seed.

### Clip buffers are shot-type aware

| Shot type | Lead before impact | Trail after impact | Tracer |
|---|---|---|---|
| Drive | 3s | 8s (full flight + reaction) | ✅ |
| Approach / recovery | 3s | 6s | ✅ |
| Chip / pitch | 2s | 4s | ❌ |
| Putt | 1.5s | 3s (roll) | ❌ |

## Distance math (GPS-as-sensor)

- Pin at the shot → course map gives **distance-to-pin** for free.
- Difference between consecutive pins → **shot distance** ("that drive went 280").
- **Camera-offset correction:** the tripod sits ~10–15 ft *behind* the ball, so
  the pin marks the lens. Measure camera-to-player distance from the frame
  (ARKit body tracking / LiDAR / known-height estimation) and project the pin
  *through the player toward the green* to land it on the actual ball spot.
- Mounted = stationary = a clean **averaged GPS fix** exactly when the shot
  happens. The mount that steadies the footage also steadies the reading.

## The tracer (the moonshot, made tractable)

Static camera → background subtraction makes the ball a bright blob against a
still frame. Known impact frame (from the audio crack) → seed the tracker there
instead of hunting. Track the blob → fit a parabola → render the trail.

**Confidence-gated, with graceful degradation** — "full auto including tracers"
must be *honest*:

- **High confidence** → render and drop into the draft.
- **Low confidence** → still place the clip, flag it: *"tap to confirm the
  ball's start point."* One tap re-seeds and re-traces.

The tracer and the distance are **independent failure modes** — sun glare or a
topped grounder can kill the tracer, and you *still* get the shot distance from
GPS. Resilience for free.

## The auto-edit grammar

Every hole becomes a repeatable beat sheet the fused data auto-fills:

```
[Hole card: #7 · Par 4 · 410yd · hole map]
   → [optional creator intro — detected talking-to-camera B-roll]
   → [TEE SHOT clip + tracer + "280yd drive" overlay]
   → [walk-and-talk B-roll]
   → [APPROACH clip + "138yd · 9-iron" overlay]
   → [PUTT clip]
   → [score stinger: "Par · E thru 7"]
   → [transition to #8]
```

Output is a **draft on an editable timeline, not a locked render.** The promise
is "we did 90% of the edit while you walked to the next tee" — they trim, they
don't start from scratch. (See the **Re-edit** button on Round Complete.)

## Known edges (handled, not hand-waved)

- **Short game breaks GPS math.** Consumer GPS is ±3–5m; two pins → ~9yd of
  error. Fine on a 280yd drive, garbage on a 40yd chip or a 6ft putt. Inside
  ~30yd / on the green, fall back to course-data distance-to-pin; don't show
  putt distance as a hero stat.
- **Rules events are invisible to sensors.** OB / drop / provisional / penalty
  can't be inferred from GPS alone. **The scorecard is the checksum:** logged a 5
  but only detected 4 shots → a stroke is missing. Hazard polygons localize it
  (ball landed inside a water polygon, or the next pin jumped *backward*) →
  surface a **one-tap reconcile**, not a silent miscount.
- **The toggle depends on a human remembering.** IMU backstop + gentle nudges
  ("still rolling B-roll after 4 min?") catch the misses.

## Course map data — a buyable commodity, not an R&D risk

Prototype free, license for coverage:

| Tier | Provider | Why |
|---|---|---|
| Free / bootstrap | **OpenGolfAPI** (ODbL, no key), **OpenStreetMap** `golf=*` | build the prototype before paying anyone |
| Cheap dev | **Golf Intelligence** (free 200-credit tier), **GolfAPI.io** (42k courses, scorecards) | real coverage, scorecard data |
| Premium | **Maps4Golf** (graphics + data — the actual hole *illustration*), **Golfbert** (point-in-polygon → which hole / on the green), **iGolf** (~40k, enterprise ~$5k/yr), **GolfLogix** | full coverage + the pretty overlays |

Course data is a vendor pick and a line item, not an invention.

## Tech stack

iOS-native, iPhone-first — on purpose. Every differentiated part lives in native
APIs that cross-platform wrappers are worst at.

| Subsystem | Framework |
|---|---|
| UI shell, scorecard, GPS screen, draft editor | **SwiftUI** |
| Camera capture + frame timestamps | **AVFoundation** (`AVCaptureSession`) |
| Audio "crack" detector | **SoundAnalysis** + **Core ML** classifier |
| Mount detection (tripod vs handheld) | **Core Motion** |
| GPS pins | **Core Location** |
| Camera-to-player depth / pin projection | **ARKit** + **LiDAR**; Vision body-pose fallback |
| Impact-frame refine, shot-type classify, ball detect | **Vision** + custom **Core ML** |
| Ball tracking → tracer render | **Vision** tracking + **Metal** / **Core Image** |
| Cut clips + burn overlays + export | **AVFoundation** (`AVMutableComposition`) |

**Process on-device** — a round is hours of 4K; you don't upload that. Backend
stays thin (accounts, course-data cache, share links).

## Build phases

The full auto-vlog (tracers included) is the destination. You reach it spine-first:

1. **Capture + fusion layer** — one camera, toggle + IMU, GPS + audio shot
   detection, all on one timeline. *Nothing works without this.*
2. **Edit-grammar engine** — auto-assemble the beat sheet into an editable draft
   with stat overlays + hole cards. **This is when it becomes a "full auto-vlog,"
   even with zero tracers.**
3. **B-roll / narration** — talking-head detection, chapters, captions.
4. **Automated tracers** — drop into the existing tee-shot slots. Broadcast-grade.

Shippable auto-vlog at step 2; every later phase makes the *same* output better,
so the user never relearns the app.

## Screen map (see `CourseCam/`)

| Screen | File | Role |
|---|---|---|
| Home | `HomeView.swift` | Start New Round, Recent Rounds library, Go Pro |
| Record | `CaptureFlowView.swift` | The unified GPS + camera screen (Shot/B-Roll toggle, yards-to-pin, score, hole map) |
| Processing | `ProcessingView.swift` | The fusion pipeline as a live checklist |
| Round Complete | `RoundCompleteView.swift` | Vlog preview, highlights, Export / Share / Re-edit |

---

**Status:** v0 scaffold. The SwiftUI shell, navigation, data models, and the
service *interfaces* are real and run with mock data. The ML pieces (tracer,
shot classifier, audio detector) are protocol stubs — they need a Mac, a device,
and training footage to become real. See `README.md` for what's wired vs. stubbed.
