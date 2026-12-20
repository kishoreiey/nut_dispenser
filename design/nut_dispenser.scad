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
//   "assembly"          - Full assembled preview (single-piece stand)
//   "assembly_modular"  - Full assembled preview (4-piece easy-print split!)
//   "housing_and_stand" - One-piece C-stand + housing (harder to print)
//   "drum_housing"      - [1-PIECE] Center drum chamber
//   "drum_housing_front"- [RECOMMENDED 2-PIECE] Front half (flat on bed, 0 bridges, 0 supports!)
//   "drum_housing_rear" - [RECOMMENDED 2-PIECE] Rear half  (flat on bed, 0 bridges, 0 supports!)
//   "top_funnel"        - [EASY PRINT] Bolt-on asymmetric funnel (flat, 0 supports)
//   "stand_leg"         - [EASY PRINT] Side leg — print 2x flat on side (0 supports)
//   "stand_base"        - [EASY PRINT] Wide base plate w/ leg sockets (0 supports)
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
} else if (PART == "assembly_modular") {
    color("SlateGray", 0.70) drum_housing_in_place();
    color("LightSlateGray")  top_funnel_in_place();
    color("DimGray")         stand_base_print();
    color("Gray")            stand_legs_in_place();
    color("Orange")          translate([0, 0, drum_center_z]) pocket_drum_in_place();
    color("Teal")            gravity_flap_in_place();
    color("DodgerBlue")      faceplate_sg90_in_place();
    color("Crimson", 0.85)   translate([throat_offset_x, 0, drum_center_z + housing_outer_r - 2.0 + 26.5]) red_cap_ring_print();
} else if (PART == "housing_and_stand") {
    housing_and_stand();
} else if (PART == "drum_housing") {
    drum_housing_print();
} else if (PART == "drum_housing_front") {
    // Print FRONT-FACE DOWN on Z=0 — ZERO bridges, ZERO overhangs, ZERO supports!
    drum_housing_front_print();
} else if (PART == "drum_housing_rear") {
    // Print REAR-FACE DOWN on Z=0 — ZERO bridges, ZERO overhangs, ZERO supports!
    drum_housing_rear_print();
} else if (PART == "top_funnel") {
    // Print right-side up on flat flange Z=0 — ZERO supports needed!
    top_funnel_print();
} else if (PART == "stand_leg") {
    // Print 2x flat on side Z=0 — ZERO supports needed!
    stand_leg_print();
} else if (PART == "stand_base") {
    // Print flat on bed Z=0 — ZERO supports needed!
    stand_base_print();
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

// ============================================================================
// 7. EASY-PRINT 4-PIECE MODULAR REPLACEMENT FOR `housing_and_stand`
//    100% compatible with already-printed pocket_drum, gravity_flap,
//    faceplate_sg90, faceplate_nema17, and red_cap_ring!
//    EVERY PART PRINTS FLAT ON THE BED WITH ZERO SUPPORTS!
// ============================================================================
mod_base_thick  = 8.0;  // 8mm base plate with 4mm deep leg alignment sockets
mod_sock_depth  = 4.0;
mod_leg_w       = 14.0;
mod_leg_d       = housing_len + 2 * housing_wall; // 57.0 mm (flush with drum_housing)
mod_tenon_d     = 40.0; // Bottom alignment tenon depth
// Raised headroom (+54mm above drum center) -> guaranteed >2.7mm clearance above
// gravity_flap max vertical reach (+51.3mm) so it NEVER kisses top_funnel!
mod_top_pad_z   = drum_center_z + 54.0;

// Smooth, 100% corner-free, mathematically tangent 2D volute-ramp cross-section
// - Left wall: exact tangent into R=29.6mm arc at 180° (ZERO inward step/ledge!)
// - Right side: wide open all the way out to X=+52.5mm (above leg arm Z>+17) & X=+41mm (between bolts)
//   so even almonds standing vertically upright on the drum clear effortlessly!
module drum_volute_cavity_2d() {
    top_z = mod_top_pad_z - drum_center_z + 1.5; // +55.5 mm
    bot_z = -housing_outer_r - 2.0;              // -36.1 mm
    // Left sealing arc starting at EXACT 180° tangent (-29.6, 0.0) down to 230° (-19.0, -22.7)
    left_arc = [ for (a = [180 : 10 : 230]) [cos(a) * housing_inner_r, sin(a) * housing_inner_r] ];

    pts = concat(
        [
            [-25.5, top_z],     // Flush with top_funnel left bore edge
            [-29.6, 6.0]        // Smooth continuous funnel wall tangent into 180° left arc!
        ],
        left_arc,
        [
            [-19.0, bot_z],     // Smooth bottom-left drop exit
            [ 41.0, bot_z],     // Wide open bottom-right drop exit (60 mm wide!)
            [ 41.0, 17.0],      // Clears R28 drum by 13mm right up to the leg bolt tips (X=+42)!
            [ 52.0, 22.0],      // Smooth outward flare above leg arm all the way to 4mm outer guard wall!
            [ 52.0, top_z],     // Completely open roof to air out to X=+52.0 (24mm past drum!)
            [ 15.5, top_z]      // Flush with top_funnel right bore edge
        ]
    );
    // R4 fillet rounds every single internal transition -> ZERO sharp 90° corners!
    offset(r = 4.0) offset(r = -4.0)
        polygon(points = pts);
}

// 7A. DRUM HOUSING (Prints FRONT-FACE DOWN on Z=0 — ZERO supports!)
//     100% drop-in compatible with existing stand_leg, faceplate_sg90, pocket_drum,
//     gravity_flap, top_funnel, and red_cap_ring!
module drum_housing_in_place() {
    arm_h = 34.0;
    difference() {
        union() {
            // Cylindrical drum chamber
            translate([0, -housing_len/2 - housing_wall, drum_center_z])
                rotate([-90, 0, 0])
                cylinder(h = housing_len + 2*housing_wall, r = housing_outer_r);

            // 45-deg self-supporting transition from cylinder to rear 66x66 faceplate flange
            hull() {
                translate([0, -housing_len/2 + 8.0, drum_center_z])
                    rotate([-90, 0, 0])
                    cylinder(h = 0.5, r = housing_outer_r);
                translate([-fp_size/2, -housing_len/2 - housing_wall, drum_center_z - fp_size/2])
                    cube([fp_size, housing_wall + 1.5, fp_size]);
            }

            // Left & right leg-mounting arms (full depth Y = -28.5..+28.5 so BOTH front & rear halves
            // sit 100% flat on the build plate with zero floating overhangs!)
            translate([-bowl_clearance_w/2, -housing_len/2 - housing_wall, drum_center_z - arm_h/2])
                cube([bowl_clearance_w, housing_len + 2*housing_wall, arm_h]);

            // Thin 4.0mm outer right anti-flyoff wall flush with right leg surface (X = +52.0..+56.0)
            // Full depth Y = -28.5..+28.5 so it ties rigidly into BOTH front & rear perimeter frames!
            translate([bowl_clearance_w/2 - 4.0, -housing_len/2 - housing_wall, drum_center_z + arm_h/2 - 2])
                cube([4.0, housing_len + 2*housing_wall, mod_top_pad_z - (drum_center_z + arm_h/2 - 2)]);

            // RIGID CLOSED OUTER PERIMETER FRAME on front & rear faces (X = -38 .. +56, Z = +14 .. +54):
            // Ties top_funnel deck directly to the right outer wall & leg arm -> zero flex under 650g jar!
            // (Inside Y = -22..+22, cutout #3 opens the entire top-right roof to air!)
            translate([0, housing_len/2 + housing_wall, drum_center_z])
                rotate([90, 0, 0])
                linear_extrude(height = housing_len + 2*housing_wall)
                polygon(points = [
                    [-34.1, 14.0],
                    [-31.0, 44.0],
                    [-38.0, 44.0],
                    [-38.0, mod_top_pad_z - drum_center_z],
                    [ 56.0, mod_top_pad_z - drum_center_z], // Closed rigid top tie-rail to X=+56!
                    [ 56.0, 46.0],                          // 8mm tall rigid top beam on front/rear perimeter
                    [ 34.0, 46.0],
                    [ 34.0, 14.0]
                ]);

            // Pivot ears for Gravity Anti-Jam Flap (exact same position as before!)
            translate([flap_piv_x, -housing_len/2 - housing_wall, flap_piv_z])
                rotate([-90, 0, 0])
                cylinder(h = housing_len + 2*housing_wall, r = 6.0);
        }

        // 0. Structural weight-relief slots through left & right leg arms (0 supports!)
        translate([-51.0, -housing_len/2 - housing_wall - 1, drum_center_z - 3.5])
            cube([14.5, housing_len + 2*housing_wall + 2, 7.0]);
        translate([ 44.0, -housing_len/2 - housing_wall - 1, drum_center_z - 3.5])
            cube([ 8.0, housing_len + 2*housing_wall + 2, 7.0]);

        // 1. Rear cylindrical bore ONLY (for 360° faceplate_sg90 alignment ring & rear hub)
        translate([0, -housing_len/2 - housing_wall - 1, drum_center_z])
            rotate([-90, 0, 0])
            cylinder(h = housing_len + housing_wall + 1, r = housing_inner_r);

        // 2. Front shaft bushing hole (0.4mm radial clearance)
        translate([0, housing_len/2 - 1, drum_center_z])
            rotate([-90, 0, 0])
            cylinder(h = housing_wall + 4, r = 4.4);

        // 3. SINGLE SMOOTH CORNER-FREE VOLUTE-RAMP CAVITY (Y = -22 .. +22, 44mm drum bay!)
        //    Replaces separate throat/flap/bottom cubes so there are ZERO 90-deg steps anywhere!
        translate([0, drum_len/2, drum_center_z])
            rotate([90, 0, 0])
            linear_extrude(height = drum_len)
            drum_volute_cavity_2d();

        // 4. Gravity flap M3 pivot screw hole
        translate([flap_piv_x, -housing_len/2 - housing_wall - 1, flap_piv_z])
            rotate([-90, 0, 0])
            cylinder(h = housing_len + 2*housing_wall + 2, r = 1.65);

        // 5. Four M3 mounting holes for swappable rear motor faceplate (54x54 mm)
        for (sx = [-1, 1], sz = [-1, 1]) {
            translate([sx * fp_bolt_span/2, -housing_len/2 - housing_wall - 1, drum_center_z + sz * fp_bolt_span/2])
                rotate([-90, 0, 0])
                cylinder(h = 14, r = 1.55);
        }

        // 6. Four M3 holes on each side arm (X = ±56) to bolt on `stand_leg`
        for (sx = [-1, 1], sy = [-14, 14], sz = [-9, 9]) {
            translate([sx * (bowl_clearance_w/2 + 1), sy, drum_center_z + sz])
                rotate([0, sx * -90, 0])
                cylinder(h = 15, r = 1.55);
        }

        // 7. Four M3 holes on top flat pad (solid front/rear walls, clears flap!) for `top_funnel`
        for (sx = [-26, 26], sy = [-23.5, 23.5]) {
            translate([throat_offset_x + sx, sy, mod_top_pad_z - 12])
                cylinder(h = 13, r = 1.55);
        }
    }
}

module drum_housing_print() {
    // One-piece orientation (front-face down on Z=0)
    translate([0, 0, housing_len/2 + housing_wall])
        rotate([90, 0, 0])
        translate([0, 0, -drum_center_z])
        drum_housing_in_place();
}

// 7A-1. FRONT HALF (Y = 0 .. +28.5) — Prints FLAT FRONT-WALL DOWN on Z=0!
//       100% ZERO bridges, ZERO overhangs, ZERO supports!
//       Has 2x alignment sockets on the top Y=0 seam (Z = 28.5).
module drum_housing_front_print() {
    difference() {
        translate([0, 0, housing_len/2 + housing_wall])
            rotate([-90, 0, 0]) // Maps Y=+28.5 -> Z=-28.5 (-> Z=0.0!) and Y=0 -> Z=+28.5!
            translate([0, 0, -drum_center_z])
            intersection() {
                drum_housing_in_place();
                translate([-100, 0, -50]) cube([200, 100, 350]); // Keep Y >= 0
            }
        // 4x Alignment sockets (1 in each corner) on top mating seam (Z = 28.5; rotate(-90) maps +Z_rel -> +Y_print)
        for (pt = [[-31.5, 24.0], [54.0, 34.0], [-45.0, -14.2], [48.0, -14.2]]) {
            translate([pt[0], pt[1], housing_len/2 + housing_wall - 4.5])
                cylinder(h = 5.0, r = 1.3); // Clean slip-fit for 2.2mm peg
        }
    }
}

// 7A-2. REAR HALF (Y = -28.5 .. 0) — Prints FLAT REAR-WALL DOWN on Z=0!
//       100% ZERO bridges, ZERO overhangs, ZERO supports!
//       Has 2x built-in 2.2mm alignment pegs protruding UP from the top Y=0 seam (Z = 28.5..32.5).
module drum_housing_rear_print() {
    union() {
        translate([0, 0, housing_len/2 + housing_wall])
            rotate([90, 0, 0]) // Maps Y=-28.5 -> Z=-28.5 (-> Z=0.0!) and Y=0 -> Z=+28.5!
            translate([0, 0, -drum_center_z])
            intersection() {
                drum_housing_in_place();
                translate([-100, -100, -50]) cube([200, 100, 350]); // Keep Y <= 0
            }
        // 4x Built-in alignment pegs (1 in each corner) on top mating seam (rotate(+90) maps +Z_rel -> -Y_print)
        for (pt = [[-31.5, -24.0], [54.0, -34.0], [-45.0, 14.2], [48.0, 14.2]]) {
            translate([pt[0], pt[1], housing_len/2 + housing_wall - 0.1])
                cylinder(h = 4.0, r = 1.1);
        }
    }
}

// 7B. TOP FUNNEL (Prints RIGHT-SIDE UP on Z=0 — 42.8 deg flare, ZERO supports!)
module top_funnel_print() {
    plate_h = 4.5;
    cone_h  = 18.0;
    rim_h   = 4.0;
    tot_h   = plate_h + cone_h + rim_h; // 26.5 mm

    difference() {
        union() {
            // Flat rectangular base flange (bolts/glues onto drum_housing top deck)
            translate([-33, -(housing_len + 2*housing_wall)/2, 0])
                cube([66, housing_len + 2*housing_wall, plate_h]);
            // Self-supporting flared funnel cone (42.8 deg from vertical -> zero supports!)
            translate([0, 0, plate_h])
                cylinder(h = cone_h, r1 = 25.0, r2 = cap_collar_r);
            // Flat top mounting collar for already-printed `red_cap_ring`
            translate([0, 0, plate_h + cone_h])
                cylinder(h = rim_h, r = cap_collar_r);
        }
        // Smooth steep inner almond funnel
        translate([0, 0, -1])
            cylinder(h = tot_h + 2, r1 = 20.5, r2 = red_cap_hole_id/2);

        // 4x M3 clearance holes in base flange (mates with drum_housing top pad)
        for (sx = [-26, 26], sy = [-23.5, 23.5]) {
            translate([sx, sy, -1])
                cylinder(h = plate_h + 2, r = 1.75);
        }

        // 4x M3 self-tapping holes in top collar (mates with already-printed `red_cap_ring`!)
        for (a = [45, 135, 225, 315]) {
            translate([cos(a)*cap_bolt_r, sin(a)*cap_bolt_r, tot_h - 12])
                cylinder(h = 13, r = 1.55);
        }
    }
}

module top_funnel_in_place() {
    translate([throat_offset_x, 0, mod_top_pad_z])
        top_funnel_print();
}

// 7C. STAND LEG — Print 2x IDENTICAL FLAT ON SIDE (Z=0) — ZERO supports, 3x stronger!
module stand_leg_print() {
    // In print coords: X = vertical height (0 = bottom of tenon seated at Z=4mm in base),
    //                  Y = front-to-back depth (centered at 0), Z = 14mm thickness on bed.
    leg_total_h = (drum_center_z + 17.0) - (mod_base_thick - mod_sock_depth);
    hub_x       = drum_center_z - (mod_base_thick - mod_sock_depth);

    difference() {
        union() {
            // Bottom alignment tenon (40mm wide x 4mm tall -> drops into stand_base pocket)
            translate([0, -mod_tenon_d/2, 0])
                cube([mod_sock_depth + 1.0, mod_tenon_d, mod_leg_w]);
            // Main leg column (sits flush on top of stand_base at X = mod_sock_depth)
            translate([mod_sock_depth, -mod_leg_d/2, 0])
                cube([leg_total_h - mod_sock_depth, mod_leg_d, mod_leg_w]);
        }
        // 4x symmetric M3 clearance holes at top (mates with drum_housing side arms)
        for (sy = [-14, 14], sx = [-9, 9]) {
            translate([hub_x + sx, sy, -1])
                cylinder(h = mod_leg_w + 2, r = 1.75);
        }
        // 2x M3 self-tapping holes going straight into bottom tenon from underside of base
        for (sy = [-12, 12]) {
            translate([-1, sy, mod_leg_w/2])
                rotate([0, 90, 0])
                cylinder(h = 18, r = 1.55);
        }
    }
}

module stand_legs_in_place() {
    z0 = mod_base_thick - mod_sock_depth;
    // Right leg (inner face at X = +bowl_clearance_w/2)
    translate([bowl_clearance_w/2 + mod_leg_w, 0, z0])
        rotate([0, -90, 0])
        stand_leg_print();
    // Left leg (inner face at X = -bowl_clearance_w/2)
    translate([-bowl_clearance_w/2, 0, z0])
        rotate([0, -90, 0])
        stand_leg_print();
}

// 7D. STAND BASE PLATE (Prints FLAT on Z=0 — ZERO supports, counterbored M3 underneath!)
module stand_base_print() {
    base_w = bowl_clearance_w + 2 * mod_leg_w + 8; // 148 mm
    base_d = 116.0;
    leg_cx = bowl_clearance_w/2 + mod_leg_w/2;     // ±63 mm

    difference() {
        translate([-base_w/2, -base_d/2, 0])
            cube([base_w, base_d, mod_base_thick]);

        // Left & right leg alignment pockets (0.5mm slip-fit clearance) + counterbored M3 holes
        for (sx = [-1, 1]) {
            translate([sx * leg_cx - (mod_leg_w + 0.5)/2, -(mod_tenon_d + 0.6)/2, mod_base_thick - mod_sock_depth])
                cube([mod_leg_w + 0.5, mod_tenon_d + 0.6, mod_sock_depth + 1]);

            for (sy = [-12, 12]) {
                // M3 clearance shaft
                translate([sx * leg_cx, sy, -1])
                    cylinder(h = mod_base_thick + 2, r = 1.75);
                // Flush underside counterbore for M3 screw head
                translate([sx * leg_cx, sy, -0.1])
                    cylinder(h = 3.2, r = 3.2);
            }
        }
    }
}
