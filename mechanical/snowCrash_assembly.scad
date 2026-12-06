// snowCrash full assembly (visual check of how the boards, display, knob and case fit together).
// Uses the case coordinates of snowCrash_case.scad:
//   X = board_x - 100, Y = 145 - board_y (0 = front edge), Z = 0 at the TOP of the carrier PCB.
// Blocks are simplified envelopes taken from the KiCad layouts (2026-12-03, battery sled added 2026-12-04), not exact 3D models.
// Preview with F5. Set the switches below to hide parts.
use <snowCrash_case.scad>

show_case   = true;     // translucent case (base + lid)
show_ups    = false;    // battery compartment, pack and sled board under the case (2026-12-04). Removed from the build 2026-12-05;
                        // true only works with STLs exported with battery = true in snowCrash_case.scad
explode     = 0;        // > 0 lifts the UI board / OLED / lid apart (mm per level)
show_labels = true;

module board(pts, z0, t, c) { color(c) translate([0, 0, z0]) linear_extrude(t) polygon(pts); }
module blk(x0, x1, y0, y1, z0, z1, c) { color(c) translate([x0, y0, z0]) cube([x1 - x0, y1 - y0, z1 - z0]); }
module label(t, p, s = 2.2) { if (show_labels) color("black") translate(p) rotate([60, 0, 0]) linear_extrude(0.2) text(t, size = s, halign = "center"); }

E = explode;

// ---- 1. Carrier (main board, 4 layers, 80 x 45) -----------------------------------------
board([[-6.6,0],[80,0],[80,23.6],[82.6,23.6],[82.6,34.6],[80,34.6],[80,45],[62.1,45],[62.1,48.4],[46.9,48.4],[46.9,45],[35.5,45],[35.5,48.4],[20,48.4],[20,45],[-6.6,45],[-8.6,43],[-8.6,2]], -1.6, 1.6, "darkgreen");   // tab under J9 (2026-12-04), left tab for the vertical J5 (2026-12-05 night)
blk(-6.7, -3.1, 2.3, 42.7, 0, 9.0, "dimgray");          // J5 vertical SATA receptacle (Lian Xin XUTS-2218-0127), body 40.43 x 3.6 x 9.0: the drive plugs in from the TOP
for (y = [0.7, 42.2]) blk(-7.35, -2.45, y, y + 1.6, 0, 2.75, "dimgray");   // its end blocks (4.9 wide)
blk(47.6, 61.4, 34.9, 48.4, 0, 7.9, "silver");          // J7 USB-A 3.0 (back): on a tab, mouth flush with the wall face (2026-12-04)
blk(21.7, 33.7, 36.2, 47.6, 0, 1.45, "silver");         // J9 microSD shell (moved 3.4 mm back, 2026-12-04)
blk(22.9, 33.9, 47.6, 51.6, 0.35, 1.05, [0.15,0.15,0.15]);   // inserted microSD card, 3.2 mm proud of the wall
blk(73.4, 82.8, 24.6, 33.6, 0, 3.2, "silver");          // J1 USB-C power in: on a tab, mouth 0.2 mm inside the wall face (2026-12-04)
blk(23.4, 36.6, 1.6, 5.9, 0, 3.0, "black");             // J10 Minitek127 receptacle (UI link)
blk(36, 50, 10, 24, -2.5, -1.6, "black");               // U3 USB hub (bottom) - approximate
blk(30, 40, 30, 40, 0, 0.9, "black");                   // U6 SD reader - approximate
for (p = [[14.7, 5.03], [45.1, 5.03], [68.0, 15.0]])   // M2 x 6 mm SMT standoffs H5/H6/H7
  color("gold") translate([p[0], p[1], 0]) cylinder(d = 3.5, h = 6, $fn = 24);
label("carrier", [40, -4, -1]);

// ---- 2. Radxa Zero 3W, 10 mm below the carrier ------------------------------------------
board([[0.5,0.1],[65.5,0.1],[65.5,30.1],[0.5,30.1]], -13.2, 1.6, "royalblue");
blk(1, 6, 9, 17, -15.0, -13.2, "silver");               // its microSD (left short edge, underside)
for (h = [[3.55, 3.6], [3.6, 26.45], [61.4, 3.6], [61.4, 26.5]])
  color("gold") translate([h[0], h[1], -11.6]) cylinder(d = 4.5, h = 10, $fn = 24);
label("Radxa Zero 3W", [33, -4, -13]);

// ---- 3. UI daughterboard (2 layers), 6 mm above the carrier --------------------------------
translate([0, 0, E]) {
  board([[12.4,29.5],[62.5,29.5],[62.5,44.5],[80.5,44.5],[80.5,0],[12.4,0]], 6.0, 1.6, "seagreen");
  blk(23.4, 36.6, 1.6, 5.9, 3.0, 6.0, "black");          // J1 Minitek127 header (underside) into J10
  blk(75.1, 79.98, 1.5, 17.5, 3.1, 6.0, "white");        // J3 JST-SH 14 (underside, opens to the right)
  for (i = [0:6]) color("gold") translate([73.5, 29.12 - i * 2.54, 7.6]) cylinder(d = 0.64, h = 5, $fn = 8);   // J2 OLED header
  for (i = [0:8]) blk(50.7 + i * 1.5, 51.3 + i * 1.5, 9.9, 11.1, 7.6, 7.95, "tan");   // pull-ups / debounce
  label("UI board", [40, 20, 8]);
}

// ---- 4. 2.42" SSD1309 OLED module on 5 mm standoffs ------------------------------------
translate([0, 0, 2 * E]) {
  board([[4,0],[76,0],[76,43],[4,43]], 12.6, 1.2, "midnightblue");
  blk(8, 72, 1.5, 41.5, 13.8, 16.4, [0.08, 0.08, 0.08]);           // glass + frame
  blk(11.25, 68.75, 4.1, 33.5, 16.4, 16.45, [0.15, 0.55, 1.0]);    // visible area
  color("gold") translate([74, 41, 7.6]) cylinder(d = 4, h = 5, $fn = 24);   // M2.5 standoff (the only one; header + lid pads hold the rest)
  label("2.42in OLED", [40, 20, 17]);
}

// ---- 5. Knob board, vertical in the right-hand pod ------------------------------------
// back face X 84.5, front X 86.1; local (u, v) -> (Y = u, Z = 11 - v)   (moved out 3.3 mm on 2026-12-04 for the J3 plug)
blk(84.5, 86.1, 0, 20, -18.5, 11, "seagreen");
blk(86.1, 90.6, 4.0, 16.0, -9.5, 2.5, "dimgray");                  // Alps EC11E body (12 x 12 mm, 4.5 mm tall, from the Alps STEP)
color("silver") translate([90.6, 10, -3.5]) rotate([0, 90, 0]) cylinder(d = 7, h = 5, $fn = 32);       // M7 bushing (5 mm, EC11N1524402) through the wall
color("silver") translate([90.6, 10, -3.5]) rotate([0, 90, 0]) cylinder(d = 6, h = 8, $fn = 32);      // shaft cut to 8 mm (supplied 15 mm D shaft) for the half-length knob, 2026-12-06
color("dimgray") translate([91.6, 10, -3.5]) rotate([0, 90, 0]) cylinder(d = 11, h = 2, $fn = 6);    // M7 nut in the knob recess (wall thinned to 1 mm)
color(three_c && cv != 1 ? acc2_c : acc_c) translate([92.2, 10, -3.5]) rotate([0, 90, 0]) knob();   // Prow: amber knob   // printed knob, accent colour (snowCrash_knob.stl), 15 mm dia, covers nut + bushing
for (u = [6, 10, 14]) color(u == 6 ? "lime" : (u == 10 ? "yellow" : "darkorange"))   // LED1 status green, LED2 SATA yellow, LED3 SD orange (as the knob BOM)
  translate([86.1, u, 8.0]) rotate([0, 90, 0]) cylinder(d = 3, h = 6.7, $fn = 20);                  // 3 mm LEDs, lenses in the wall holes
blk(81.55, 84.5, 1.9, 18.1, -16.0, -12.8, "white");                // J1 JST-SH 14 on the back face, opening up
blk(81.85, 84.2, 2.0, 18.0, -12.8, -10.8, "ivory");                // SHR-14V-S plug in J1 (2.0 mm out of the header)
blk(79.98, 81.98, 2.0, 18.0, 3.25, 5.75, "ivory");                 // SHR-14V-S plug in UI J3 (2.0 mm out of the header)
// ---- 6. 14-way JST-SH cable: UI J3 -> down the 4.5 mm gap -> knob J1 (UI pin n <-> knob pin 15-n) --
color("khaki") {
  translate([81.98, 3, 4.1]) cube([1.2, 14, 0.8]);                 // out of the J3 plug
  translate([82.8, 3, -10.8]) cube([0.8, 14, 15.7]);               // vertical run beside the carrier edge
}
label("knob board", [86, -4, 12]);

// ---- 7. Battery input on the carrier: J11 (JST PH 6, vertical, underside) -----------------
blk(71.9, 77.2, 0.9, 17.1, -7.1, -1.6, "white");                   // J11 housing (board (176.3, 136.0), rot 270)
blk(72.3, 76.8, 3.0, 15.0, -11.0, -7.1, "ivory");                  // PHR-6 plug, inserted from below
label("J11 battery", [66, -4, -7]);

// ---- 8. Battery compartment under the case floor (optional) -------------------------------
// sled board frame: case Y = board_x - 100.65, case Z = -21.3 - (board_y - 100); back face X 83.3, parts face +X
if (show_ups) {
  translate([0, 0, -E]) {
    blk(0, 74, 1, 45, -43.4, -21.2, "steelblue");                  // 1S2P 21700 pack, max 74 x 44 x 22.3 (with protection board)
    blk(83.3, 84.9, -0.65, 45.35, -42.3, -21.3, "darkgreen");      // sled board 46 x 21
    blk(84.9, 87.3, 34.2, 40.0, -27.0, -24.0, "silver");           // SW1 output switch (board 136.6, 104.9)
    blk(84.9, 88.3, 0.4, 9.4, -39.0, -32.3, "silver");             // J1 USB-C charge port (front wall)
    blk(84.9, 86.9, 18.0, 25.0, -35.0, -30.6, "black");            // U1 charger + L1 (approximate)
    blk(84.9, 87.6, 36.0, 41.6, -38.0, -32.6, "black");            // U2 boost + L2 (approximate)
    color("red")   translate([74, 41, -32]) rotate([0, 90, 0]) cylinder(d = 1.6, h = 9.3, $fn = 12);   // pack leads to J2 pads
    color("black") translate([74, 43, -32]) rotate([0, 90, 0]) cylinder(d = 1.6, h = 9.3, $fn = 12);
    color("khaki") {                                               // 6-wire sled cable: pads J3 -> up through the floor -> J11
      blk(81.0, 83.3, 3.4, 13.4, -24.2, -23.4, "khaki");
      blk(78.9, 81.0, 3.4, 13.4, -24.2, -23.4, "khaki");
      blk(78.9, 80.4, 3.4, 13.4, -24.2, -18.5, "khaki");
      blk(74.0, 80.4, 6.0, 12.0, -18.5, -17.7, "khaki");
      blk(74.0, 75.0, 6.0, 12.0, -17.7, -11.0, "khaki");
    }
    label("battery pack", [37, -4, -33]);
    label("sled", [84, -4, -30]);
  }
}

// ---- 8b. Optional 2.5" drive plugged into J5 (fit check) ------------------------------------
// The drive stands upright in the top-left slot: bottom (PCB) face at X -7.33, 69.85 wide (Y -7.6 .. 62.2, connector 4.8 mm
// off the drive centreline), 100.2 tall. Its end face is at Z 4.4: J5's body goes 4.6 mm into the drive's connector cavity
// (see the derivation in snowCrash_case.scad).
show_drive = false; drive_h = 9.5;      // 7 or 9.5
if (show_drive) color([0.55, 0.57, 0.6]) translate([-7.33, 22.5 + 4.8 - 69.85/2, 4.4]) cube([drive_h, 69.85, 100.2]);

// ---- 8c. USB-C link between carrier J4 and the Zero: short FPC (flat ribbon) cable with bare plug ends (2026-12-05 restyle) ----
blk(37.0, 46.0, -8.0, -1.0, -4.6, -1.8, [0.75, 0.75, 0.78]);      // plug + paddle in J4 (centre Z -3.2)
blk(37.0, 46.0, -8.0, -1.0, -11.4, -8.6, [0.75, 0.75, 0.78]);     // plug + paddle in the Zero's USB 3 port (centre Z -10.0)
color([0.85, 0.55, 0.15]) translate([38.0, -8.0, -6.6]) rotate([0, 90, 0]) difference() {    // ribbon loop (0.3 mm polyimide)
  cylinder(r = 3.7, h = 7, $fn = 32); translate([0, 0, -1]) cylinder(r = 3.4, h = 9, $fn = 32); translate([-5, 0, -1]) cube([10, 5, 9]); }

// ---- 9. Case ---------------------------------------------------------------------------
// Loads the exported STLs (regenerate them from snowCrash_case.scad after changing the case).
// case_look = "xray": translucent so the boards show; "colour": the two-colour STLs in the variant's colours.
case_look = "xray";
variant = 0;            // 0 = the STLs in this folder (Frame)
show_link_cover = true; // the screw-on link cover (middle section of the front chin / bumper / frame)
case_dir = variant == 0 ? "" : str("variants/v", variant, "/");
def_variant = 3;        // which variant the STLs in this folder are
cv = variant == 0 ? def_variant : variant;
body_c = [[0.17, 0.14, 0.13], [0.33, 0.37, 0.22], [0.09, 0.09, 0.10]][cv - 1];   // rain-dark steel (Prow), olive drab, matte black (Frame)
acc_c  = [[0.77, 0.51, 0.26], [0.76, 0.64, 0.44], [0.50, 0.52, 0.55]][cv - 1];   // sodium amber (Prow), coyote tan, gunmetal grey (Frame)
acc2_c = [[0.83, 0.73, 0.54], [0.76, 0.64, 0.44], [0.95, 0.95, 0.95]][cv - 1];   // third colour (Frame only): white
three_c = cv == 3 || cv == 1;   // Frame and Prow print in three colours
xr_c = [0.85, 0.85, 0.9, 0.18];
tc = str(case_dir, "two_colour/");
module two(n, a2 = true, a1 = true, b = true) { if (b) color(body_c) import(str(tc, "snowCrash_", n, "_body.stl")); if (a1) color(acc_c) import(str(tc, "snowCrash_", n, "_accent.stl"));
  if (three_c && a2) color(acc2_c) import(str(tc, "snowCrash_", n, "_accent2.stl"));
  if (cv == 1 && n == "lid") color([0.91, 0.88, 0.83]) import(str(tc, "snowCrash_lid_accent3.stl")); }   // Prow: the name, fourth colour
if (show_case) {
  if (case_look == "colour") {
    two(show_ups ? "base_ups" : "base");
    translate([0, 0, 3 * E]) two("lid");
    if (show_ups) color(body_c) translate([0, 0, -2 * E]) import(str(tc, "snowCrash_ups_cover_body.stl"));
    if (show_link_cover) translate([0, -2 * E, 0]) two("link_cover", true, cv != 3, cv != 2);   // Frame cover has no accent part, Field cover is all tan
    color(body_c) translate([0, 0, 2.5 * E]) import(str(case_dir, "snowCrash_case_slot_cover.stl"));   // plate under the drive slot (hides the carrier round J5)
  } else {
    color(xr_c) import(str(case_dir, show_ups ? "snowCrash_case_base_ups.stl" : "snowCrash_case_base.stl"));
    color(xr_c) translate([0, 0, 3 * E]) import(str(case_dir, "snowCrash_case_lid.stl"));
    if (show_ups) color(xr_c) translate([0, 0, -2 * E]) import(str(case_dir, "snowCrash_case_ups_cover.stl"));
    if (show_link_cover) color(xr_c) translate([0, -2 * E, 0]) import(str(case_dir, "snowCrash_case_link_cover.stl"));
    color(xr_c) translate([0, 0, 2.5 * E]) import(str(case_dir, "snowCrash_case_slot_cover.stl"));
  }
}
