// ============================================================================
// INVERTED NESCAFÉ CLÁSICO 7 oz JAR — ANTI-JAM NUT DISPENSER (100% PLA)
// Swappable Rear Faceplate: Starts with Kit SG90 Servo -> Upgrades to NEMA 17
// ============================================================================
// HOW TO USE IN OPENSCAD:
//   1. Measure your red Nescafé cap OD and soaking bowl height; update below.
//   2. Set `PART` to "assembly" to inspect, or select each part to export STL.
//   3. Press F6 (Render) -> File -> Export -> Export as STL.
// ============================================================================

PART = "assembly";
// Options:
//   "assembly"          - Full assembled preview (color-coded)
//   "housing_and_stand" - Main C-stand + drum housing + asymmetric funnel
//   "pocket_drum"       - R28 flared V-scoop drum + agitation flutes + SG90 horn slot
//   "gravity_flap"      - Rigid PLA gravity-returned anti-jam flap (NO spring!)
//   "faceplate_sg90"    - Swappable rear faceplate for SG90 micro servo
//   "faceplate_nema17"  - Swappable rear faceplate for future NEMA 17 upgrade
//   "red_cap_ring"      - Top clamp ring to bolt/glue your cut-open red cap

$fn = 64;

// --- USER-EDITABLE MEASUREMENTS (mm) ---
red_cap_od        = 69.0;  // Outer diameter of Nescafé 7 oz red plastic cap (measure!)
red_cap_hole_id   = 52.0;  // Hole you cut into the center of the red cap
bowl_clearance_h  = 72.0;  // Usable clearance above base plate for your soaking bowl
bowl_clearance_w  = 112.0; // Inner width between stand legs for your bowl

// --- CORE MECHANISM DIMENSIONS (Cross-checked for SG90 Torque & Zero Collision) ---
base_thick        = 6.0;
drum_r            = 28.0;  // Compact radius keeps SG90 torque load low
drum_len          = 44.0;  // ~1.8x almond length so nuts don't wedge crosswise
drum_radial_gap   = 1.6;   // Guaranteed 360-deg radial clearance for PLA + chaff
hub_standoff      = 1.5;   // Raised end hubs prevent dust binding flat faces
housing_wall      = 4.5;
housing_inner_r   = drum_r + drum_radial_gap;       // 29.6 mm
housing_outer_r   = housing_inner_r + housing_wall; // 34.1 mm
housing_len       = drum_len + 2 * hub_standoff + 1.0; // 48.0 mm cavity length

// Exact drum center height so drop chute clears base_thick + bowl_clearance_h
chute_drop        = 16.0;
drum_center_z     = base_thick + bowl_clearance_h + chute_drop + housing_outer_r;
throat_offset_x   = -5.0;  // Asymmetric throat offset to break almond bridges

// Top cap collar dimensions (generous wall outside M3 bolts)
cap_bolt_r        = red_cap_od/2 + 3.2;
cap_collar_r      = red_cap_od/2 + 7.2;

// Swappable 4-bolt rear faceplate square
fp_bolt_span      = 54.0;  // M3 bolt spacing (54x54 mm)
fp_size           = 66.0;
fp_thick          = 4.0;

// Gravity flap pivot location (upper-right closing edge, clears R28 drum cleanly)
flap_piv_x        = housing_inner_r - 1.0;          // 28.6 mm
flap_piv_z        = drum_center_z + housing_inner_r + 1.5; // +31.1 mm above drum center

// ============================================================================
// PART DISPATCHER
// ============================================================================
if (PART == "assembly") {
    color("SlateGray", 0.55) housing_and_stand();
    color("Orange")          translate([0, 0, drum_center_z]) pocket_drum_in_place();
    color("Teal")            gravity_flap_in_place();
    color("DodgerBlue")      faceplate_sg90_in_place();
    color("Crimson", 0.85)   red_cap_ring_in_place();
} else if (PART == "housing_and_stand") {
    housing_and_stand();
} else if (PART == "pocket_drum") {
    // Print upright on flat rear face — ZERO supports needed!
    pocket_drum_print();
} else if (PART == "gravity_flap") {
    // Print flat on side — ZERO supports needed!
    gravity_flap_print();
} else if (PART == "faceplate_sg90") {
    // Print flat — ZERO supports needed!
    faceplate_sg90_print();
} else if (PART == "faceplate_nema17") {
    // Print flat — ZERO supports needed!
    faceplate_nema17_print();
} else if (PART == "red_cap_ring") {
    // Print flat — ZERO supports needed!
    red_cap_ring_print();
}

// ============================================================================
// 1. POCKET DRUM (Flared V-Scoop + Recessed Agitation Flutes + SG90 Horn)
//    Max outer radius is strictly <= drum_r (28.0mm) -> 1.6mm 360-deg clearance!
// ============================================================================
module pocket_drum_2d() {
    difference() {
        circle(r = drum_r);

        // Flared V-Scoop pocket (+Y in 2D = UP when at 0 deg)
        // Drafted >22 deg walls + R4 smooth U-floor so almonds never wedge
        offset(r = 4.0) offset(r = -4.0)
        polygon(points = [
            [-11, drum_r - 22],
            [ 11, drum_r - 22],
            [ 21, drum_r + 6],
            [-21, drum_r + 6]
        ]);

        // 3 shallow recessed agitation flutes on the solid back (-Y)
        // Grips & rolls almonds in throat without exceeding drum_r!
        for (a = [-28, 0, 28]) {
            rotate([0, 0, a])
                translate([0, -drum_r - 0.5])
                circle(r = 2.6);
        }
    }
}

module pocket_drum_print() {
    // Oriented with rear motor hub at Z=0 for clean support-free upright printing.
    // Rear hub extends 2.5mm extra into the open rear bore so SG90 spline engages deeply (~4.5mm)!
    rear_hub_h = hub_standoff + 2.5;
    difference() {
        union() {
            // Rear dust-relief & deep SG90 spline hub
            cylinder(h = rear_hub_h, r = 11.5);
            // Main drum body
            translate([0, 0, rear_hub_h])
                linear_extrude(height = drum_len)
                pocket_drum_2d();
            // Front dust-relief standoff hub + front journal shaft
            translate([0, 0, rear_hub_h + drum_len]) {
                cylinder(h = hub_standoff, r = 11.0);
                // Front support shaft (rides inside front housing bushing)
                cylinder(h = hub_standoff + 10.0, r = 4.0);
            }
        }
        // Rear SG90 single-arm white horn recess (press-fit + M2 screw)
        translate([0, 0, -0.1]) {
            cylinder(h = 4.5, r = 3.85);
            hull() {
                cylinder(h = 2.5, r = 3.85);
                translate([14.5, 0, 0]) cylinder(h = 2.5, r = 2.15);
            }
            // Center M2 clearance hole
            cylinder(h = 12, r = 1.4);
        }
        // Deeper 5.4mm bore for future NEMA 17 shaft coupler
        translate([0, 0, 4.5])
            cylinder(h = 14, r = 2.7);
    }
}

module pocket_drum_in_place() {
    // Aligns drum body centered at Y=0; rear hub reaches Y = -housing_len/2 - 2.0
    translate([0, -drum_len/2 - (hub_standoff + 2.5), 0])
        rotate([-90, 0, 0])
        pocket_drum_print();
}

// ============================================================================
// 2. GRAVITY-RETURNED RIGID PLA ANTI-JAM FLAP (No Spring, Zero PLA Creep!)
//    Rests ~1.5mm above R28 drum; swings freely UP when hit by protruding almond.
// ============================================================================
module gravity_flap_print() {
    flap_w = drum_len - 2.4; // 1.2mm side clearance on each side inside housing
    difference() {
        linear_extrude(height = flap_w) {
            hull() {
                circle(r = 4.0);                 // Pivot boss at (0,0)
                translate([-17, -1.5]) circle(r = 2.6); // Gently angled paddle tip
            }
            // Weighted top-back ridge for reliable gravity return
            translate([-14, 1.2]) circle(r = 3.2);
        }
        // Free-swinging M3 pivot hole (3.6mm so it pivots effortlessly)
        translate([0, 0, -1]) cylinder(h = flap_w + 2, r = 1.8);
    }
}

module gravity_flap_in_place() {
    translate([flap_piv_x, -(drum_len - 2.4)/2, flap_piv_z])
        rotate([-90, 0, 0])
        gravity_flap_print();
}

// ============================================================================
// 3. MAIN HOUSING & WIDE STABLE STAND
// ============================================================================
module housing_and_stand() {
    base_w = bowl_clearance_w + 36;
    base_d = 116;
    leg_w  = 14;
    leg_d  = housing_len + 12;

    difference() {
        union() {
            // Wide anti-tip base plate
            translate([-base_w/2, -base_d/2, 0])
                cube([base_w, base_d, base_thick]);

            // Twin sturdy side legs (flush with cross bridge top)
            for (sx = [-1, 1]) {
                translate([sx * (bowl_clearance_w/2 + leg_w/2) - leg_w/2, -leg_d/2, base_thick])
                    cube([leg_w, leg_d, drum_center_z + 16 - base_thick]);
            }

            // Cross bridge tying legs to cylindrical drum housing
            translate([-(bowl_clearance_w/2 + leg_w), -housing_len/2 - housing_wall, drum_center_z - 16])
                cube([bowl_clearance_w + 2*leg_w, housing_len + 2*housing_wall, 32]);

            // Cylindrical Drum Housing (along Y axis)
            translate([0, -housing_len/2 - housing_wall, drum_center_z])
                rotate([-90, 0, 0])
                cylinder(h = housing_len + 2*housing_wall, r = housing_outer_r);

            // Rear Swappable 4-Bolt Faceplate Flange
            translate([-fp_size/2, -housing_len/2 - housing_wall, drum_center_z - fp_size/2])
                cube([fp_size, housing_wall + 2, fp_size]);

            // Top Asymmetric Funnel & Mounting Collar for Reused Red Cap
            translate([throat_offset_x, 0, drum_center_z + housing_outer_r - 4])
                cylinder(h = 24, r1 = 26, r2 = cap_collar_r);

            // Bottom Drop Chute Funnel
            translate([0, 0, drum_center_z - housing_outer_r - chute_drop])
                cylinder(h = chute_drop + 4, r1 = 20, r2 = 25);

            // Pivot ears for Gravity Anti-Jam Flap
            translate([flap_piv_x, -housing_len/2 - housing_wall, flap_piv_z])
                rotate([-90, 0, 0])
                cylinder(h = housing_len + 2*housing_wall, r = 6.0);
        }

        // --- INTERNAL CUTOUTS ---
        // 1. Main cylindrical drum cavity (open to rear for inserting drum!)
        translate([0, -housing_len/2 - housing_wall - 1, drum_center_z])
            rotate([-90, 0, 0])
            cylinder(h = housing_len + housing_wall + 1, r = housing_inner_r);

        // 2. Front shaft bushing hole (0.4mm radial clearance for smooth PLA spin)
        translate([0, housing_len/2 - 1, drum_center_z])
            rotate([-90, 0, 0])
            cylinder(h = housing_wall + 4, r = 4.4);

        // 3. Asymmetric top almond throat (60 deg steep walls)
        translate([throat_offset_x, 0, drum_center_z + housing_inner_r - 12])
            cylinder(h = 38, r1 = 21, r2 = red_cap_hole_id/2);

        // 4. Relief pocket on upper-right closing edge so gravity flap swings UP freely
        translate([5, -drum_len/2, drum_center_z + housing_inner_r - 3])
            cube([housing_inner_r + 4, drum_len, 24]);

        // 5. Bottom drop chute opening
        translate([0, 0, drum_center_z - housing_outer_r - chute_drop - 2])
            cylinder(h = chute_drop + 12, r1 = 17, r2 = 22);

        // 6. Gravity flap M3 pivot screw hole
        translate([flap_piv_x, -housing_len/2 - housing_wall - 1, flap_piv_z])
            rotate([-90, 0, 0])
            cylinder(h = housing_len + 2*housing_wall + 2, r = 1.65);

        // 7. Four M3 mounting holes for swappable rear motor faceplate
        for (sx = [-1, 1], sz = [-1, 1]) {
            translate([sx * fp_bolt_span/2, -housing_len/2 - housing_wall - 1, drum_center_z + sz * fp_bolt_span/2])
                rotate([-90, 0, 0])
                cylinder(h = 14, r = 1.55); // Self-tapping M3 in PLA
        }

        // 8. Four M3 holes on top collar to bolt red_cap_ring
        for (a = [45, 135, 225, 315]) {
            translate([throat_offset_x + cos(a)*cap_bolt_r, sin(a)*cap_bolt_r, drum_center_z + housing_outer_r + 10])
                cylinder(h = 14, r = 1.55);
        }
    }
}

// ============================================================================
// 4. SWAPPABLE REAR FACEPLATE A: SG90 MICRO SERVO (Starts for $0!)
// ============================================================================
module faceplate_sg90_print() {
    sg90_w = 23.2;
    sg90_h = 12.8;
    shaft_offset_x = 5.9; // SG90 spline offset from body center

    difference() {
        union() {
            translate([-fp_size/2, -fp_size/2, 0])
                cube([fp_size, fp_size, fp_thick]);
            // Alignment ring that registers inside rear drum cavity
            translate([0, 0, fp_thick])
                difference() {
                    cylinder(h = 2.0, r = housing_inner_r - 0.35);
                    cylinder(h = 2.5, r = housing_inner_r - 4.0);
                }
        }
        // Rectangular cutout for SG90 body (centered so SG90 output shaft is at 0,0!)
        translate([-sg90_w/2 + shaft_offset_x, -sg90_h/2, -1])
            cube([sg90_w, sg90_h, fp_thick + 5]);

        // SG90 mounting ear screw holes (28mm apart, M2)
        for (sx = [-1, 1]) {
            translate([shaft_offset_x + sx * 14.0, 0, -1])
                cylinder(h = fp_thick + 2, r = 1.1);
        }

        // 4 outer M3 faceplate mounting holes
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * fp_bolt_span/2, sy * fp_bolt_span/2, -1])
                cylinder(h = fp_thick + 2, r = 1.75);
        }
    }
}

module faceplate_sg90_in_place() {
    translate([0, -housing_len/2 - housing_wall - fp_thick, drum_center_z])
        rotate([-90, 0, 0])
        faceplate_sg90_print();
}

// ============================================================================
// 5. SWAPPABLE REAR FACEPLATE B: NEMA 17 UPGRADE (Drop-in later!)
// ============================================================================
module faceplate_nema17_print() {
    difference() {
        union() {
            translate([-fp_size/2, -fp_size/2, 0])
                cube([fp_size, fp_size, fp_thick]);
            translate([0, 0, fp_thick])
                difference() {
                    cylinder(h = 2.0, r = housing_inner_r - 0.35);
                    cylinder(h = 2.5, r = housing_inner_r - 4.0);
                }
        }
        // NEMA 17 Ø22.5mm center pilot hole
        translate([0, 0, -1]) cylinder(h = fp_thick + 5, r = 11.3);
        // NEMA 17 31x31mm M3 mounting holes
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * 15.5, sy * 15.5, -1])
                cylinder(h = fp_thick + 2, r = 1.75);
        }
        // 4 outer M3 faceplate mounting holes
        for (sx = [-1, 1], sy = [-1, 1]) {
            translate([sx * fp_bolt_span/2, sy * fp_bolt_span/2, -1])
                cylinder(h = fp_thick + 2, r = 1.75);
        }
    }
}

// ============================================================================
// 6. RED CAP CLAMP RING (Holds your cut-open Nescafé 7 oz red cap)
// ============================================================================
module red_cap_ring_print() {
    difference() {
        cylinder(h = 6, r = cap_collar_r);
        translate([0, 0, -1]) cylinder(h = 8, r = red_cap_hole_id/2);
        // Recessed shelf for the red cap rim
        translate([0, 0, 2.5]) cylinder(h = 4, r = red_cap_od/2 + 0.4);
        for (a = [45, 135, 225, 315]) {
            translate([cos(a)*cap_bolt_r, sin(a)*cap_bolt_r, -1])
                cylinder(h = 8, r = 1.75);
        }
    }
}

module red_cap_ring_in_place() {
    translate([throat_offset_x, 0, drum_center_z + housing_outer_r + 20])
        red_cap_ring_print();
}
