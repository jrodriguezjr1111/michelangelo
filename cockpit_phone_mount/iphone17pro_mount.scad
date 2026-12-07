// ============================================================================
// COCKPIT PHONE MOUNT — iPhone 17 Pro, PORTRAIT, AMPS interface.  Instance: parameters only (geometry in cpm_lib.scad).
//
// Source of the body numbers: Apple Support "iPhone 17 Pro - Tech Specs" (support.apple.com/en-us/125090, read 2026-12-06):
//   width 71.9, height 150.0, depth 8.75 mm, 206 g; "size and weight vary by configuration and manufacturing process".
// Apple's spec page publishes NO button positions, corner radius or camera-plateau numbers.  Those below are EST (from the
// iPhone 16 Pro layout, +-3 mm) or FORUM (MacRumors user post quoting an accessory drawing, unverified) — the test-fit
// coupon (part = "coupon") exists to check every one of them on the real phone before the full print.
// The design holds a BARE phone (no case): repeatability is best phone-to-plastic.  A slim case = set the CASE_* adders.
// ============================================================================
CASE_W = 0; CASE_L = 0; CASE_T = 0;            // DSN: bare phone (set if the founder keeps a case on)
PH_W = 71.9 + CASE_W;                          // PUB
PH_L = 150.0 + CASE_L;                         // PUB
PH_T = 8.75 + CASE_T;                          // PUB (camera excluded)
PH_MASS = 206;                                 // PUB, g
PH_R = 10.5;                                   // EST plan-view corner radius
EDGE_R = 1.0;                                  // EST front/back edge round of the aluminium frame
CAM_ZONE = 56;                                 // EST plateau length from the top edge (full width)
CAM_PLATEAU = 2.55;                            // FORUM plateau above the back glass
CAM_LENS = 4.43;                               // FORUM lens rings above the back glass (2.55 + 1.88)
ACTION_FROM_TOP = [27, 37];                    // EST left edge
SIDEBTN_FROM_TOP = [37, 60];                   // EST right edge
CAMCTRL_FROM_TOP = [95, 113];                  // EST right edge (= 37..55 from the bottom)
GRILLE_HALF = 24;                              // EST bottom-edge speaker/mic/barometer holes stay within |x| <= 24

// ---- fit + clamp (HOUSE / DSN) ----
CLR_W = 0.25;          // DSN clearance per side, all round (bare aluminium frame)
RIB_PROUD = 0.40;      // DSN crush-rib height -> 0.15 mm interference per side
WALL = 2.4;            // DSN cup/hook wall = 6 x 0.4 nozzle lines
LIP_OV = 1.6;          // DSN lip overlap onto the front face (inside the ~2 mm black border)
LIP_T = 2.2;           // DSN lip thickness above the screen plane
LIP_Z0 = PH_T - 0.7;   // DSN start of the 45 deg undercut; with EDGE_R 1.0 the long edges clear by ~0.1 (echoed)
HOOK_SIDE = 11;        // DSN top hooks wrap the top 11 mm of each long edge
HOOK_TOP_WRAP = 13;    // DSN ... and 13 mm of the top edge from each side
CUP_SIDE_H = 22;       // DSN bottom cups wrap the bottom 22 mm of each long edge
CUP_WRAP = 9;          // DSN ... and 9 mm of the bottom edge from each side
TRAVEL = 6;            // DSN jaw retract for insertion
USB_GAP = 16;          // DSN

// ---- frame ----
FT = 10.5;             // DSN frame depth behind the back plane
JT = 5.5;              // DSN jaw floor thickness (houses the lock nuts)
RAIL_W = 6.0;          // DSN perimeter rail width
SP_W = 18;             // DSN spine width
MX_W = 8;              // DSN mid cross member width
PAD = 9; PAD_DROP = 0.5; PAD_X = 25; PAD_Y_LOW = 10;   // DSN 4 coplanar pads, 0.5 proud of the structure
END_T = 8; END_W = 18; // DSN push-screw block
LOCK_X = 22; LOCK_Y = 12; HEAD_CB = 0;                // DSN jaw lock bolts

// ---- interface ----
INTERFACE = "amps";    // amps (recommended) | ball | yoke
AMPS_X = 30; AMPS_Y = 38; AMPS_BOSS_D = 11;           // AMPS 30 x 38 (long side along the phone)
Y_AMPS = 57;           // DSN pattern centre, from the bottom edge (phone CG ~75)
BALL_D = 25.4; BALL_NECK = 8;                          // concept B
YOKE_D = 25.4;         // concept C, PLACEHOLDER tube diameter

// ---- sunshade ----
HOOD_H = 16;           // DSN visor height above the lips (0 = none)
HOOD_SIDE = 10;        // DSN cheeks taper to zero this far down the long edges

part = "plate";        // frame | jaw | plate | coupon | assembly | assembly_nophone
include <cpm_lib.scad>
