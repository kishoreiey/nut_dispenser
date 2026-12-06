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
//   "pocket_drum"       - R28 flared V-scoop drum + agitator lobe + SG90 horn slot
//   "gravity_flap"      - Rigid PLA gravity-returned anti-jam flap (NO spring!)
//   "faceplate_sg90"    - Swappable rear faceplate for SG90 micro servo
//   "faceplate_nema17"  - Swappable rear faceplate for future NEMA 17 upgrade
//   "red_cap_ring"      - Top clamp ring to bolt/glue your cut-open red cap

$fn = 64;

// --- USER-EDITABLE MEASUREMENTS (mm) ---
red_cap_od        = 69.0;  // Outer diameter of Nescafé 7 oz red plastic cap (measure!)
red_cap_hole_id   = 52.0;  // Hole you cut into the center of the red cap
bowl_clearance_h  = 72.0;  // Vertical clearance under drop chute for your soaking bowl
bowl_clearance_w  = 112.0; // Inner width between stand legs for your bowl

// --- CORE MECHANISM DIMENSIONS (Tuned for SG90 Torque & Whole Almonds) ---
drum_r            = 28.0;  // Compact radius keeps SG90 torque load low
drum_len          = 44.0;  // ~1.8x almond length so nuts don't wedge crosswise
drum_radial_gap   = 1.6;   // Generous clearance for PLA + almond chaff
hub_standoff      = 1.5;   // Raised end hubs prevent dust binding flat faces
housing_wall      = 4.5;
housing_inner_r   = drum_r + drum_radial_gap;
housing_outer_r   = housing_inner_r + housing_wall;
housing_len       = drum_len + 2 * hub_standoff + 1.0; // Total cavity length

drum_center_z     = bowl_clearance_h + 18 + housing_outer_r; // Height of drum axis above table
throat_offset_x   = -5.0;  // Asymmetric throat offset to break almond bridges

// Swappable 4-bolt rear faceplate square
fp_bolt_span      = 54.0;  // M3 bolt spacing (54x54 mm)
fp_size           = 66.0;
fp_thick          = 4.5;

// Gravity flap pivot location (upper-right closing edge)
flap_piv_x        = housing_inner_r - 1.5;
flap_piv_z        = drum_center_z + housing_inner_r - 2.0;

// ============================================================================
// PART DISPATCHER
// ============================================================================
if (PART == "assembly") {
    color("SlateGray", 0.55) housing_and_stand();
    color("Orange")          translate([0, 0, drum_center_z]) rotate([0, 0, 0]) pocket_drum_in_place();
    color("Teal")            gravity_flap_in_place();
    color("DodgerBlue")      faceplate_sg90_in_place();
    color("Crimson", 0.85)   red_cap_ring_in_place();
} else if (PART == "housing_and_stand") {
    // Print lying flat on its back or upright (minimal/no supports)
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
// 1. POCKET DRUM (Flared V-Scoop + R5 Bullnose + Agitator Lobe + SG90 Horn)
// ============================================================================
module pocket_drum_2d() {
    difference() {
        union() {
            circle(r = drum_r);
            // Smooth rounded bridge-breaker agitator lobe on bottom (-Y in 2D)
            // Sweeps into lower throat during rotation to collapse almond arches
            translate([0, -drum_r + 1.5])
                scale([1.4, 0.9])
                circle(r = 5.5);
        }
        // Flared V-Scoop pocket (+Y in 2D = UP when at 0 deg)
        // Drafted >22 deg walls + rounded U-floor so almonds never wedge!
        offset(r = 4.0) offset(r = -4.0) // R4 smooth floor
        polygon(points = [
            [-11, drum_r - 22],
            [ 11, drum_r - 22],
            [ 21, drum_r + 6],
            [-21, drum_r + 6]
        ]);
    }
}

module pocket_drum_print() {
    // Oriented with rear motor face at Z=0 for clean support-free upright printing
    difference() {
        union() {
            // Rear dust-relief standoff hub
            cylinder(h = hub_standoff, r = 11);
            // Main drum body
            translate([0, 0, hub_standoff])
                linear_extrude(height = drum_len)
                pocket_drum_2d();
            // Front dust-relief standoff hub + front journal shaft
            translate([0, 0, hub_standoff + drum_len]) {
                cylinder(h = hub_standoff, r = 11);
                // Front support shaft (rides inside front housing bushing)
                cylinder(h = hub_standoff + 10, r = 4.0);
            }
        }
        // Rear SG90 single-arm white horn recess (press-fit + M2 screw)
        // Standard SG90 horn hub ~7.4mm OD, arm ~16mm long x 4.2mm wide x 2.0mm deep
        translate([0, 0, -0.1]) {
            cylinder(h = 4.2, r = 3.8);
            hull() {
                cylinder(h = 2.4, r = 3.8);
                translate([14.5, 0, 0]) cylinder(h = 2.4, r = 2.1);
            }
            // Center M2 clearance hole
            cylinder(h = 12, r = 1.4);
        }
        // Optional D-shaft hole for future NEMA 17 coupler (5.2mm) deeper inside
        translate([0, 0, 4.2])
            cylinder(h = 14, r = 2.7);
    }
}

module pocket_drum_in_place() {
    // Maps Z-axis of print to Y-axis (rear = -Y, front = +Y)
    translate([0, -housing_len/2 + 0.5, 0])
        rotate([-90, 0, 0])
        pocket_drum_print();
}

// ============================================================================
// 2. GRAVITY-RETURNED RIGID PLA ANTI-JAM FLAP (No Spring, Zero PLA Creep!)
// ============================================================================
module gravity_flap_print() {
    // Rigid PLA paddle hanging on an M3 screw at origin; thickened tip gives gentle gravity return
    flap_w = drum_len - 2.0; // Fits freely inside housing with 1mm side clearance
    difference() {
        linear_extrude(height = flap_w) {
            hull() {
                circle(r = 4.2);              // Pivot boss
                translate([-21, -7]) circle(r = 3.2); // Weighted rounded tip
            }
            // Extra gravity mass on top-back of tip
            translate([-19, -5]) circle(r = 4.0);
        }
        // Free-swinging M3 pivot hole (3.5mm so it pivots effortlessly!)
        translate([0, 0, -1]) cylinder(h = flap_w + 2, r = 1.75);
    }
}

module gravity_flap_in_place() {
    translate([flap_piv_x, -drum_len/2 + 1.0, flap_piv_z])
        rotate([-90, 0, 0])
        gravity_flap_print();
}

// ============================================================================
// 3. MAIN HOUSING & WIDE STABLE STAND
// ============================================================================
module housing_and_stand() {
    base_w = bowl_clearance_w + 36;
    base_d = 115;
    leg_w  = 14;
    leg_d  = housing_len + 12;

    difference() {
        union() {
            // Wide anti-tip base plate
            translate([-base_w/2, -base_d/2, 0])
                cube([base_w, base_d, 6]);

            // Twin sturdy side legs supporting the heavy inverted glass jar
            for (sx = [-1, 1]) {
                translate([sx * (bowl_clearance_w/2 + leg_w/2) - leg_w/2, -leg_d/2, 6])
                    cube([leg_w, leg_d, drum_center_z + 10]);
            }

            // Cross bridge tying legs to cylindrical drum housing
            translate([-(bowl_clearance_w/2 + leg_w), -housing_len/2 - housing_wall, drum_center_z - 16])
                cube([bowl_clearance_w + 2*leg_w, housing_len + 2*housing_wall, 32]);

            // Cylindrical Drum Housing (along Y axis)
            translate([0, -housing_len/2 - housing_wall, drum_center_z])
                rotate([-90, 0, 0])
                cylinder(h = housing_len + 2*housing_wall, r = housing_outer_r);

            // Rear Swappable 4-Bolt Faceplate Flange (at Y = -housing_len/2 - housing_wall)
            translate([-fp_size/2, -housing_len/2 - housing_wall, drum_center_z - fp_size/2])
                cube([fp_size, housing_wall + 2, fp_size]);

            // Top Asymmetric Funnel & Mounting Collar for Reused Red Cap
            translate([throat_offset_x, 0, drum_center_z + housing_outer_r - 4])
                cylinder(h = 24, r1 = 26, r2 = red_cap_od/2 + 5);

            // Bottom Drop Chute Funnel
            translate([0, 0, drum_center_z - housing_outer_r - 16])
                cylinder(h = 20, r1 = 20, r2 = 25);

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

        // 2. Front shaft bushing hole (0.4mm clearance for smooth PLA spin)
        translate([0, housing_len/2 - 1, drum_center_z])
            rotate([-90, 0, 0])
            cylinder(h = housing_wall + 4, r = 4.4);

        // 3. Asymmetric top almond throat (60 deg steep walls)
        translate([throat_offset_x, 0, drum_center_z + housing_inner_r - 12])
            cylinder(h = 38, r1 = 21, r2 = red_cap_hole_id/2);

        // 4. Relief pocket on upper-right closing edge so gravity flap swings upward freely!
        translate([4, -drum_len/2, drum_center_z + housing_inner_r - 6])
            cube([housing_inner_r + 4, drum_len, 24]);

        // 5. Bottom drop chute opening
        translate([0, 0, drum_center_z - housing_outer_r - 18])
            cylinder(h = 28, r1 = 17, r2 = 22);

        // 6. Gravity flap M3 pivot screw hole
        translate([flap_piv_x, -housing_len/2 - housing_wall - 1, flap_piv_z])
            rotate([-90, 0, 0])
            cylinder(h = housing_len + 2*housing_wall + 2, r = 1.6);

        // 7. Four M3 mounting holes for swappable rear motor faceplate
        for (sx = [-1, 1], sz = [-1, 1]) {
            translate([sx * fp_bolt_span/2, -housing_len/2 - housing_wall - 1, drum_center_z + sz * fp_bolt_span/2])
                rotate([-90, 0, 0])
                cylinder(h = 14, r = 1.55); // Self-tapping M3 in PLA
        }

        // 8. Four M3 holes on top collar to bolt red_cap_ring
        for (a = [45, 135, 225, 315]) {
            translate([throat_offset_x + cos(a)*(red_cap_od/2 + 1.5), sin(a)*(red_cap_od/2 + 1.5), drum_center_z + housing_outer_r + 10])
                cylinder(h = 14, r = 1.55);
        }
    }
}

// ============================================================================
// 4. SWAPPABLE REAR FACEPLATE A: SG90 MICRO SERVO (Starts for $0!)
// ============================================================================
module faceplate_sg90_print() {
    // SG90 shaft is offset ~5.9mm from body center along its 22.8mm length
    sg90_w = 23.2;
    sg90_h = 12.8;
    shaft_offset_x = 5.9;

    difference() {
        union() {
            translate([-fp_size/2, -fp_size/2, 0])
                cube([fp_size, fp_size, fp_thick]);
            // Alignment boss that registers inside rear drum cavity
            translate([0, 0, fp_thick])
                difference() {
                    cylinder(h = 2.5, r = housing_inner_r - 0.35);
                    cylinder(h = 3.0, r = housing_inner_r - 4.0);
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
                    cylinder(h = 2.5, r = housing_inner_r - 0.35);
                    cylinder(h = 3.0, r = housing_inner_r - 4.0);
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
    // Drop your cut-open red cap upside-down inside this ring and bolt to top collar
    difference() {
        cylinder(h = 6, r = red_cap_od/2 + 5);
        translate([0, 0, -1]) cylinder(h = 8, r = red_cap_hole_id/2);
        // Recessed shelf for the red cap rim
        translate([0, 0, 2.5]) cylinder(h = 4, r = red_cap_od/2 + 0.4);
        for (a = [45, 135, 225, 315]) {
            translate([cos(a)*(red_cap_od/2 + 1.5), sin(a)*(red_cap_od/2 + 1.5), -1])
                cylinder(h = 8, r = 1.75);
        }
    }
}

module red_cap_ring_in_place() {
    translate([throat_offset_x, 0, drum_center_z + housing_outer_r + 20])
        red_cap_ring_print();
}
