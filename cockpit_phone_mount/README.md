# cockpit_phone_mount: rigid iPhone 17 Pro cockpit mount for the Canary flight recorder (rev A)

**Status 2026-12-06: designed and sliced only. Nothing printed and no fit check yet. Print the coupon first.**

## Why it exists
The Canary app measures bank and pitch from the phone's motion sensors after aligning the phone to the
aircraft on its own (gravity while still, then the takeoff roll). That only holds while the phone stays
in one fixed attitude relative to the airframe. If the phone moves, the app drops to estimated attitude. This
mount exists to stop that: it clamps the phone with a preload in all three axes, has no rubber, and lets the
phone seat only one way.

## Concepts (renders in `renders/`)
| | Interface | Verdict |
|---|---|---|
| **A** `concept_A_amps_*.png` | **AMPS 30 x 38 mm 4-hole pattern** (M4), so the mount bolts to any AMPS plate the pilot already has | **Recommended** |
| B `concept_B_ball_back.png` | Printed 1 in (B-size) ball on a short neck | Rejected. A hard printed ball in a rubber-lined socket arm holds by friction only, and ASA creeps under clamp load in a hot cabin. It adds the long, soft arm that the cradle avoids. |
| C `concept_C_yoke_back.png` | Split clamp on the yoke tube | **Rejected for attitude.** On a 172 the yoke turns with aileron input and slides with elevator input, so the phone would move against the airframe on every control input. It is fine for a display-only phone. |

The cradle is the same in all three. Only the back interface changes (`INTERFACE` in the instance file).

## How it holds the phone
- **Two fixed top hooks** wrap the top corners, covering 11 mm of each long edge and 13 mm of the top edge.
  The Action button and side button sit below them.
- **A sliding jaw** carries the two bottom cups (22 mm of each long edge, 9 mm of the bottom edge). That leaves
  the USB-C port, the speaker/mic grille and the barometer vent, which shares those bottom holes, open.
  An **M4 push screw** (in a captive nut) drives the jaw up and clamps the phone lengthwise. **Two M4 lock bolts**,
  put in from the back through slots, then lock the jaw to the frame.
- Every lip has a **45 degree undercut**, so the lengthwise clamp also presses the phone back onto **four coplanar
  pads**. The phone is preloaded in all three axes, and **crush ribs** (0.15 mm interference) take up the width.
  The aluminium phone body ends up as the stiffest member in the load path.
- **Keyed:** the camera plateau fits only into the open top end, so the phone cannot go in upside down or face down.
- **Nothing sits behind the camera plateau.** The top tie runs outside the outline, beyond the top edge, so
  the camera and the hottest part of the back stay uncovered. The back is an open frame: spine, three cross
  members and the perimeter.
- **Sunshade:** an optional 16 mm visor on the top edge (`HOOD_H`, 0 removes it). It also ties the two hooks together.

## Material, orientation, hardware
- **ASA** (house rule: anything in the aircraft is ASA/ABS/PC, never PLA, whose Tg is about 60 C). A glareshield or
  a parked cockpit in the sun passes PETG's Tg (about 80 C), so PETG is also out. PA12-CF is stiffer and would
  raise every mode, but it is hygroscopic and its profile is unproven here. Keep it as the rev B option.
- **Print back face down, no supports.** Layers lie parallel to the back plane, so the bending of the rails,
  spine and cross members under inertial load runs along the filament, not across layer lines. Lip undercuts are
  45 degree chamfers.
- **Tolerances:** M4 clearance 4.4 and nut pockets nut_t + 0.3 with at least 1.5 mm behind them (house values);
  0.25 mm per side round the phone; 0.4 mm crush ribs; walls 2.4 mm (6 lines).
- **Hardware (M4, A2 stainless preferred, because it is weakly magnetic and sits beside the phone's magnetometer):**
  4 M4 nuts plus 4 M4 x (AMPS plate thickness + 10) for AMPS; 1 M4 x 16 SHCS plus 1 nut for the push screw (a jam nut
  is optional); 2 M4 x 8 SHCS plus 2 nuts for the jaw lock. Do not use lock bolts longer than 8 mm, because a 10 mm
  bolt reaches the phone's back.
- **Assembly:** put the AMPS nuts in from the front before the phone goes in. Bolt the frame to the AMPS plate. Back
  the jaw off 6 mm, lay the phone flat, slide it up into the top hooks, run the push screw finger-tight, then tighten
  the two lock bolts from behind.

## Design checks in the model (`echo` + `assert`, `cpm_lib.scad`)
Asserted: the lips stay off every side button and off the bottom grille; nothing sits under the plateau; the
lip undercut leaves the long edges clear (predicted gap 0.10 mm); the jaw travels far enough for the phone to go in;
there is at least 1.5 mm behind every nut; the AMPS bosses fit on the spine; and the preloaded mode estimate is above
250 Hz.
Estimated first modes, printed part only, Euler-Bernoulli, printed ASA E = 1.8 GPa:
**preloaded about 600 Hz; about 98 Hz if the preload is lost** (the phone's top then held only by the rails).
Static tilt under 2 g: microradians when preloaded, about 0.03 degrees with the preload lost. Both are far under 0.5 degrees.
**The base hardware is not modelled.** A RAM-style rubber ball and arm will be the lowest and softest mode. Test it
before relying on it.

## Sources and uncertainty (iPhone 17 Pro)
- 150.0 x 71.9 x 8.75 mm, 206 g: Apple Support "iPhone 17 Pro - Tech Specs" (support.apple.com/en-us/125090, read
  2026-12-06). Apple notes that size varies by configuration and manufacturing.
- Camera plateau 2.55 mm, lens rings 4.43 mm above the back glass: a MacRumors forum post quoting an accessory
  drawing. **Unverified.**
- Corner radius 10.5, edge round 1.0, plateau length 56, and the button and grille positions: **estimates (plus or
  minus 3 mm)** from the 16 Pro layout. Apple's spec page gives none of them.
- The design is for a **bare phone**. For a slim case, set `CASE_W/L/T`.

## Files
- `cpm_lib.scad`: the engine (all geometry). `iphone17pro_mount.scad`: the instance (parameters only).
- `build_cockpit_phone_mount.py`: STLs and renders. `stl/iphone17pro_mount_plate.stl` (frame and jaw, print-oriented),
  `stl/iphone17pro_mount_{frame,jaw}.stl`, `stl/iphone17pro_coupon.stl`.
- Slices (ASA, house `plus4_print.py`, brim 5, `wall_loops=4`, `sparse_infill_density=40%`; the gcode is git-ignored, so re-slice from
  the STL): **coupon 37 m / 6.7 cm3 (about 7 g)**; **mount plate 5 h 30 m / 58.1 cm3 (about 62 g)**. Both
  `--check` runs flag only "exceeds Y bed (max Y 290)". That is the QIDI end-of-print park move (`G0 Y290`). The part
  sits well inside the 305 bed.
- Known slicer gap (bank `michelangelo-3d-printing`, 2026-11-25): `plus4_print.py` hands OrcaSlicer leaf profiles,
  so ASA slices at flow 1.00 (the chain says 0.92) with too much part fan. The coupon and the part come from the same
  path, so a fit the coupon proves carries over. Whether layer bonding is reduced is not established.

## Test-fit coupon (print first, about 37 min)
Two 2 mm-thick end slices made with the same cavity code: the top hooks plus the top tie, and the jaw cups plus the
floor bar. Snap each one over its end of the bare phone and check: width (snug, no rattle); lips seated on the black
border and not on the active screen; the Action, side and Camera Control buttons all press freely; the grille and
USB-C are open; the top hooks are clear of the plateau. Then calliper the phone's corner radius and plateau length
and update the EST values.
