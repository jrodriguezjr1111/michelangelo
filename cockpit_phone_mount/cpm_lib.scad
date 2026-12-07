// ============================================================================
// COCKPIT PHONE MOUNT (cpm) — engine.  ALL geometry lives here; instance files set parameters only, then include this.
//
// Purpose: hold a phone RIGIDLY in one fixed orientation relative to the airframe for a whole flight, so the Canary app's
// motion-sensor attitude (auto-aligned from gravity at rest + the takeoff roll) never sees the phone move.
//
// Frame of reference (phone in PORTRAIT, looking at the screen):
//   z = 0 is the phone's BACK plane (glass), +z toward the pilot (screen at z = PH_T).
//   y = 0 is the phone's BOTTOM edge (USB-C), +y toward the top edge (camera plateau end).
//   x = 0 is the phone's centre line, +x to the right as the pilot sees the screen
//         (left edge, -x: Action + volume buttons;  right edge, +x: side button + Camera Control).
//   Everything structural sits BEHIND the back plane (z < 0) or OUTSIDE the phone outline; only the four corner
//   cups/hooks wrap round onto the front, by LIP_OV.
//
// How it holds the phone (no friction-only path, no rubber):
//   * Two fixed TOP HOOKS on the frame wrap the top corners (above every side button).
//   * A sliding JAW carries the two BOTTOM CUPS.  An M4 PUSH SCREW (along +y, in a captive nut) drives the jaw up and
//     clamps the phone lengthwise between cups and hooks; two M4 LOCK BOLTS (from the back, through y-slots, into nuts
//     captive in the jaw) then lock the jaw to the frame.
//   * Every cup/hook lip has a 45 deg undercut, so the lengthwise clamp also drives the phone BACK onto four coplanar
//     PADS (two on the jaw, two on the upper cross member).  Preloaded in all three axes; width located by crush ribs.
//   * Keying: the camera plateau only fits the open top end, so the phone cannot be seated upside-down or face-down.
//
// Print orientation (all parts): BACK FACE DOWN (z = -FT on the bed).  Layers lie parallel to the back plane, so the
//   bending of rails / spine / cross members under inertial load runs ALONG the filament, not across layer lines.  Lip
//   undercuts are 45 deg chamfers (self-supporting); no supports.
//
// Parameter classes (see instance):  PUB published by Apple · FORUM user-posted, unverified · EST estimate ±3 mm ·
//   DSN design choice · HOUSE michelangelo house tolerance.
// ============================================================================

$fn = $preview ? 40 : 72;
EPS = 0.01;

// ---------------- house tolerances ----------------
M4_CLR = 4.4;         // HOUSE
M4_NUT_AF = 7.0;      // M4 hex nut across flats
M4_NUT_T = 3.2;       // nut_t
M4_HEAD_D = 7.0;      // M4 SHCS head
NUT_POCKET_AF = M4_NUT_AF + 0.3;
NUT_POCKET_T = M4_NUT_T + 0.3;
NUT_MARGIN_MIN = 1.5; // HOUSE: >= 1.5 mm of material behind a nut pocket

// ---------------- derived envelope ----------------
CW = WALL;                                  // cup / hook wall
OUT = CLR_W + CW;                           // outline offset of the outer wall
X_OUT = PH_W / 2 + OUT;                     // outer face of the walls / rails
CLR_TOP = CLR_W;                            // same clearance all round; the jaw takes up the length
Y_TOP_OUT = PH_L + CLR_W + RAIL_W;          // outer face of the top tie
RAIL_Y0 = CUP_SIDE_H + 2 * CLR_W + 1.5;     // rails start above the jaw cups (clamped jaw sits 2*CLR_W up)
LIP_TOP = PH_T + LIP_T;                     // front face of the lips
Y_UX = PH_L - CAM_ZONE - 6;                 // upper cross member centre (just below the camera plateau)
UX_W = 10;                                  // upper cross member width (y)
Y_JAW0 = -CLR_TOP - CW;                     // jaw bottom face, clamped position
Y_END1 = Y_JAW0 - TRAVEL;                   // push-screw block inner face (jaw fully retracted touches it)
Y_END0 = Y_END1 - END_T;                    // push-screw block outer face
Y_PLATE1 = CUP_SIDE_H + 6;                  // frame base plate top edge (jaw bed)
SCREW_Z = -JT / 2;                          // push-screw axis height

// ---------------- design checks ----------------
// (1) side-button clearance: top hooks and bottom cups must stop short of every button (EST positions, +-3)
assert(HOOK_SIDE <= ACTION_FROM_TOP[0] - 3, "top hook side return would cover the Action button");
assert(HOOK_SIDE <= SIDEBTN_FROM_TOP[0] - 3, "top hook side return would cover the side button");
assert(CUP_SIDE_H <= PH_L - CAMCTRL_FROM_TOP[1] - 3, "bottom cup side wall would cover Camera Control");
// (2) bottom-edge openings: cups must not reach the speaker / mic / barometer grille (EST), USB-C stays open
assert(PH_W / 2 - CUP_WRAP >= GRILLE_HALF + 1, "bottom cup would cover the speaker/mic/barometer grille");
// (3) camera plateau: nothing inside the outline behind the plateau zone except the open top end
assert(Y_UX + UX_W / 2 <= PH_L - CAM_ZONE - 0.5, "upper cross member would sit under the camera plateau");
// (4) lip undercut vs the phone's front edge round: predicted gap on the WIDTH sides (not clamped) must be >= 0
SIDE_GAP = (LIP_Z0 + PH_W / 2 + CLR_W - (PH_W / 2 - EDGE_R) - (PH_T - EDGE_R)) / sqrt(2) - EDGE_R;
assert(SIDE_GAP >= 0, "lip undercut would bind the phone's long edges before it seats on the pads");
// (5) insertion: with the jaw retracted the phone must lie flat between the top and bottom lips
assert(TRAVEL >= 2 * LIP_OV + CLR_TOP + 1.5, "jaw travel too short to drop the phone in past the lips");
// (6) nut pockets keep >= 1.5 mm behind them
AMPS_NUT_BACK = FT - PAD_DROP - NUT_POCKET_T;
assert(AMPS_NUT_BACK >= NUT_MARGIN_MIN, "AMPS nut pocket leaves < 1.5 mm behind the nut");
JAW_NUT_ROOF = JT - NUT_POCKET_T - PAD_DROP;
assert(JAW_NUT_ROOF >= NUT_MARGIN_MIN, "jaw lock-nut pocket leaves < 1.5 mm under the pads");
// (7) AMPS pattern fits between the base plate and the upper cross member
assert(Y_AMPS - AMPS_Y / 2 - 6 >= Y_PLATE1 - 6 && Y_AMPS + AMPS_Y / 2 + 6 <= Y_UX + UX_W / 2,
       "AMPS bosses do not fit on the spine between the cross members");

// ---------------- first-mode estimate (Euler-Bernoulli, printed ASA; RAM/base hardware NOT included) ----------------
E_PRINT = 1.8e9;                                   // Pa, printed ASA, ~85 % of bulk (est)
M_PHONE = PH_MASS / 1000;
// Preloaded case: phone clamped on the pad lines; dominant compliance = spine root between AMPS box and jaw bed.
I_SPINE = SP_W * pow(FT, 3) / 12 * 1e-12;          // m^4
L_ROOT = (Y_AMPS - AMPS_Y / 2 - 6 - Y_PLATE1 + 6) / 1000 + 0.004;
K_ROOT = 3 * E_PRINT * I_SPINE / pow(L_ROOT, 3) + 3 * E_PRINT * (2 * RAIL_W * pow(FT, 3) / 12 * 1e-12) / pow((Y_AMPS - Y_PLATE1) / 1000, 3);
F_PRELOAD = sqrt(K_ROOT / (M_PHONE + 0.045)) / (2 * PI);
// Lower bound: preload LOST at the top end; the phone top is held only by the rails as cantilevers from the upper cross member.
I_RAILS = 2 * RAIL_W * pow(FT, 3) / 12 * 1e-12;
L_TOP = (PH_L - Y_UX) / 1000;
K_TOP = 3 * E_PRINT * I_RAILS / pow(L_TOP, 3);
J_BOT = M_PHONE * pow(PH_L / 1000, 2) / 3;         // phone rocking about its bottom edge
F_NOPRELOAD = sqrt(K_TOP * pow(PH_L / 1000, 2) / J_BOT) / (2 * PI);

echo(str("CPM DIMS: frame ", 2 * X_OUT, " x ", Y_TOP_OUT - Y_END0, " x depth ", FT, " behind the back; lips to z ", LIP_TOP,
         "; phone ", PH_W, " x ", PH_L, " x ", PH_T, " (+", CLR_W, "/side, crush ribs ", RIB_PROUD, ")"));
echo(str("CPM CHECKS: side-edge gap under lips ", SIDE_GAP, " mm; jaw travel ", TRAVEL, " mm; AMPS nut back ", AMPS_NUT_BACK,
         " mm; jaw nut roof ", JAW_NUT_ROOF, " mm"));
echo(str("CPM MODE EST: preloaded ~", round(F_PRELOAD), " Hz (printed part only); preload-lost lower bound ~", round(F_NOPRELOAD),
         " Hz; engine band 40-90 Hz"));
assert(F_PRELOAD > 250, "preloaded first mode estimate below 250 Hz: stiffen the spine root");

// ============================================================================
// 2D outline of the phone (plan view), offset by o
// ============================================================================
module outline(o = 0) {
    translate([-PH_W / 2, 0]) offset(r = o) offset(r = PH_R) offset(delta = -PH_R) square([PH_W, PH_L]);
}

// The volume a lip must not enter: the phone body + its front window, with the 45 deg undercut between.
module phone_cavity() {
    // body (straight sides) from far behind up to the start of the undercut
    translate([0, 0, -FT - 5]) linear_extrude(LIP_Z0 + FT + 5) outline(CLR_W);
    // 45 deg undercut: from the clearance outline at LIP_Z0 to the window outline (CLR_W + LIP_OV higher)
    hull() {
        translate([0, 0, LIP_Z0 - EPS]) linear_extrude(EPS) outline(CLR_W);
        translate([0, 0, LIP_Z0 + CLR_W + LIP_OV]) linear_extrude(EPS) outline(-LIP_OV);
    }
    // screen window
    translate([0, 0, LIP_Z0]) linear_extrude(LIP_TOP - LIP_Z0 + 5) outline(-LIP_OV);
}

// wall + lip shell (whole outline), later intersected with a corner zone
module shell(z0) {
    difference() {
        translate([0, 0, z0]) linear_extrude(LIP_TOP - z0) outline(OUT);
        phone_cavity();
    }
}

// crush ribs on the inside of a long-edge wall, between z 1 and LIP_Z0 - 1
module crush_rib(xs, y0, y1) {
    yc = (y0 + y1) / 2;
    translate([xs * (PH_W / 2 + CLR_W), yc, 1]) linear_extrude(LIP_Z0 - 2)
        scale([1, 1]) circle(r = CLR_W + RIB_PROUD - CLR_W, $fn = 16);
}
module crush_ribs_at(y0, y1) {
    for (xs = [-1, 1]) intersection() {
        crush_rib(xs, y0, y1);
        translate([0, 0, -FT]) linear_extrude(LIP_TOP + FT) outline(CLR_W);   // keep the rib inside the wall line
    }
}

// ============================================================================
// TOP HOOKS (fixed on the frame)
// ============================================================================
module top_hook_zone() {
    for (xs = [-1, 1])
        translate([xs > 0 ? PH_W / 2 - HOOK_TOP_WRAP : -X_OUT - 1, PH_L - HOOK_SIDE, -FT - 1])
            cube([HOOK_TOP_WRAP + OUT + 1, HOOK_SIDE + OUT + 2, LIP_TOP + FT + 2]);
}
module top_hooks() {
    intersection() { shell(-FT); top_hook_zone(); }
    for (xs = [-1, 1]) intersection() {
        translate([xs * (PH_W / 2 + CLR_W), PH_L - HOOK_SIDE / 2, 1]) cylinder(r = RIB_PROUD, h = LIP_Z0 - 2, $fn = 16);
        translate([0, 0, -FT]) linear_extrude(LIP_TOP + FT) outline(CLR_W);
    }
}

// ============================================================================
// PERIMETER: rails + rounded top corners + top tie, all OUTSIDE the phone outline (nothing crosses behind the camera).
// With a hood, the straight part of the top wall rises to the visor so the visor is never an unsupported overhang.
// ============================================================================
module ring2d() { difference() { outline(CLR_W + RAIL_W); outline(CLR_W); } }
module perimeter() {
    translate([0, 0, -FT]) linear_extrude(FT) intersection() {
        ring2d();
        translate([-X_OUT - RAIL_W, RAIL_Y0]) square([2 * (X_OUT + RAIL_W), PH_L]);
    }
}
module hood() {
    if (HOOD_H > 0) {
        // top wall (straight part of the top edge), full depth up to the visor top
        intersection() {
            translate([0, 0, -EPS]) linear_extrude(LIP_TOP + HOOD_H) difference() { outline(OUT); outline(CLR_W); }
            translate([-(PH_W / 2 - PH_R) - EPS, PH_L, -1]) cube([PH_W - 2 * PH_R + 2 * EPS, 10, LIP_TOP + HOOD_H + 2]);
        }
        // visor + cheeks above the lips, following the outline round the top corners, tapering to zero at HOOD_SIDE
        intersection() {
            translate([0, 0, LIP_TOP - EPS]) linear_extrude(HOOD_H) difference() { outline(OUT); outline(CLR_W); }
            translate([-50, 0, 0]) rotate([90, 0, 90]) linear_extrude(100)
                polygon([[PH_L - HOOD_SIDE, LIP_TOP - 1], [PH_L + 10, LIP_TOP - 1], [PH_L + 10, LIP_TOP + HOOD_H],
                         [PH_L, LIP_TOP + HOOD_H]]);
        }
    }
}

module pad(x, y) { translate([x - PAD / 2, y - PAD / 2, -PAD_DROP - EPS]) cube([PAD, PAD, PAD_DROP + EPS]); }

module upper_cross() {
    translate([-X_OUT, Y_UX - UX_W / 2, -FT]) cube([2 * X_OUT, UX_W, FT - PAD_DROP]);
    for (xs = [-1, 1]) pad(xs * PAD_X, Y_UX);
}
module mid_cross() {
    translate([-X_OUT, Y_AMPS - MX_W / 2, -FT]) cube([2 * X_OUT, MX_W, FT - PAD_DROP]);
}
module spine() {
    translate([-SP_W / 2, Y_PLATE1 - 6, -FT]) cube([SP_W, Y_UX - Y_PLATE1 + 6, FT - PAD_DROP]);
}

// jaw bed: the plate the jaw slides on, under the bottom of the phone; with the lock-bolt slots and a vent window
module base_plate() {
    difference() {
        translate([-X_OUT, Y_END0, -FT]) cube([2 * X_OUT, Y_PLATE1 - Y_END0, FT - JT]);
        for (xs = [-1, 1]) hull() for (dy = [-TRAVEL, 2 * CLR_W + 1])      // lock-bolt slots (bolt from the back)
            translate([xs * LOCK_X, LOCK_Y + dy, -FT - 1]) cylinder(d = M4_CLR, h = FT);
        for (xs = [-1, 1]) hull() for (dy = [-TRAVEL, 2 * CLR_W + 1])      // counterbore for the bolt heads (flush back face)
            translate([xs * LOCK_X, LOCK_Y + dy, -FT - 1]) cylinder(d = M4_HEAD_D + 0.8, h = 1 + HEAD_CB);
    }
    // rail feet: tie the base plate to the rails at full depth
    for (xs = [-1, 1]) {
        x0 = xs > 0 ? PH_W / 2 + CLR_W : -(PH_W / 2 + CLR_W) - RAIL_W;
        translate([x0, RAIL_Y0, -FT]) cube([RAIL_W, Y_PLATE1 - RAIL_Y0, FT]);
    }
}

// push-screw block at the bottom end: M4 along +y in a captive nut (slot opens to the front, z = 0 side)
module end_block() {
    difference() {
        translate([-END_W / 2, Y_END0, -FT]) cube([END_W, END_T, FT - PAD_DROP]);
        translate([0, Y_END0 - 1, SCREW_Z]) rotate([-90, 0, 0]) cylinder(d = M4_CLR, h = END_T + 2);
        translate([0, Y_END0 + END_T / 2, SCREW_Z]) rotate([90, 0, 0])
            translate([0, 0, -NUT_POCKET_T / 2]) linear_extrude(NUT_POCKET_T)
                hull() { rotate(30) circle(d = NUT_POCKET_AF / cos(30), $fn = 6);
                         translate([0, 20]) rotate(30) circle(d = NUT_POCKET_AF / cos(30), $fn = 6); }
    }
}

// ---- aircraft interfaces (behind the spine) ----
module amps_bosses() {
    for (xs = [-1, 1], ys = [-1, 1]) translate([xs * AMPS_X / 2, Y_AMPS + ys * AMPS_Y / 2, -FT])
        cylinder(d = AMPS_BOSS_D, h = FT - PAD_DROP);
    // box web joining the four bosses
    translate([0, Y_AMPS, -FT]) linear_extrude(FT - PAD_DROP) difference() {
        square([AMPS_X + 6, AMPS_Y + 6], center = true);
        square([AMPS_X - 6, AMPS_Y - 6], center = true);
    }
}
module amps_holes() {
    for (xs = [-1, 1], ys = [-1, 1]) translate([xs * AMPS_X / 2, Y_AMPS + ys * AMPS_Y / 2, 0]) {
        translate([0, 0, -FT - 1]) cylinder(d = M4_CLR, h = FT + 2);
        // nut pocket opens to the FRONT (z = -PAD_DROP), loaded before the phone goes in
        translate([0, 0, -PAD_DROP - NUT_POCKET_T]) rotate(30) cylinder(d = NUT_POCKET_AF / cos(30), h = NUT_POCKET_T + 1, $fn = 6);
    }
}

// concept B: 1 in (B-size) ball on a short neck — printed, NOT recommended (see README)
module ball_interface() {
    translate([0, Y_AMPS, -FT]) {
        mirror([0, 0, 1]) cylinder(d1 = 22, d2 = 14, h = BALL_NECK);
        translate([0, 0, -BALL_NECK - BALL_D / 2 + 2]) sphere(d = BALL_D);
    }
}
// concept C: split yoke clamp, tube axis along x — NOT recommended (moves with aileron + elevator input)
module yoke_interface() {
    translate([0, Y_AMPS, -FT]) difference() {
        translate([-20, -YOKE_D / 2 - 8, -YOKE_D / 2 - 6]) cube([40, YOKE_D + 16, YOKE_D / 2 + 6]);
        translate([-25, 0, -YOKE_D / 2 - 2]) rotate([0, 90, 0]) cylinder(d = YOKE_D, h = 50);
        for (ys = [-1, 1]) translate([0, ys * (YOKE_D / 2 + 4), -YOKE_D - 10]) cylinder(d = M4_CLR, h = 40);
    }
    translate([0, Y_AMPS, -FT - YOKE_D - 6]) %difference() {      // lower clamp half (ghost)
        translate([-20, -YOKE_D / 2 - 8, 0]) cube([40, YOKE_D + 16, YOKE_D / 2 + 2]);
        translate([-25, 0, YOKE_D / 2 + 4]) rotate([0, 90, 0]) cylinder(d = YOKE_D, h = 50);
    }
}

module frame() {
    difference() {
        union() {
            top_hooks();
            hood();
            perimeter();
            upper_cross();
            mid_cross();
            spine();
            base_plate();
            end_block();
            if (INTERFACE == "amps") amps_bosses();
        }
        if (INTERFACE == "amps") amps_holes();
        // vent windows in the spine between bosses (keeps the back open over the MagSafe/logo area)
        if (INTERFACE == "amps") translate([0, Y_AMPS, -FT - 1]) cube([SP_W - 6, AMPS_Y - 14, 3 * FT], center = true);
    }
    if (INTERFACE == "ball") ball_interface();
    if (INTERFACE == "yoke") yoke_interface();
}

// ============================================================================
// JAW (bottom cups + floor bar, slides on the base plate)
// ============================================================================
module bottom_cup_zone() {
    for (xs = [-1, 1])
        translate([xs > 0 ? PH_W / 2 - CUP_WRAP : -X_OUT - 1, Y_JAW0 - 1, -JT - 1])
            cube([CUP_WRAP + OUT + 1, CUP_SIDE_H - Y_JAW0 + 1, LIP_TOP + JT + 2]);
}
module jaw(dy = 0) {
    translate([0, dy, 0]) difference() {
        union() {
            intersection() { shell(-JT); bottom_cup_zone(); }
            // floor bar under the bottom of the phone (top at -PAD_DROP) + its two pads
            translate([-X_OUT, Y_JAW0, -JT]) cube([2 * X_OUT, CUP_SIDE_H - Y_JAW0, JT - PAD_DROP]);
            for (xs = [-1, 1]) pad(xs * PAD_X, PAD_Y_LOW);
            // crush ribs in the cups
            for (xs = [-1, 1]) intersection() {
                translate([xs * (PH_W / 2 + CLR_W), CUP_SIDE_H / 2, 1]) cylinder(r = RIB_PROUD, h = LIP_Z0 - 2, $fn = 16);
                translate([0, 0, -FT]) linear_extrude(LIP_TOP + FT) outline(CLR_W);
            }
        }
        // lock nuts captive in the jaw floor (pocket opens to the jaw's underside, against the base plate)
        for (xs = [-1, 1]) translate([xs * LOCK_X, LOCK_Y, -JT - 1]) {
            cylinder(d = M4_CLR, h = JT + 2);
            rotate(30) cylinder(d = NUT_POCKET_AF / cos(30), h = NUT_POCKET_T + 1, $fn = 6);
        }
        // USB-C / cable relief: the floor bar's bottom face is notched at the centre (plug body is in front of z = 0)
        translate([-USB_GAP / 2, Y_JAW0 - 1, -PAD_DROP - 1]) cube([USB_GAP, 4, 2]);
        // vent window in the floor bar between the pads
        translate([-(PAD_X - PAD / 2 - 4), 3, -JT - 1]) cube([2 * (PAD_X - PAD / 2 - 4), CUP_SIDE_H - 8, JT + 2]);
    }
}

// ============================================================================
// TEST-FIT COUPON: thin (2 mm behind the back plane) slices of the two ends, printed side by side.
//   top piece    = both top hooks + the top tie that joins them     -> width, top corner radius, lip overlap, plateau
//                  clearance, Action / side-button clearance (top 11 mm of the long edges)
//   bottom piece = the jaw's two cups + floor bar                    -> width, bottom corners, lip overlap, Camera Control
//                  clearance (bottom 22 mm), speaker / mic / barometer grille and USB-C left open
// Each piece snaps over its end of the bare phone by itself.  Same cavity code as the real part.
// ============================================================================
CZ = -2.0;
module coupon_top() {
    intersection() {
        union() { top_hooks(); perimeter(); }
        translate([-100, PH_L - HOOK_SIDE - 3, CZ]) cube([200, 100, 50]);
    }
}
module coupon_bottom() {
    intersection() { jaw(0); translate([-100, -100, CZ]) cube([200, 100 + CUP_SIDE_H + 1, 50]); }
}
module coupon() {
    translate([0, -(PH_L - HOOK_SIDE - 3), 0]) coupon_top();
    translate([0, HOOK_SIDE + OUT + RAIL_W + 10, 0]) coupon_bottom();
}

// ============================================================================
// Ghost phone (iPhone 17 Pro, plateau EST) for renders
// ============================================================================
module ghost_phone() {
    color([0.12, 0.12, 0.14, 0.55]) {
        translate([0, 0, EDGE_R]) linear_extrude(PH_T - 2 * EDGE_R) outline(0);
        hull() { translate([0, 0, 0]) linear_extrude(EDGE_R) outline(-EDGE_R); translate([0, 0, EDGE_R]) linear_extrude(EPS) outline(0); }
        hull() { translate([0, 0, PH_T - EDGE_R]) linear_extrude(EPS) outline(0); translate([0, 0, PH_T - EDGE_R]) linear_extrude(EDGE_R) outline(-EDGE_R); }
        // camera plateau (EST footprint) + three lenses (FORUM height)
        intersection() {
            translate([0, 0, -CAM_PLATEAU]) linear_extrude(CAM_PLATEAU) outline(-0.3);
            translate([-50, PH_L - CAM_ZONE, -10]) cube([100, CAM_ZONE + 1, 10]);
        }
        // lenses sit on the LEFT seen from the back = +x in this (front-view) frame
        for (p = [[22, PH_L - 13], [22, PH_L - 33], [6, PH_L - 23]])
            translate([p[0], p[1], -CAM_LENS]) cylinder(d = 15, h = CAM_LENS - CAM_PLATEAU + 0.1);
    }
    color([0.2, 0.5, 0.9, 0.35]) translate([0, 0, PH_T]) linear_extrude(0.05) outline(-1.2);   // screen
}

// ============================================================================
// part selector
// ============================================================================
module print_plate() {      // back face down, everything on the bed at z = 0
    translate([0, 0, FT]) frame();
    translate([2 * X_OUT + 8, 0, JT]) jaw(0);
}
module assembly(show_phone = true) {
    color([0.20, 0.21, 0.23]) frame();
    color([0.96, 0.78, 0.10]) jaw(0);
    if (show_phone) ghost_phone();
}

if (part == "frame") translate([0, 0, FT]) frame();
else if (part == "jaw") translate([0, 0, JT]) jaw(0);
else if (part == "plate") print_plate();
else if (part == "coupon") translate([0, 0, -CZ]) coupon();
else if (part == "assembly") assembly(true);
else if (part == "assembly_nophone") assembly(false);
