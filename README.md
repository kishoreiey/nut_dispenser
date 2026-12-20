# Inverted Nescafé 7 oz Jar — 100% PLA Anti-Jam Nut Dispenser

A modular, single-jar autonomous almond dispenser built around an inverted **NESCAFÉ CLÁSICO 7 oz** glass jar. Designed for **100% PLA 3D printing** and starting for **$0** using the **SG90 micro servo** from a standard Arduino robot car kit—with a **4-bolt swappable rear faceplate** so you can upgrade to a **NEMA 17 stepper** later without reprinting the stand or housing.

---

## Repository Structure

```text
nut_dispenser/
├── design/
│   ├── nut_dispenser.scad               # Parametric OpenSCAD model (all 6 printable PLA parts)
│   ├── export_stls.sh                   # Batch-export script for OpenSCAD CLI / Docker
│   ├── stl/                             # Ready-to-slice manifold STL files (verified watertight)
│   │   ├── drum_housing_front.stl       # [RECOMMENDED 2-PIECE] Front half (flat on bed, 0 bridges, 0 supports!)
│   │   ├── drum_housing_rear.stl        # [RECOMMENDED 2-PIECE] Rear half  (flat on bed, 0 bridges, 0 supports!)
│   │   ├── drum_housing.stl             # (Optional) 1-piece drum housing
│   │   ├── top_funnel.stl               # [EASY PRINT, 0 supports] Bolt/glue-on asymmetric funnel
│   │   ├── stand_leg.stl                # [EASY PRINT, 0 supports] Print 2x flat on side
│   │   ├── stand_base.stl               # [EASY PRINT, 0 supports] Wide base w/ leg sockets
│   │   ├── housing_and_stand.stl        # (Optional) Legacy one-piece stand + housing
│   │   ├── pocket_drum.stl              #  56.0 x  50.2 x  59.5 mm
│   │   ├── gravity_flap.stl             #  23.6 x   8.5 x  41.6 mm
│   │   ├── faceplate_sg90.stl           #  66.0 x  66.0 x   6.0 mm
│   │   ├── faceplate_nema17.stl         #  66.0 x  66.0 x   6.0 mm
│   │   └── red_cap_ring.stl             #  83.4 x  83.4 x   6.0 mm
│   ├── 4_design_options_3d.html         # Interactive 3D viewer comparing 4 dispenser concepts
│   └── anti_jam_pocket_drum_3d.html     # Interactive 3D cross-section of the anti-jam drum
├── firmware/
│   ├── esp32_nut_dispenser/
│   │   ├── esp32_nut_dispenser.ino      # ESP32 firmware (SG90 360° + http://nutdispenser.local + NTP schedule)
│   │   ├── web_ui.h                     # Mobile-friendly Web UI hosted directly on the ESP32
│   │   ├── wifi_config.example.h        # Copy to wifi_config.h (gitignored) with your Wi-Fi credentials
│   │   ├── platformio.ini               # PlatformIO build/upload config (esp32dev)
│   │   └── send_cmd.py                  # Quick Serial test helper (d, f, b, t <ms>, x)
│   └── arduino_uno_nut_dispenser/
│       └── arduino_uno_nut_dispenser.ino # Arduino Uno firmware (built-in Servo.h)
├── docs/
│   └── ASSEMBLY_AND_WIRING.md           # Full printing, assembly, wiring & calibration guide
└── README.md
```

---

## Key Anti-Jam Features (100% Rigid PLA — No TPU or Springs)

1. **Gravity-Returned Rigid PLA Deflector Flap**: Replaces fragile printed springs with a free-pivoting rigid PLA flap on an M3 screw—protruding almonds lift it effortlessly and gravity resets it with zero PLA creep.
2. **Compact `R = 28 mm` Flared V-Scoop Drum**: Drafted `>22°` pocket walls and rounded floor prevent almonds from wedging crosswise while keeping torque low for an `SG90` servo.
3. **Asymmetric Throat (`-5 mm`) + Rounded Agitator Lobe**: Collapses almond bridges inside the jar neck.
4. **Stand-Off Dust-Relief Hubs (`1.5 mm`)**: Stops almond chaff from packing between flat drum ends and housing walls.
5. **Sealed `90°` Park Position**: Parks with the solid cylindrical wall facing up to block humidity from the soaking bowl below.

---

## Bill of Materials (Starter Build)

| Item | Qty | Notes |
| :--- | :---: | :--- |
| Empty **NESCAFÉ CLÁSICO 7 oz** glass jar + red lid | 1 | Cut a `~52 mm` hole in the red lid (no 3D-printed threads needed!) |
| PLA filament | ~180 g | Cool/lukewarm wash only |
| `SG90` 9g micro servo + single-arm horn | 1 | From your Arduino 4WD starter kit |
| ESP32 **or** Arduino Uno + push-button | 1 | Both firmwares included in `firmware/` |
| 5V 2A USB phone charger | 1 | Dedicated servo power (shared GND with MCU) |
| M3 screws (`M3×12` × 8, `M3×55` × 1) + M2 × 2 | 11 | Faceplate, red cap ring, gravity flap pivot, SG90 ears |

---

## Quick Start

1. Open **`design/4_design_options_3d.html`** or **`design/anti_jam_pocket_drum_3d.html`** in any browser to inspect the 3D mechanisms interactively.
2. Follow **[docs/ASSEMBLY_AND_WIRING.md](docs/ASSEMBLY_AND_WIRING.md)** to customize your jar/bowl dimensions in OpenSCAD, print the 5 PLA parts, wire the servo + button, and flash your ESP32 or Arduino Uno.
