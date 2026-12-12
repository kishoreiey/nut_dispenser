# Assembly, 3D Printing & Wiring Guide

This guide walks through printing, assembling, wiring, calibrating, and troubleshooting your **100% PLA Inverted Nescafé 7 oz Nut Dispenser**.

---

## 1. Measure Your Jar & Bowl First (2 Minutes)

Open `design/nut_dispenser.scad` in [OpenSCAD](https://openscad.org/) and update these 4 lines at the top:

```scad
red_cap_od        = 69.0;  // Measure outer diameter of your red Nescafé 7 oz cap
red_cap_hole_id   = 52.0;  // Hole you will cut in the center of the red cap
bowl_clearance_h  = 72.0;  // Height of your soaking bowl + 10 mm clearance
bowl_clearance_w  = 112.0; // Outer diameter of your soaking bowl + 15 mm clearance
```

---

## 2. Export & Print the PLA Parts (100% Support-Free Modular Version Recommended!)

Instead of printing the tall one-piece `housing_and_stand.stl` (which requires heavy bridge supports), print the **4-piece zero-support modular split** (`drum_housing`, `top_funnel`, `stand_leg` ×2, `stand_base`). It is **100% compatible** with the already-printed `pocket_drum`, `gravity_flap`, `faceplate_sg90`, `faceplate_nema17`, and `red_cap_ring`:

| STL File (`design/stl/`) | Qty | Print Orientation | Supports | Notes |
| :--- | :---: | :--- | :---: | :--- |
| `drum_housing.stl` | 1 | **Front-face down** (already oriented!) | **None** | Open drum bore rises straight up; 45° rear flange corners |
| `top_funnel.stl` | 1 | **Right-side up** on flat flange | **None** | 42.8° flare; bolts/glues to top of `drum_housing` |
| `stand_leg.stl` | **2** | **Flat on side** | **None** | Identical left/right; 3× stronger layer direction |
| `stand_base.stl` | 1 | **Flat on bed** | **None** | Built-in alignment pockets + flush M3 counterbores underneath |
| `pocket_drum.stl` | 1 | Upright on flat rear face | **None** | Check that the SG90 horn recess is clean |
| `gravity_flap.stl` | 1 | Flat on side | **None** | Confirm `Ø3.6 mm` pivot hole is smooth |
| `faceplate_sg90.stl` | 1 | Flat on back | **None** | Swappable later with `faceplate_nema17` |
| `red_cap_ring.stl` | 1 | Flat on bottom | **None** | Clamps your cut-open red cap to `top_funnel` |

### Assembling the 4-Piece Modular Stand & Housing (Bolt or Glue)
1. **Attach `stand_leg` (×2) to `stand_base`**: Drop each leg's bottom tenon into the matching pocket on `stand_base.stl`. Fasten from underneath with **2× M3×16 screws per leg** (counterbored flush) and/or CA superglue.
2. **Mount `drum_housing` between the two legs**: Align the left & right side arms of `drum_housing.stl` with the top 4-hole pattern on each `stand_leg.stl`. Fasten with **2–4× M3×20 screws per side** (or CA glue).
3. **Mount `top_funnel` onto `drum_housing`**: Seat `top_funnel.stl` on the flat top deck of `drum_housing.stl` (funnel offset matches the asymmetric throat) and fasten with **4× M3×12 screws** (or CA glue).

> **PLA Care Warning**: PLA softens above **~55 °C (130 °F)**. Wash parts only in **cool or lukewarm water** (never a dishwasher), and use **room-temperature water** in the soaking bowl underneath.

---

## 3. Modify the Original Red Nescafé Cap

1. Take the original red plastic lid from your empty **NESCAFÉ CLÁSICO 7 oz** jar.
2. Mark a **`~52 mm` circle** centered on the flat top of the lid (leaving a `~7–8 mm` outer rim intact so the internal threads stay strong).
3. Cut out the center circle carefully with a hole saw, rotary tool, or heated craft knife and deburr the edge so almonds slide smoothly.
4. Place the cut cap upside-down on top of the 3D-printed funnel collar, drop `red_cap_ring` over it, and fasten with **4× M3×12 screws** (or food-safe epoxy).

---

## 4. Mechanical Assembly

1. **Install the Gravity Anti-Jam Flap**:
   - Drop `gravity_flap` into the upper-right relief slot of `housing_and_stand`.
   - Slide an **M3×55 screw** (or straight `2.5–3 mm` metal rod) through the front housing ear, through `gravity_flap`, and into the rear ear.
   - **Test**: Flick the flap upward with one finger—it should swing up effortlessly and fall back down smoothly under gravity alone. If it binds, widen the flap's pivot hole slightly with a 3.5 mm drill bit.
2. **Dry-Fit the Drum**:
   - Slide `pocket_drum` into the drum cavity from the rear so its front journal shaft seats into the front bushing hole.
   - Spin it by hand: it should turn freely with **zero rubbing** against the housing walls (thanks to the `1.5 mm` stand-off end hubs).
3. **Mount & Zero the `SG90` Servo BEFORE Closing Up**:
   - Wire and flash the firmware first (Section 5) and power on the board so the `SG90` automatically moves to **`90°` (SEALED)**.
   - Press the **single-arm white `SG90` horn** into the recessed slot on the rear of `pocket_drum` (secure with a tiny M2 screw or drop of CA glue if loose).
   - Mount the `SG90` body into `faceplate_sg90` with **2× M2 screws**.
   - With the `SG90` at **`90°`**, align `pocket_drum` so the **pocket faces sideways** and the **solid cylindrical wall faces straight UP** (sealing the top throat).
   - Press the `SG90` spline onto the horn inside the drum, slide `faceplate_sg90` flush against the rear flange, and bolt it down with **4× M3×12 screws**.

---

## 5. Electronics & Wiring

> **CRITICAL POWER RULE**: Never power the `SG90` from the ESP32's `3.3V`/`5V` pin or Arduino's `5V` pin. When an almond resists slightly, the `SG90` draws `500–700 mA` and will brown-out / reboot your microcontroller. Always use a **5V 2A USB phone charger** with a **shared GND**.

```text
  [5V 2A USB Power Supply]
       | (+5V)                      | (GND)
       +---------> SG90 Red (VCC)   +---------> SG90 Brown (GND)
                                    |
                                    +---------> ESP32 / Uno GND  (SHARED GND!)

  [ESP32]  (or [Arduino Uno])
    GPIO 18  (or D9)  ---------> SG90 Orange/Yellow (Signal)
    GPIO 19  (or D2)  ---------> [Push Button] ---------> GND
```

### Flashing Firmware
- **For ESP32**:
  1. Open `firmware/esp32_nut_dispenser/esp32_nut_dispenser.ino` in Arduino IDE.
  2. Install library **`ESP32Servo`** (via Library Manager).
  3. Select your ESP32 board and COM/USB port, then click **Upload**.
- **For Arduino Uno**:
  1. Open `firmware/arduino_uno_nut_dispenser/arduino_uno_nut_dispenser.ino` in Arduino IDE.
  2. No external libraries needed (uses built-in `Servo.h`).
  3. Select **Arduino Uno** and port, then click **Upload**.

---

## 6. Calibration & Testing

1. **Empty dry run**: Press the push-button without the jar attached. Verify:
   - `90°` = Solid drum wall blocks the top throat (sealed).
   - `5°` = Pocket faces straight up into the throat and does a small bridge-break wiggle.
   - `175°` = Pocket faces straight down into the bowl and does a double shake-out wiggle.
   - Adjust `ANGLE_FILL`, `ANGLE_SEALED`, and `ANGLE_DUMP` by `±5°` in the `.ino` file if needed.
2. **Real almond test**: Fill your Nescafé jar with ~20–30 almonds, screw it into the mounted red cap, place your soaking bowl underneath, and press the button!

---

## 7. Troubleshooting & Future Upgrade

| Symptom | Cause | Fix |
| :--- | :--- | :--- |
| ESP32/Uno reboots when servo moves | Servo powered from MCU 5V pin | Power `SG90` from a dedicated **5V 2A USB charger** with shared GND |
| Pocket rotates empty occasionally | Almonds bridging in jar neck | Increase the top bridge-break wiggle in firmware (`ANGLE_FILL + 18`, 2 repeats) |
| `SG90` stalls on a large almond | Almond wedged under flap or `SG90` torque limit reached | Check that `gravity_flap` swings freely; slow `STEP_DELAY_MS` to `20`; or upgrade to **NEMA 17** |

### Upgrading to NEMA 17 Later (Zero Wasted Prints)
1. Unbolt the 4× M3 screws on `faceplate_sg90` and remove the `SG90`.
2. Print `faceplate_nema17` from `design/nut_dispenser.scad` (~10–15 min print).
3. Bolt a **NEMA 17** (`31×31 mm` M3 pattern) onto `faceplate_nema17` and couple its `5 mm` shaft into the deeper `Ø5.4 mm` rear socket of `pocket_drum`.
4. Drive with a **TMC2209** driver (`EN` pin disabled when idle so you can also add a front manual hand-turn knob!).
