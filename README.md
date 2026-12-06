# Inverted Nescafé 7 oz Jar — 100% PLA Anti-Jam Nut Dispenser

A modular, single-jar almond dispenser built around an inverted **NESCAFÉ CLÁSICO 7 oz** glass jar, designed specifically for **100% PLA 3D printing** and starting for **$0** using the **SG90 micro servo** from an Arduino robot car kit—with a **4-bolt swappable rear faceplate** to drop in a **NEMA 17 stepper** later without reprinting the stand or housing.

---

## Files in This Project
- `nut_dispenser.scad` — Parametric OpenSCAD model for all 6 printable parts (edit `red_cap_od` and `bowl_clearance_h` at the top, then set `PART` to export each STL).
- `esp32_nut_dispenser/esp32_nut_dispenser.ino` — ESP32 (or Arduino Uno) firmware with slow-sweep anti-stall control, top bridge-break wiggle, bottom shake-out wiggle, and sealed `90°` parking.
- `docs/4_design_options_3d.html` — Interactive 3D viewer comparing all 4 dispenser design concepts (Rotary Pocket Drum, Horizontal Auger, Rotary Pocket Disc, Dual-Gate Airlock).
- `docs/anti_jam_pocket_drum_3d.html` — Interactive 3D cross-section of the refined anti-jam pocket drum mechanism.

---

## Why This Design Works in 100% PLA (No TPU, No Springs)
1. **Gravity-Returned Rigid PLA Anti-Jam Flap**: PLA creeps and snaps if used as a thin printed leaf spring. Instead, the upper closing edge uses a **rigid PLA paddle hanging freely on an M3 screw**—a protruding almond pushes it upward effortlessly, and gravity drops it back down.
2. **Compact `R = 28 mm` Drum**: Keeps torque low enough for an `SG90` micro servo while still fitting ~8–10 whole almonds in a **flared `22°` V-scoop pocket**.
3. **Asymmetric Throat (`-5 mm`) + Rounded Agitator Lobe**: Collapses almond bridges inside the jar neck.
4. **Stand-Off Dust-Relief Hubs (`1.5 mm`)**: Keeps almond dust/chaff from packing between flat drum faces and housing walls.
5. **Sealed `90°` Park Position**: Between dispenses, the solid cylindrical wall faces upward, keeping soaking-bowl moisture out of the jar.

---

## Recommended PLA Print Settings
- **Material**: PLA (wash only in cool/lukewarm water—never dishwasher/hot water).
- **Layer height**: `0.20 mm`
- **Perimeters / Walls**: `3` (for strong M3 self-tapping holes and stand legs)
- **Infill**: `20%` gyroid or grid
- **Supports**: **None** for `pocket_drum`, `gravity_flap`, `faceplate_sg90`, `faceplate_nema17`, and `red_cap_ring`. For `housing_and_stand`, print upright with **touching-buildplate supports only** under the drum bridge (or split/orient on the rear flat flange).

---

## Hardware Needed
- 1× Empty **NESCAFÉ CLÁSICO 7 oz** jar + its original **red plastic cap** (cut a `~52 mm` hole in the center of the cap).
- 1× **SG90** servo + single-arm white horn (from your starter kit).
- 1× **ESP32** (or Arduino Uno) + 1× push-button + **5V 2A USB phone charger** (do not power the SG90 from the ESP32 5V pin!).
- M3 screws (8× `M3×12` for faceplate + cap ring, 1× `M3×55` or piece of rigid wire/rod for the gravity flap pivot) + 2× M2 screws for SG90 ears.

---

## Assembly Checklist
1. **Cut the red cap**: Cut a `~52 mm` hole in the center of the original red Nescafé cap; sandwich it under `red_cap_ring` on top of the funnel and fasten with 4× M3 screws (or glue).
2. **Install the gravity flap**: Drop `gravity_flap` into the upper-right relief slot and slide the M3 pivot screw through the housing ears. Confirm it swings upward freely with a fingertip and falls back smoothly under gravity.
3. **Zero the SG90 before screwing in the horn**: Flash `esp32_nut_dispenser.ino` and power on so the SG90 moves to **`90°` (SEALED)**. Press the white SG90 horn into the rear slot of `pocket_drum` with the **pocket facing sideways** (solid wall facing UP), then slide the drum into the housing from the rear and bolt `faceplate_sg90` on with 4× M3 screws.
4. **Dry test**: Load ~20 almonds into the jar, screw the jar into the red cap, press the button, and watch the cycle!
