// snowCrash enclosure - parametric, 3D-printable (2 parts: base + lid)
// Coordinates: X = board_x - 100 (0..80, left->right as seen from the top),
//              Y = 145 - board_y (0 = front edge of the carrier, 45 = back edge with SD/USB-A),
//              Z = 0 at the TOP surface of the carrier PCB.
// Stack (2026-12-02):
//   carrier PCB            z -1.6 .. 0
//   Radxa Zero 3W          10 mm below the carrier (top -11.6, bottom -13.2)
//   UI daughterboard       z 6.0 .. 7.6   (M2x6 SMT standoffs H5/H6/H7 + Minitek127 2x10 link)
//   2.42" SSD1309 OLED     module PCB z 12.6 .. 13.8 on 2x M2.5x5 standoffs on the UI board,
//                          header on the RIGHT (module rotated 180 deg, flip the display in software),
//                          glass/frame top ~16.7; the lid pads clamp the module's 4 corner holes.
//   Knob board             vertical, behind the RIGHT wall (opposite the SATA connector) in a pod: back face X 84.5, front X 86.1;
//                          Alps EC11E18244AU (rotary encoder + push, M7 bushing; was RKJXT1F42001 5-way until 2026-12-04) + 3x 3 mm LEDs face the user.
// Render each part:  part = "base";  or  part = "lid";  (F6, then export STL)

part = "both";          // "base", "lid", "both" (preview), "base_ups", "ups_cover", "link_cover", "all_ups" (preview with the battery compartment), "knob",
                        // "colour_preview", or a two-colour half: "<part>_body" / "<part>_accent"
variant = 3;            // exterior style: 1 = "Prow", 2 = "Field", 3 = "Frame" (see the styling section)
lift = 0;               // colour_preview only: > 0 pulls the lid, link cover and battery cover apart
battery = false;        // battery compartment under the case (parts "base_ups" + "ups_cover"). Removed from the build on 2026-12-05:
                        // the case is now mains/USB-powered only. The carrier PCB is unchanged (J11 + power mux stay, J11 unused).
drive_max_h = 9.5;      // thickest 2.5" drive the top slot takes: 7 or 9.5 (the slot is only as wide as it needs to be). Since the
                        // drive stands upright (2026-12-05 night) its thickness runs towards the OLED, so 12.5 / 15 mm drives no longer fit.
assert(drive_max_h <= 9.5, "drive_max_h: the upright slot takes 7 or 9.5 mm drives only");
wall = 2.0;             // wall thickness
floor_t = 2.0;          // floor thickness
lid_t = 1.6;            // lid thickness
clr = 0.4;              // clearance around the board stack

// --- knob board (RIGHT wall, opposite the SATA connector, in a pod beside the USB-C power port) ---
// The board stands vertically in the Y-Z plane; its parts face +X (the user on the right-hand side).
kb_y0 = 0; kb_w = 20;           // knob board Y extent (0..20)
kb_ztop = 11; kb_h = 29.5;      // knob board Z extent (-18.5..11); JST link on the BACK face in the bottom 6 mm
kb_back = 84.5; kb_t = 1.6;     // back face X, thickness. Was 81.2; moved out 3.3 mm (2026-12-04) because the mated JST-SH plug in
                                // UI J3 sticks out 2.0 mm past the header face (JST: mated depth 6.25, header 4.25) and the wires
                                // then need ~1.5 mm to bend down. J3's face is at X 79.98, so the gap to the knob board is now 4.5 mm.
enc_body_h = 4.5;               // EC11E body height above its PCB to the bushing shoulder: 4.47 mm measured from the Alps EC11E18244AU STEP
                                // (bushing 6.5 mm long, shaft tip 24.67 mm from the PCB). Was 6.5 until 2026-12-04, which left the body 2 mm off the wall.
enc = [kb_y0 + 10, -3.5];                    // encoder shaft centre (Y, Z); 17 x 17 body spans Y 1.5..18.5, Z -12..5
enc_hole_d = 7.4;                            // M7 x 0.75 bushing clearance; fit the M7 nut + washer outside to lock the encoder to the wall
leds = [[kb_y0 + 6, 8.0], [kb_y0 + 10, 8.0], [kb_y0 + 14, 8.0]];   // (Y, Z) row above the knob (3 mm below the board top edge since the 2026-12-03 layout: leads run vertically)
led_d = 3.2;                                 // 3 mm THT LEDs poke into these
kb_holes = [[kb_y0 + 1.6, 8.5], [kb_y0 + 18.4, 8.5]];        // (Y, Z) M2 self-tap, either side of the LED row
kb_front = kb_back + kb_t;                   // 86.1
pod_x1 = kb_front + enc_body_h;              // pod inner wall face sits on the encoder body (90.6)
pod_y1 = 20.6;                               // pod ends before the USB-C opening (Y 22.8..32.2)

// --- envelope -------------------------------------------------------------
board = [80, 45];
// 2026-12-05 night: J5 is now a vertical SATA receptacle (Lian Xin XUTS-2218-0127) on a carrier tab that reaches board x 91.4
// (case X -8.6), so the left wall moved out 7.9 mm: inside face X -8.9, outer face X -10.9.
cav_x0 = -8.6 - 0.3;  cav_x1 = 80.6 + clr;     // left: carrier tab edge + 0.3; right: USB-C overhangs the board edge slightly
cav_y0 = -0.6 - clr;                            // front wall
cav_y1 = 46.0 + clr;
z_floor = -19.0;      // inside floor surface (Zero underside parts end ~ -18.6 at its port edge)
z_lid   = 17.0;       // underside of lid (OLED frame top ~16.7)
outer = [cav_x1 - cav_x0 + 2*wall, cav_y1 - cav_y0 + 2*wall];
z_bot = z_floor - floor_t;
z_top = z_lid + lid_t;
z_split = 12.0;       // base / lid split height: everything up to the UI board + knob board lives in the base

// --- mounting: 4 posts carry the Zero; M2.5x14 screws from below go post -> Zero -> 10 mm standoffs
holes = [[3.55, 3.6], [3.6, 26.45], [61.4, 3.6], [61.4, 26.5]];   // Zero/standoff positions (X,Y)
post_d = 6.0; screw_d = 2.8; head_d = 5.2; head_h = 2.0;
z_zero_bottom = -13.2;

// --- OLED (2.42" SSD1309, QDtech MSP242X drawing; module X 4..76, Y 0..43) --------
oled_pcb_top = 13.8;
oled_holes = [[6, 2], [74, 2], [6, 41], [74, 41]];   // 68 x 39 pattern, 2.0 mm from the module edges
oled_win = [11.25, 68.75, 4.1, 33.5];                 // iron-frame visible area 57.5 x 29.4 (AA 55.0 x 27.5 inside)

otg = [47.6, 60.4, -13.5, -6.5];   // Zero OTG port opening X0, X1, Z0, Z1 (port centre X 54.0, Z -10.0; overmould up to 12.35 x 6.5)
deep_x1 = 47.4;   // 2026-12-05: right end of the deep front (chin / bumper / faceplate + link cover). Right of it the front is the
                  // plain wall, so the Zero OTG port is only 2 mm (Frame) to ~5 mm (skinned variants) behind the face.
// --- openings (all from the KiCad layout) ---------------------------------
// [x0, x1, y0, y1, z0, z1]  boxes that are subtracted from the shell
cuts = [
  // (2026-12-05 night: the old left-wall J5 opening and the horizontal drive slot are gone; the drive now goes in from the
  //  top, see "upright 2.5-inch drive" below.)
  // LEFT wall: Radxa Zero microSD slot (underside of the Zero, left short edge) + finger notch. Since the left wall moved
  // out, the wall round the card is a dent at the old position (inside face X -1, see zsd_wall / zsd_pocket).
  [-20, 4, 5.5, 20.5, -16.0, -12.6],
  [-20, -0.2, 8.5, 17.5, -17.4, -12.6],
  // BACK wall: microSD J9 (Molex 104031-0811, rot 0 at board (127.7, 103.1) since 2026-12-04) sits on a carrier tab that
  // reaches the outer wall face (board y 96.6 = case Y 48.4, X 20.0..35.5). The inserted card now sticks out ~3.2 mm
  // past the wall (card end at case Y 51.6). The base needs an open notch for the tab (the board stack drops in from
  // above); the lid carries a tongue that closes the notch down to Z 2.2, leaving the card slot open below it.
  [19.7, 35.8, 45.0, 60, -1.9, 12.01],
  // BACK wall: USB-A J7 (USB 3.0, 5 Gb/s), moved 2026-12-04 onto a carrier tab (board x 146.9..162.1 = case X 46.9..62.1,
  // out to the wall face) so its mouth is flush with the outer wall face (case Y 48.4), level with the microSD socket.
  // Open notch in the base for the tab + receptacle; the lid's usba_tongue closes it down to Z 8.2 (receptacle top 7.9).
  [46.6, 62.4, 45.0, 60, -1.9, 12.01],
  // RIGHT wall: USB-C power input J1 (2026-12-04). J1 sits on a carrier tab (board x 180..182.6, y 110.4..121.4 =
  // case X 80..82.6, Y 23.6..34.6) so its mouth is at case X 82.8, 0.2 mm inside the outer wall face. The base needs an
  // open notch for the tab and receptacle (the stack drops in from above); the lid's j1_tongue closes it down to Z 3.5,
  // just above the receptacle shell (0..3.2). Plug overmoulds stay outside the wall: up to 12.35 mm wide fits beside
  // the knob pod (pod face at Y 22.6, port centre Y 29.1).
  [80.5, 90, 23.3, 34.9, -1.9, 12.01],
  // FRONT wall: internal USB-C link (added 2026-12-04, QA). J4 (carrier underside, centre X 41.5, Z about -3.2) and the
  // Zero 3W's USB 3 host port (centre X 41.5, Z about -10.0) both face the front edge, 6.8 mm apart. The short U-turn
  // USB-C cable that joins them plugs in from outside through this slot and loops in front of the wall.
  // Plug overmolds must be <= 6.5 mm thick (the USB-C maximum) or they collide.
  // 2026-12-05: trimmed to the two plug bodies + 0.35 mm; a screw-on hood (part "link_cover") now covers the cable.
  [35.5, 46.6, -10, 1, -13.6, 0.4],   // 2026-12-05: trimmed to the FPC link plugs (X 37..46) + cover cable space, so no slit shows past the cover end
  // FRONT wall: the Zero's own USB-C OTG / 5 V port (USB 2.0, corner of the Zero, x 49.5..58.5, centre Z about -10.0), opened on
  // 2026-12-05 so a PC can reach it (eMMC flashing in maskrom mode, ADB / serial gadget). The port mouth is 2 mm inside the wall
  // face, so the opening is sized for a plug overmould (12.35 x 6.5 max + clearance), not the shell, or the plug could not seat.
  // WARNING: the carrier feeds the Zero 5 V on header pins 2/4 through the LM66100 ideal diode U20, so a PC cannot power the
  // carrier, but the carrier can push 5 V into a PC port through the Zero. Use a data-only cable
  // (VBUS cut) or have the carrier unpowered when plugging a PC in here; never plug a power supply into this port.
];
// 2026-12-05: the OTG opening is stepped instead of a straight 12.8 x 7 hole (it looked like a big open hole):
//   - a recess for the plug overmould (12.8 x 7.0, r 2.6) from the face back to Y -1.5;
//   - a 0.5 mm lip with a rounded slot round the receptacle mouth (9.6 x 4.0 = shell 8.94 x 3.26 + ~0.33 a side).
// The overmould then stops 0.5 mm short of the receptacle face, so the plug still seats fully.
otg_c = [(otg[0] + otg[1]) / 2, (otg[2] + otg[3]) / 2];   // port centre (X 54.0, Z -10.0)
module yslot(w, h, r, y0, y1) {   // rounded slot along Y, centred on the port; corners r (r = h/2 gives a stadium)
  translate([otg_c[0], y1, otg_c[1]]) rotate([90, 0, 0]) linear_extrude(y1 - y0)
    hull() for (x = [-1, 1], z = [-1, 1]) translate([x * (w / 2 - r), z * (h / 2 - r)]) circle(r = r, $fn = 32);
}
module otg_opening() {
  yslot(otg[1] - otg[0], otg[3] - otg[2], 2.6, -40, -1.5);   // overmould recess
  yslot(9.6, 4.0, 2.0, -1.6, -0.9);                            // slot in the 0.5 mm lip
}

// ---- upright 2.5-inch drive (2026-12-05 night; pose corrected the same night from the XUTS-2218-0127 drawing + SFF-8223) ----
// J5 is a vertical SMD receptacle (Lian Xin XUTS-2218-0127, body 9.0 mm tall, 3.6 mm thick) whose locating pegs are at case
// X -4.9, Y 22.5. A drive plugs in from the top and stands on end, bottom (PCB) face towards the left wall.
//   X: the receptacle's tongue slot is 0.46 mm inboard of the peg axis (drawing: 4.90 wide end blocks, slot 1.40 wide, 0.60
//      from the inboard body face), so the tongue centre is at X -4.44. SFF-8223 A7 puts the tongue's FLAT face (the one away
//      from the keys) 3.50 +/- 0.38 above the drive's bottom face, i.e. the tongue centre (1.23 thick) 2.885 above it:
//      the drive's bottom face is at X -7.33 and a 9.5 mm drive's top face at X +2.17.
//   Y: 69.85 wide, Y -7.6 .. 62.2 (connector 4.8 mm off the drive centreline, SFF-8223 A11, towards the power end = front).
//   Z: the drive does NOT sit on top of J5. The receptacle body goes 4.6 mm into the drive's connector cavity until it meets the
//      cavity floor (SFF-8223 datum C, 14.0 - A8 9.40 = 4.6 mm inside the drive's end face), so the drive's end face is at
//      Z 9.0 - 4.6 = 4.4 when fully mated. Nothing but J5 may stand taller than that under the drive (the carrier has no other
//      top-side part there).
// The slot is open from Z slot_z0 up. Its right side is a guide wall that hangs from the lid edge; its left side is the base's
// full-height left wall, which carries two bearing strips (in the thickness of the front and back walls, so the carrier still
// drops in past them). The front and back walls under the slot stop 0.4 mm below the drive end, so they catch the drive if it
// is pushed down hard, and the strips + guide wall keep it upright, so J5 only carries the drive's weight, not leverage.
// The slot is open at the back (the drive sticks out ~14 mm past it) and, on variants 1 and 2, at the front; on Frame the
// front bay closes it.
drive_bot_x = -7.33;                             // drive bottom face (mated)
drive_end_z = 4.4;                               // drive end face (mated)
slot_clr = 0.55;                                 // each side: SFF-8223 A12 0.38 + print tolerance
slot_x0 = drive_bot_x - slot_clr;                // -7.88: face of the bearing strips
slot_x1 = drive_bot_x + drive_max_h + slot_clr;  // 2.72 for a 9.5 mm drive
cov_t = 0.8;                                     // slot cover plate thickness
cov_z1 = drive_end_z - 0.7;                      // 3.7: top of the slot cover = backstop under the drive end (its connector face is at Z 4.1)
cov_z0 = cov_z1 - cov_t;                         // 2.9: underside; J5's end blocks are 2.75 tall
slot_z0 = cov_z0;                                // tops of the front / back walls under the slot: the cover plate lies on them
slot_y0 = variant == 3 ? -8.0 : -40;             // Frame: front bay stops the slot 0.4 mm in front of the drive
gw_t = 1.0; gw_z0 = cov_z1 + 0.05;                // lid guide wall: thickness, bottom (it pins the cover plate's right edge). Its inboard face is
                                                 // at X 3.72 for a 9.5 mm drive; the OLED module's PCB edge is at X 4.
module slot_cut() { translate([slot_x0, slot_y0, slot_z0]) cube([slot_x1 - slot_x0, 200, 60]); }
module guide_wall() { translate([slot_x1, cav_y0, gw_z0]) cube([gw_t, cav_y1 - cav_y0, z_lid - gw_z0 + 0.01]); }
// Belongs to the base at full height: everything left of the cavity face, plus the strip cav_x0 .. slot_x0 where it lies in the
// front / back walls (outside the cavity in Y), which makes the two bearing strips.
module left_zone() {
  translate([-100, -100, -100]) cube([100 + cav_x0, 300, 300]);
  for (y = [[-100, cav_y0], [cav_y1, 200]]) translate([cav_x0 - 0.01, y[0], -100]) cube([slot_x0 - cav_x0 + 0.01, y[1] - y[0], 300]);
}
// Slot cover (part "slot_cover", added 2026-12-05 late): a flat plate that hides the carrier under the empty slot. It has a
// window for J5's body and guide posts only. Fit it after the carrier and before the lid: tilt it, push its left edge into
// the groove in the left wall, lay it on the lowered front / back walls, then the lid's guide wall pins its right edge.
cov_groove = 0.8;                                // groove depth in the left wall
module slot_cover() {
  difference() {
    union() {
      translate([slot_x0 + 0.15, cav_y0 - wall + 0.2, cov_z0]) cube([slot_x1 - slot_x0 - 0.3, cav_y1 - cav_y0 + 2*wall - 0.4, cov_t]);          // on the wall tops
      translate([cav_x0 - cov_groove + 0.2, cav_y0 + 0.25, cov_z0]) cube([slot_x1 + gw_t - 0.1 - (cav_x0 - cov_groove + 0.2), cav_y1 - cav_y0 - 0.5, cov_t]);   // groove edge .. under the guide wall
    }
    translate([-7.5, 1.5, cov_z0 - 1]) cube([5.2, 42.0, cov_t + 2]);   // J5 body 3.6 x 40.43 at X -6.7..-3.1, Y 2.3..42.7
  }
}
module cover_groove() { translate([cav_x0 - cov_groove, cav_y0, cov_z0 - 0.15]) cube([cov_groove + 0.01, cav_y1 - cav_y0, cov_t + 0.35]); }
// Everything left of the slot's right face that is not the base's: removed from the lid (no loose slivers beside the slot).
module lid_left_cut() { translate([-100, slot_y0, z_split - 5]) cube([100 + slot_x0, 300, 100]); }
// Zero microSD dent: the left wall used to sit right at the Zero's card slot. Now it is 8 mm further out, so the wall steps
// back in round the card (inside face X -1, as before) with an open pocket under the case outside it.
zsd = [5.0, 21.0, -11.6];                        // pocket Y0, Y1, top Z
module zsd_pocket() { translate([-40, zsd[0], z_bot - 10]) cube([40 - 3.0, zsd[1] - zsd[0], zsd[2] - z_bot + 10]); }
module zsd_wall() {
  difference() {
    translate([cav_x0 - 0.01, zsd[0] - 2, z_floor - 0.01]) cube([-1.0 - cav_x0 + 0.01, zsd[1] - zsd[0] + 4, zsd[2] + 2 - z_floor + 0.01]);
    zsd_pocket();
  }
}

// ===================== exterior styling (rewritten 2026-12-05 late: three different shapes and colour schemes) =====================
// The functional core (walls, cavity, openings, posts, lid fit) is the same for every variant. Each variant adds its own
// outer layer, so the silhouettes differ, not just the surface detail:
//   1 "Prow"  : gunmetal + safety orange. 3 mm faceted skin with chamfered corners and edges, a wedge chin across the front
//               that houses the USB-C link (the link cover is the chin's middle section), orange corner facets and chin stripe.
//   2 "Field" : olive drab + coyote tan. 3.5 mm rounded skin (R 9 corners, rounded edges, grip grooves), a tan bumper bar
//               across the front (the link cover is its middle section) and tan corner bumpers, like a rugged field case.
//   3 "Frame" : three-colour: matte black + gunmetal grey + white (2026-12-06; was signal red) (tried black/magenta/cyan and gunmetal/green/cyan). No skin: a cage of edge tubes, a front frame round the link cover,
//               raised black panels, grey cage, white lid engraving / cover emblem / knob ring.
// Every port, the knob and the LEDs sit in a recess in the outer layer that is sized for the plug overmould, so plugs
// still seat fully while the openings in the wall itself stay tight (connector shell + 0.3 mm).
// Keep-outs: the top-left drive slot (slot_cut), the lid top stays flush
// (engraved only) so the lid still prints top-face-down.
style   = true;                  // false = the plain functional box
gv_d    = 0.6;                   // engraving depth
xo0 = cav_x0 - wall; xo1 = cav_x1 + wall; yo0 = cav_y0 - wall; yo1 = cav_y1 + wall;   // core outer faces: -10.9, 83, -3, 48.4
xp1 = pod_x1 + wall;                                                              // pod outer face (92.6)
yp1 = pod_y1 + wall;                                                              // pod back face (22.6)
sk_t   = variant == 2 ? 3.5 : 3.0;   // skin thickness (variants 1 and 2)
skin_c = 5.5;                        // variant 1 corner chamfer (<= 2 x skin)
skin_r = 9;                          // variant 2 corner radius (<= 3.4 x skin)
e_bot  = variant == 2 ? 3 : 2;       // bottom edge chamfer / round
e_top  = variant == 2 ? 3.5 : 3;     // top edge chamfer / round (<= skin, so the core's lid edge stays inside it)
zs_b1  = 8.6;                        // top of the base styling; the lid styling starts at zs_l0 (0.4 mm panel line)
zs_l0  = 9.0;                        // lid styling bottom: it hangs over the lid skirt (9 .. 12)
// colour schemes (suggested filament colours; body / accent)
body_cols = [[0.17, 0.14, 0.13], [0.33, 0.37, 0.22], [0.09, 0.09, 0.10]];   // rain-dark steel (Prow, Blade Runner palette 2026-12-06; was gunmetal), olive drab, matte black (Frame)
acc_cols  = [[0.77, 0.51, 0.26], [0.76, 0.64, 0.44], [0.50, 0.52, 0.55]];   // sodium amber (Prow; was safety orange), coyote tan, gunmetal grey (Frame; was signal red)
acc2_cols = [[0.83, 0.73, 0.54], [0.76, 0.64, 0.44], [0.95, 0.95, 0.95]];   // third colour: neon cyan (Prow), -, white (Frame)
four_col = variant == 1;    // Prow (2026-12-06): the name gets a fourth colour
three_col = variant == 3 || variant == 1;   // Frame: lid engraving, cover emblem and knob ring in the third colour;
                                          // Prow (2026-12-06): lid engraving in the third colour (neon cyan), the name in a fourth (white)
function body_col() = body_cols[variant - 1];
function acc_col()  = acc_cols[variant - 1];
function acc2_col() = acc2_cols[variant - 1];
acc3_col_v1 = [0.91, 0.88, 0.83];   // Prow fourth colour: bone (the name)
// Prow palette "Las Vegas haze" (2026-12-06, OKLCH-balanced, analogous warm): warm graphite #2b2521 (L .27 C .012 h 50) 60 %,
// sodium amber #c48141 (L .66 C .115 h 62) 30 %, sand gold #d4ba8a (L .80 C .07 h 82) lid graphics, bone #e7e1d3 (L .91) the name.
module accent2_zone() { if (three_col && variant == 3) knob3(); }
module all_zones() { accent_zone(); accent2_zone(); }

// ---- link housing depth (all variants) ----
// The USB-C link between carrier J4 and the Zero's USB 3 port loops in front of the wall. Plug mouths are at Y -1, the two
// plugs are stacked 6.8 mm apart. link_reach = distance from the carrier front edge (Y 0) to the inside of the housing's
// front wall. 13 mm suits a short FPC (flat ribbon) USB-C link with bare plug ends (plug + paddle <= 8 mm out of the
// receptacle, ribbon looping back in a ~3.5 mm radius). A round cable with moulded plugs needs ~18 mm: set link_reach = 18.
link_reach = 13;
lc_w    = 1.6;                                  // housing front wall
lc_face = -link_reach - lc_w;                   // front face of the link housing (Y -14.6), shared by chin / bumper / frame
lc_in   = [35.5, 46.6, -14.3, 0.9];             // cable space X0, X1, Z0, Z1 (FPC link plugs X 37..46); 0.6 mm side wall at the cover end

// ---- primitives, face coordinates: u along the face, v = Z, w = outwards ----
module pplate(pts, t, b = -1) {   // bevelled plate; pts convex; b = bevel width (default = t)
  bb = b < 0 ? t : b;
  hull() {
    translate([0, 0, -0.05]) linear_extrude(0.06) polygon(pts);
    translate([0, 0, t - 0.01]) linear_extrude(0.01) offset(delta = -bb) polygon(pts);
  }
}
module rplate(u0, u1, v0, v1, t, b = -1) { pplate([[u0, v0], [u1, v0], [u1, v1], [u0, v1]], t, b); }
module on_front(y) { multmatrix([[1,0,0,0],[0,0,-1,y],[0,1,0,0],[0,0,0,1]]) children(); }   // outward -Y, u = X
module on_back(y)  { multmatrix([[1,0,0,0],[0,0, 1,y],[0,1,0,0],[0,0,0,1]]) children(); }   // outward +Y, u = X
module on_left(x)  { multmatrix([[0,0,-1,x],[1,0,0,0],[0,1,0,0],[0,0,0,1]]) children(); }   // outward -X, u = Y
module on_right(x) { multmatrix([[0,0, 1,x],[1,0,0,0],[0,1,0,0],[0,0,0,1]]) children(); }   // outward +X, u = Y
module ring(n, r0, r1, t, hole, rot = 30) {   // bevelled n-sided ring
  difference() {
    hull() {
      translate([0, 0, -0.05]) linear_extrude(0.06) rotate(rot) circle(r = r0, $fn = n);
      translate([0, 0, t - 0.01]) linear_extrude(0.01) rotate(rot) circle(r = r1, $fn = n);
    }
    translate([0, 0, -1]) cylinder(d = hole, h = t + 2, $fn = 64);
  }
}
function oct(u0, u1, v0, v1, c) = [[u0 + c, v0], [u1 - c, v0], [u1, v0 + c], [u1, v1 - c], [u1 - c, v1], [u0 + c, v1], [u0, v1 - c], [u0, v0 + c]];
module zcut(z0, z1) { translate([-100, -100, z0]) cube([400, 400, z1 - z0]); }
module cbox(x0, x1, y0, y1, z0, z1, c = 1) {   // box with its front (-Y) edges chamfered by c
  hull() { translate([x0, y0 + c, z0]) cube([x1 - x0, y1 - y0 - c, z1 - z0]); translate([x0 + c, y0, z0 + c]) cube([x1 - x0 - 2*c, y1 - y0, z1 - z0 - 2*c]); }
}

// ---- core outlines (2D) ----
module core2d(d = 0) {          // main box + knob pod
  translate([xo0 - d, yo0 - d]) square([xo1 - xo0 + 2*d, yo1 - yo0 + 2*d]);
  translate([xo1 - 1, yo0 - d]) square([xp1 - xo1 + 1 + d, yp1 - yo0 + 2*d]);
}
module ups2d(d = 0) { translate([xo0 - d, yo0 - d]) square([xp1 - xo0 + 2*d, yo1 - yo0 + 2*d]); }

// ---- skin (variants 1 and 2) ----
// convex outline with the variant's corner treatment, inset by ins (negative = grown)
module r2d(x0, x1, y0, y1, ins = 0) {
  if (variant == 2) offset(r = skin_r - ins) offset(delta = -skin_r) translate([x0, y0]) square([x1 - x0, y1 - y0]);
  else polygon(oct(x0 + ins, x1 - ins, y0 + ins, y1 - ins, max(skin_c - 0.586 * ins, 0.3)));
}
// slab with chamfered (variant 1) or rounded (variant 2) bottom / top edges
module slab(x0, x1, y0, y1, z0, z1, eb, et, ins = 0) {
  n = variant == 2 ? 4 : 1;
  hull() {
    translate([0, 0, z0 + eb]) linear_extrude(max(z1 - et - z0 - eb, 0.01)) r2d(x0, x1, y0, y1, ins);
    if (et > 0) for (k = [1:n]) let(a = 90 * k / n)
      translate([0, 0, z1 - et + et * (variant == 2 ? sin(a) : 1) - 0.01]) linear_extrude(0.01) r2d(x0, x1, y0, y1, ins + et * (variant == 2 ? 1 - cos(a) : 1));
    if (eb > 0) for (k = [1:n]) let(a = 90 * k / n)
      translate([0, 0, z0 + eb - eb * (variant == 2 ? sin(a) : 1)]) linear_extrude(0.01) r2d(x0, x1, y0, y1, ins + eb * (variant == 2 ? 1 - cos(a) : 1));
  }
}
module body_skin(z0, z1, eb, et, ins = 0) {   // main box + pod (the pod slab starts well inside the box so their corners don't show)
  slab(xo0 - sk_t, xo1 + sk_t, yo0 - sk_t, yo1 + sk_t, z0, z1, eb, et, ins);
  slab(xo1 - 23, xp1 + sk_t, yo0 - sk_t, yp1 + sk_t, z0, z1, eb, et, ins);
}
module skin_groove(z0, z1, d = 0.8) {   // horizontal panel line round the skin
  translate([0, 0, z0]) linear_extrude(z1 - z0) difference() {
    offset(delta = 6) core2d(sk_t);
    union() { r2d(xo0 - sk_t, xo1 + sk_t, yo0 - sk_t, yo1 + sk_t, d); r2d(xo1 - 23, xp1 + sk_t, yo0 - sk_t, yp1 + sk_t, d); }
  }
}
// corner zones: boxes round the convex corners of the skin (bumpers, accent colour). ups = battery box outline
module corner_zones(ups = false, s = 13) {
  t = sk_t;
  pts = ups ? [[xo0 - t, yo0 - t, 1, 1, s], [xo0 - t, yo1 + t, 1, -1, s], [xp1 + t, yo1 + t, -1, -1, s], [xp1 + t, yo0 - t, -1, 1, s]]
            : [[xo0 - t, yo0 - t, 1, 1, s], [xo0 - t, yo1 + t, 1, -1, s], [xo1 + t, yo1 + t, -1, -1, s], [xp1 + t, yo0 - t, -1, 1, s], [xp1 + t, yp1 + t, -1, -1, min(s, 7.5)]];
  for (p = pts) translate([min(p[0] - p[2] * 5, p[0] + p[2] * p[4]), min(p[1] - p[3] * 5, p[1] + p[3] * p[4]), -100]) cube([p[4] + 5, p[4] + 5, 200]);
}

// ---- variant 1: wedge chin across the front (houses the link) ----
module chin1() {
  intersection() {
    translate([-10, 0, 0]) rotate([90, 0, 90]) linear_extrude(120)        // profile (Y, Z) along X
      polygon([[-4, zs_b1], [-6, zs_b1], [lc_face, 2.5], [lc_face, -15.5], [-6, z_bot], [-4, z_bot]]);
    translate([0, 0, z_bot - 1]) linear_extrude(zs_b1 - z_bot + 2)       // plan: tapered ends
      polygon([[0, -4], [0, -6], [8.6, lc_face], [deep_x1, lc_face], [deep_x1, -4]]);
  }
}
// ---- variant 2: bumper bar across the front (houses the link) ----
module bar2() { hull() for (x = [3.5, deep_x1 - 2.5], y = [lc_face + 2.5, -6], z = [-16, 2.4]) translate([x, y, z]) sphere(r = 2.5, $fn = 20); }
module bumpers2(z0, z1, ups = false) {
  intersection() {
    if (ups) slab(xo0 - sk_t, xp1 + sk_t, yo0 - sk_t, yo1 + sk_t, z0, z1, e_bot, 0, -1.5);
    else body_skin(z0, z1, e_bot, e_top, -1.5);
    corner_zones(ups);
  }
}
// ---- variant 3: cage of edge tubes ----
cg = 4;                                    // tube depth out from the wall
cg_r = 8;                                  // radius of the vertical corners (2026-12-05: rounded, was a 45 deg chamfer; <= 13 keeps the core corner covered)
// Frame (2026-12-05): the front is filled out to the link-cover face, so the case is one box with a flat faceplate.
// fr2d() is the outline the cage follows: the core plus the front bay (front at yf, the cage rails then reach lc_face).
yf = lc_face + cg;                          // -10.6
module fr2d(d = 0) { core2d(d); translate([xo0 - d, yf - d]) square([deep_x1 - xo0 + 2*d, yo0 - yf + 1 + d]); }
module bay3() {   // the faceplate block: base part (Z up to zs_b1) and lid part (from zs_l0), face 1.2 mm behind the cage / cover face
  for (z = [[z_bot, zs_b1], [zs_l0, z_top]]) translate([xo0, lc_face + 1.2, z[0]]) cube([deep_x1 - xo0, -2.7 - lc_face - 1.2, z[1] - z[0]]);
}
module bezel3() {   // accent ring on the faceplate round the link cover
  difference() {
    translate([seat_u[0] - 1.6, lc_face + 1.15, seat_v[0] - 1.6]) cube([seat_u[1] - seat_u[0] + 1.6, 0.7, seat_v[1] - seat_v[0] + 3.2]);
    translate([seat_u[0] - 0.01, lc_face, seat_v[0] - 0.01]) cube([seat_u[1] - seat_u[0] + 0.02, 3, seat_v[1] - seat_v[0] + 0.02]);
  }
}
module cage3(rails, z0, z1, ups = false) {
  posts = ups ? [[xo0, yo0, -1, -1], [xo0, yo1, -1, 1], [xp1, yo1, 1, 1], [xp1, yo0, 1, -1]]
              : [[xo0, yf, -1, -1], [xo0, yo1, -1, 1], [xo1, yo1, 1, 1], [xp1, yo0, 1, -1], [xp1, yp1, 1, 1]];
  intersection() {
    translate([0, 0, z0]) linear_extrude(z1 - z0) offset(r = cg_r) offset(delta = cg - cg_r) if (ups) ups2d(); else fr2d();
    union() {
      for (r = rails) translate([0, 0, r[0]]) linear_extrude(r[1] - r[0]) difference() {
        offset(delta = cg + 1) if (ups) ups2d(); else fr2d();
        offset(delta = -1) if (ups) ups2d(); else fr2d();
      }
      for (p = posts) translate([min(p[0] - p[2], p[0] + p[2] * cg), min(p[1] - p[3], p[1] + p[3] * cg), z0]) cube([cg + 1, cg + 1, z1 - z0]);
    }
  }
}
module knob3() { on_right(xp1) translate([enc[0], enc[1], 0]) { ring(48, 14.2, 13.0, 1.6, 20.4, 0); } }
module panels3() {   // raised white panels between the cage members (base)
  on_back(yo1)  { rplate(1.5, 16.5, -17, 3.5, 1.2, 0.8); rplate(38.5, 44, -17, 3.5, 1.2, 0.8); rplate(65.5, 79, -17, 3.5, 1.2, 0.8); }
  on_left(xo0)  { rplate(23.5, 44.5, -17, -2.5, 1.2, 0.8); rplate(1.5, 21.5, -9.5, -2.5, 1.2, 0.8); }
  on_right(xo1) rplate(37.5, 44.5, -17, 3.5, 1.2, 0.8);
  on_right(xp1) rplate(1.5, 18.5, -17, -15.5, 1.2, 0.8);
}
module panels3_ups() {
  on_front(yo0) rplate(1.5, 78, -40, -25, 1.2, 0.8);
  on_back(yo1)  rplate(1.5, 88.5, -40, -27, 1.2, 0.8);
  on_left(xo0)  rplate(1.5, 44.5, -40, -25, 1.2, 0.8);
  on_right(xp1) { rplate(16.5, 28.5, -40, -25.5, 1.2, 0.8); rplate(31.5, 44.5, -40, -31.5, 1.2, 0.8); }
}

// ---- everything outside the core, full height (base + lid); split below ----
module style_all() {
  if (style) {
    if (variant == 1) {
      difference() { body_skin(z_bot, z_top, e_bot, e_top); skin_groove(-7.4, -6.6); }
      chin1();
    } else if (variant == 2) {
      difference() { body_skin(z_bot, z_top, e_bot, e_top); for (z = [-15.6, -11.6, -7.6]) skin_groove(z, z + 1.2); }
      bar2();
      bumpers2(z_bot, z_top);
    } else {
      cage3([[z_bot, z_bot + 2.5], [zs_b1 - 2.5, zs_b1]], z_bot, zs_b1);
      cage3([[zs_l0, zs_l0 + 2.5], [z_top - 2.5, z_top]], zs_l0, z_top);
      bay3(); panels3(); knob3();
    }
  }
}
// recesses in the outer layer round every plug, card, the knob and the LEDs (the wall openings stay tight)
module skin_pockets() {
  translate([18.2, yo1 - 0.3, -3.4]) cube([19.1, 20, 7.6]);                       // back: microSD card + fingertip
  translate([45.1, yo1 - 0.3, -2.6]) cube([18.8, 20, 13.0]);                      // back: USB-A plug overmould
  translate([xo1 - 0.3, 22.7, -2.2]) cube([30, 12.8, 7.6]);                       // right: USB-C power plug overmould
  translate([xp1 - 0.3, enc[0], enc[1]]) rotate([0, 90, 0]) rotate(30) cylinder(d = 24, h = 20, $fn = variant == 1 ? 6 : 64);   // knob
  translate([xp1 - 0.3, 3.5, 5.6]) cube([20, 13, 4.9]);                          // LED row
  translate([-60, zsd[0] - 1, z_bot - 10]) cube([60 - 2.7, zsd[1] - zsd[0] + 2, zsd[2] + 0.3 - z_bot + 10]);   // left: Zero microSD dent
}
module cover_zone(g = 0) {   // the link cover replaces the outer layer here (the seat area, in front of the seat)
  translate([seat_u[0] + g, -40, seat_v[0] + g]) cube([seat_u[1] - seat_u[0] - 2*g, 40 + lc_y, seat_v[1] - seat_v[0] - 2*g]);
}
// lid "skin tongues": the outer layer over the three tab notches belongs to the lid (the base is open there so the
// carrier tabs can drop in), 0.2 mm narrower than the notch
module notch_tongues() {
  translate([19.9, yo1 - 0.01, 0]) cube([15.7, 20, zs_l0 + 0.01]);
  translate([46.8, yo1 - 0.01, 0]) cube([15.4, 20, zs_l0 + 0.01]);
  translate([xo1 - 0.01, 23.5, 0]) cube([89.8 - xo1, 11.2, zs_l0 + 0.01]);
}
module style_base() {   // goes into whole(): Z up to zs_b1
  difference() {
    intersection() { style_all(); zcut(z_bot - 1, zs_b1); }
    skin_pockets();
    cover_zone();
    translate([0, 0, z_bot - 2]) linear_extrude(40) core2d(-0.3);
  }
}
module lid_style() {   // added to the lid: Z zs_l0 .. top, plus the notch tongues
  difference() {
    intersection() { style_all(); union() { zcut(zs_l0, z_top + 1); notch_tongues(); } }
    skin_pockets();
    translate([0, 0, -1]) linear_extrude(z_split + 1.01) offset(delta = skirt_clr) core2d();   // clear of the base wall
    translate([0, 0, z_split]) linear_extrude(20) core2d(-0.3);
    slot_cut();
  }
}
// accent-colour regions (the accent part = part ∩ zone; the body part = part − zone)
module accent_zone() {
  if (variant == 3) {
    cage3([[z_bot, z_bot + 2.5], [zs_b1 - 2.5, zs_b1]], z_bot, zs_b1);
    cage3([[zs_l0, zs_l0 + 2.5], [z_top - 2.5, z_top]], zs_l0, z_top);
    cage3([[ups_zbot, ups_zbot + 2.5], [ups_ztop - 2.5, ups_ztop]], ups_zbot, ups_ztop, true);
    bezel3(); if (!three_col) knob3();
  } else {
    difference() { intersection() { corner_zones(false, variant == 1 ? 9 : 13); zcut(z_bot - 0.01, 60); } translate([0, 0, -100]) linear_extrude(200) core2d(); }
    difference() { intersection() { corner_zones(true,  variant == 1 ? 9 : 13); zcut(-100, z_bot - 0.01); } translate([0, 0, -100]) linear_extrude(200) ups2d(); }
    if (variant == 1) translate([-10, -40, -3.6]) cube([120, 40 + lc_face + 0.6, 2]);    // stripe on the chin face
    if (variant == 2) bar2();
  }
}
module emblem3() {   // variant 3 link cover face: three italic "Spinner livery" bars (Blade Runner motif, 2026-12-06; was a hex badge)
  // drawn in case X / Z, mirrored for the rotate below; engraved 0.8 mm, filled with the details colour
  translate([0, lc_face - 0.01, 0]) rotate([-90, 0, 0]) linear_extrude(0.81) mirror([0, 1]) for (i = [0:2]) {
    w = 12.0 - 3.0 * i; h = 1.3; z = -3.6 - i * 2.4; x = 28.0 + 0.35 * i;
    polygon([[x, z - h], [x + w, z - h], [x + w + 0.45, z], [x + 0.45, z]]);
  }
}

// ---- lid-top engraving (one pattern per variant, filled with the accent colour on two-colour prints) ----
module gline(p, q, w = 0.8) { hull() { for (e = [p, q]) translate([e[0], e[1], z_top - gv_d]) cylinder(d = w, h = gv_d + 1, $fn = 8); } }
module visor() {   // bevelled "visor" round the OLED window (all variants)
  hull() {
    translate([oled_win[0], oled_win[2], z_top - 1.0]) cube([oled_win[1] - oled_win[0], oled_win[3] - oled_win[2], 0.01]);
    translate([oled_win[0] - 1.0, oled_win[2] - 1.0, z_top]) cube([oled_win[1] - oled_win[0] + 2, oled_win[3] - oled_win[2] + 2, 1]);
  }
}
// ---- "SNOWCRASH" name under the OLED window (all variants, 2026-12-06): own lettering drawn in the manner of the 1982
// Blade Runner poster title (heavy italic capitals, slot counters, diagonal legs, one horizontal cut through every letter);
// not a copy of any font. 4.5 mm cap height, 0.77 mm counters, 0.5 mm cut, engraved gv_d and filled like the rest.
logo_h = 4.5;
br_g = 0.17; br_sl = 0.24; br_cut_y = 0.655; br_cut_t = 0.11; br_R = 0.30;
module br_block0(w, r) hull() {
  pts = [[0, 0], [w, 0], [w, 1], [0, 1]]; sgn = [[1, 1], [-1, 1], [-1, -1], [1, -1]];
  for (k = [0:3]) if (r[k] > 0) translate(pts[k] + sgn[k] * r[k]) circle(r[k], $fn = 32); else translate(pts[k] + sgn[k] * 0.005) square(0.01, center = true);
}
module br_block(w, r) intersection() { square([w, 1]); br_block0(w, r); }
function br_w(ch) = ch == "W" ? 1.55 : ch == "C" ? 1.05 : 1.12;
module br_glyph(ch) {
  w = br_w(ch); s0 = 0.27; g = br_g; R = br_R;
  if (ch == "S") difference() { br_block(w, [0, R, 0, R]);
      translate([s0, 0.56]) square([w, g]); translate([-1, 0.44 - g]) square([w - s0 + 1, g]); }
  if (ch == "N") difference() { br_block(w, [0, 0, 0, R]);
      polygon([[s0, -0.1], [s0 + g, -0.1], [s0 + g, 0.30], [s0, 0.62]]);
      polygon([[w - s0 - g, 1.1], [w - s0, 1.1], [w - s0, 0.38], [w - s0 - g, 0.70]]); }
  if (ch == "O") difference() { br_block(w, [R, R, R, R]); translate([s0, 0.5 - g / 2]) square([w - 2 * s0, g]); }
  if (ch == "W") difference() { br_block(w, [R, R, 0, 0]);
      for (x = [w * 0.36, w * 0.64]) translate([x - g / 2, 0.27]) square([g, 1]); }
  if (ch == "C") difference() { br_block(w, [R, 0, 0, R]); translate([s0, 0.5 - g / 2 - 0.04]) square([w, g + 0.08]); }
  if (ch == "R") difference() { br_block(w, [0, 0, 0.10, R]);
      translate([s0, 0.50]) square([w - s0 - 0.27, g]);                                                  // bowl counter
      polygon([[s0, -0.1], [s0 + g + 0.30, -0.1], [s0 + g, 0.501], [s0, 0.501]]); }                     // diagonal leg
  if (ch == "A") difference() { polygon([[0, 0], [w, 0], [w, 0.90], [w - 0.10, 1], [0.48, 1], [0, 0.30]]);
      polygon([[0.50, 0.50], [w - s0, 0.50], [w - s0, 0.50 + g], [0.62, 0.50 + g]]);                  // counter
      translate([(w - g) / 2 + 0.06, -1]) square([g, 1.34]); }
  if (ch == "H") difference() { br_block(w, [0, 0, 0, 0]);
      translate([(w - g) / 2, 0.58]) square([g, 1]); translate([(w - g) / 2, -1]) square([g, 1.42]); }
}
function br_adv(s, k, gap) = k == 0 ? 0 : br_adv(s, k - 1, gap) + br_w(s[k - 1]) + gap;
module br_text(s, h, gap = 0.10) scale([h, h]) multmatrix([[1, br_sl, 0, 0], [0, 1, 0, 0], [0, 0, 1, 0]]) difference() {
  for (k = [0:len(s) - 1]) translate([br_adv(s, k, gap), 0]) br_glyph(s[k]);
  translate([-1, br_cut_y]) square([br_adv(s, len(s), gap) + 2, br_cut_t]);
}
logo_len = logo_h * (br_adv("SNOWCRASH", 9, 0.10) - 0.10 + br_sl);   // 51.7 mm (incl. the italic lean)
logo_cx = (oled_win[0] + oled_win[1]) / 2;                           // centred under the window (X 14.2 .. 65.8)
module logo(cy) translate([logo_cx - logo_len / 2, cy - logo_h / 2, z_top - gv_d]) linear_extrude(gv_d + 1) br_text("SNOWCRASH", logo_h);

module lid_engrave1() {   // angular: chamfered frame, corner spokes, chevron row
  visor();
  ol = [[7.0, 0.5], [75.5, 0.5], [79.5, 4.5], [79.5, 40.9], [75.5, 44.9], [7.0, 44.9], [3.0, 40.9], [3.0, 4.5]];   // left side clear of the drive slot (2026-12-05 night)
  for (i = [1:len(ol) - 1]) gline(ol[i], ol[(i + 1) % len(ol)]);
  gline(ol[0], [12, 0.5]); gline([68, 0.5], ol[1]);   // bottom line broken for the name
  logo(0.5);
  gline([oled_win[0] - 1.6, oled_win[3] + 1.6], [7.5, 40.9]);  gline([oled_win[1] + 1.6, oled_win[3] + 1.6], [74, 40.9]);
  gline([oled_win[0] - 1.6, oled_win[2] - 1.6], [9.5, 0.5]); gline([oled_win[1] + 1.6, oled_win[2] - 1.6], [71.5, 0.5]);
  for (i = [0:6]) translate([30 + i * 3.2, 37.5, z_top - gv_d]) linear_extrude(gv_d + 1) polygon([[0, 0], [1.1, 0], [3.1, 4.5], [2.0, 4.5]]);
  gline([86, 3], [88.3, 10]); gline([88.3, 10], [86, 17]); gline([89.2, 3], [90.6, 10]); gline([90.6, 10], [89.2, 17]);
}
module lid_engrave2() {   // field case: rounded frame, label plate, grip dots
  visor();
  f = [oled_win[0] - 3, oled_win[1] + 3, oled_win[2] - 3, oled_win[3] + 3];
  translate([0, 0, z_top - gv_d]) linear_extrude(gv_d + 1) difference() {
    offset(r = 3) offset(delta = -3) translate([f[0], f[2]]) square([f[1] - f[0], f[3] - f[2]]);
    offset(r = 2) offset(delta = -2) translate([f[0] + 1.1, f[2] + 1.1]) square([f[1] - f[0] - 2.2, f[3] - f[2] - 2.2]);
    translate([12.5, -2]) square([55, 4.5]);   // gap in the frame's bottom edge for the name
  }
  logo(0.4);
  translate([24, 37.6, z_top - gv_d]) linear_extrude(gv_d + 1) difference() { offset(r = 1.2) square([32, 5.4]); offset(r = 0.4) translate([0.8, 0.8]) square([30.4, 3.8]); }
  for (x = [4.2, 76.8], i = [0:5]) translate([x, 9 + i * 4.6, z_top - gv_d]) cylinder(d = 2.2, h = gv_d + 1, $fn = 16);
  for (i = [0:3]) translate([87.8, 3 + i * 4.6, z_top - gv_d]) cylinder(d = 2.2, h = gv_d + 1, $fn = 16);
}
module lid_engrave3() {   // Frame, Blade Runner motifs (2026-12-06; replaced spokes, rails, triangles and the pod diamond):
  //  - stepped "ziggurat" corner brackets round the window (the Tyrell pyramid's stepped silhouette)
  //  - a graduated readout scale above the window (Voight-Kampff / Esper instrument scales)
  //  - a stepped pyramid on the knob pod
  //  - the SNOWCRASH name under the window
  visor();
  for (c = [[0, 2, -1, -1], [1, 2, 1, -1], [0, 3, -1, 1], [1, 3, 1, 1]]) {   // [x index, y index, dx, dy]
    p0 = [oled_win[c[0]] + c[2] * 1.0, oled_win[c[1]] + c[3] * 1.0];        // visor outer corner
    for (i = [0:2]) {
      q = p0 + [c[2], c[3]] * (1.0 + 1.5 * i); lx = 4.0 - 1.0 * i; ly = 6.0 - 1.6 * i;   // arms stop 0.5 mm short of the name
      gline(q, q - [c[2] * lx, 0]); gline(q, q - [0, c[3] * ly]);
    }
  }
  translate([0, 0, z_top - gv_d]) linear_extrude(gv_d + 1) {
    translate([22, 36.0]) square([36.7, 0.7]);                                          // scale baseline
    for (i = [0:18]) translate([22 + 2 * i, 36.0]) square([0.7, i % 5 == 0 ? 4.4 : i % 5 == 2 || i % 5 == 3 ? 1.8 : 2.8]);   // ticks
    for (i = [0:2]) translate([87.8 - (6.0 - 1.8 * i) / 2, 5.0 + 2.6 * i]) square([6.0 - 1.8 * i, 1.5]);   // pod: stepped pyramid
  }
  logo(0.5);    // clear of the grey edge band where the lid steps back (right of X 50)
}
module lid_engrave() { if (style) { if (variant == 2) lid_engrave2(); else if (variant == 3) lid_engrave3(); else lid_engrave1(); } }
module eng_fill() {   // accent fill for the lid engraving (flush with the lid top); with four colours the name is left out
  difference() {
    intersection() { lid_engrave(); translate([-50, -50, z_top - 1.01]) cube([300, 300, 1.01]); }
    translate([oled_win[0], oled_win[2], z_lid - 1]) cube([oled_win[1]-oled_win[0], oled_win[3]-oled_win[2], 10]);
    if (four_col) logo_fill();
  }
}
// fourth colour (Prow, 2026-12-06): the SNOWCRASH name on its own
function logo_cy() = variant == 2 ? 0.4 : 0.5;
module logo_fill() intersection() { logo(logo_cy()); translate([-50, -50, z_top - 1.01]) cube([300, 300, 1.01]); }

// ---- link-cover seat (all variants, functional): flat raised pad round the front link slot; the cover screws onto it ----
seat_t = 1.6;
seat_u = [24, deep_x1]; seat_v = [-18, 8.0];   // 2026-12-05: the cover ends at deep_x1 (right of it the front is shallow, round the OTG port)
lc_scr = [[28.3, 4.6], [41.0, 4.6]];            // (X, Z) of the two M2 x 6 self-tapping cover screws (top edge, above the cable space)
lc_y   = yo0 - seat_t;                          // seat face (Y -4.6)
module link_seat() { on_front(yo0) rplate(seat_u[0], seat_u[1], seat_v[0], seat_v[1], seat_t, 1.0); }
module link_seat_holes() { for (s = lc_scr) translate([s[0], yo0 - seat_t - 1, s[1]]) rotate([-90, 0, 0]) cylinder(d = 1.7, h = seat_t + wall + 1.5, $fn = 16); }

module shell_outer() {
  translate([cav_x0 - wall, cav_y0 - wall, z_bot])
    cube([outer[0], outer[1], z_top - z_bot]);
}
module cavity() {
  translate([cav_x0, cav_y0, z_floor]) cube([cav_x1 - cav_x0, cav_y1 - cav_y0, z_lid - z_floor]);
}
module pod_outer() {
  translate([cav_x1, cav_y0 - wall, z_bot]) cube([pod_x1 + wall - cav_x1, pod_y1 + wall - (cav_y0 - wall), z_top - z_bot]);
}
module pod_cavity() {
  translate([cav_x1 - 0.1, cav_y0, z_floor]) cube([pod_x1 - cav_x1 + 0.1, pod_y1 - cav_y0, z_lid - z_floor]);
}
module openings() {
  for (c = cuts) translate([c[0], c[2], c[4]]) cube([c[1]-c[0], c[3]-c[2], c[5]-c[4]]);
  otg_opening();   // the Zero's USB-C OTG port (stepped: overmould recess + tight slot)
  // FLOOR: battery-sled cable (added 2026-12-04; only with battery = true). J11 (JST PH 6, vertical, carrier underside, board
  // (176.3, 136.0) = housing centre case X 74.5, pins at Y 4-14) points down; the 6-wire lead runs down through this slot to the
  // sled under the case. Fit a grommet or a dab of hot glue as strain relief.
  if (battery) translate([71.8, 3.0, z_bot - 1]) cube([5.5, 11.0, z_floor + 0.5 - z_bot + 1]);
  // RIGHT pod wall: encoder shaft + LEDs (holes run along X)
  translate([pod_x1 - 1, enc[0], enc[1]]) rotate([0, 90, 0]) cylinder(d = enc_hole_d, h = wall + 5, $fn = 48);
  // knob-cap recess: thins the wall to 1.0 mm round the shaft so the shaft clears the outer face
  translate([pod_x1 + 1.0, enc[0], enc[1]]) rotate([0, 90, 0]) cylinder(d = 20, h = wall + 2, $fn = 64);
  for (l = leds) translate([pod_x1 - 1, l[0], l[1]]) rotate([0, 90, 0]) cylinder(d = led_d, h = wall + 5, $fn = 20);
}
module posts() {
  for (h = holes) translate([h[0], h[1], z_floor - 0.01])
    difference() {
      cylinder(d = post_d, h = z_zero_bottom - z_floor, $fn = 40);
      translate([0,0,-1]) cylinder(d = screw_d, h = 50, $fn = 24);
    }
}
module kb_posts() {   // knob board standoffs from the pod inner wall face back to the board front face
  for (h = kb_holes) translate([pod_x1 + 0.01, h[0], h[1]]) rotate([0, -90, 0])
    difference() {
      cylinder(d = 4.0, h = pod_x1 - kb_front + 0.01, $fn = 32);
      translate([0, 0, 1]) cylinder(d = 1.6, h = 20, $fn = 16);   // M2 self-tapping pilot
    }
}
module oled_pads() {  // lid pads clamp the module PCB corners (outside the glass frame)
  for (h = oled_holes) translate([h[0], h[1], oled_pcb_top + 0.1])
    cylinder(d = 3.6, h = z_lid - oled_pcb_top - 0.1 + 0.01, $fn = 24);
}
module screw_holes() {
  for (h = holes) translate([h[0], h[1], z_bot - 1]) {
    cylinder(d = screw_d, h = 30, $fn = 24);
    cylinder(d = head_d, h = head_h + 1, $fn = 32);      // counterbore for the pan head
  }
}
module vents() {   // floor slots under the Zero / hub
  for (i = [0:6]) translate([12 + i*7, 8, z_bot - 1]) cube([3, 18, floor_t + 2]);
}
module whole() {
  difference() {
    union() {
      difference() { union() { shell_outer(); pod_outer(); link_seat(); style_base(); } cavity(); pod_cavity(); }
      zsd_wall();
    }
    lid_engrave();
    link_seat_holes();
    zsd_pocket();
    openings();
    screw_holes();
    vents();
    // lid opening for the OLED
    translate([oled_win[0], oled_win[2], z_lid - 1]) cube([oled_win[1]-oled_win[0], oled_win[3]-oled_win[2], 10]);
  }
  posts();
  kb_posts();
  oled_pads();
}
skirt_t = 1.4; skirt_h = 3.0; skirt_clr = 0.2;
module skirt() {   // lid skirt that slips over the outside of the base wall (locates + holds the lid)
  difference() {
    translate([cav_x0 - wall - skirt_clr - skirt_t, cav_y0 - wall - skirt_clr - skirt_t, z_split - skirt_h])
      cube([outer[0] + 2*(skirt_clr + skirt_t), outer[1] + 2*(skirt_clr + skirt_t), skirt_h + 0.01]);
    translate([cav_x0 - wall - skirt_clr, cav_y0 - wall - skirt_clr, z_split - skirt_h - 1])
      cube([outer[0] + 2*skirt_clr, outer[1] + 2*skirt_clr, skirt_h + 2]);
    openings();
    translate([cav_x1 - 0.1, cav_y0 - wall - 5, z_split - skirt_h - 1]) cube([pod_x1 + wall - cav_x1 + 5, pod_y1 + 2*wall + 5.3 - cav_y0, skirt_h + 2]);   // no skirt across the knob pod
  }
}
// Base = everything below the split, plus the whole left wall (X < slot_x0) up to the top, which forms the outer side of the
// drive slot. (The drive lip and the separate drive stand of 2026-12-05 evening are gone: the drive now stands in the slot.)
module base() {
  difference() {
    union() {
      intersection() { whole(); translate([-50, -50, z_bot - 1]) cube([200, 200, z_split - z_bot + 1]); }
      intersection() { union() { intersection() { whole(); zcut(z_split - 0.01, 60); } lid_style(); } left_zone(); }
    }
    slot_cut(); cover_groove();
  }
}
// Lid tongues close the three tab notches. Since 2026-12-05 each tongue also has side cheeks that come down to just above
// the carrier tab, so the visible opening is the connector shell + 0.3 mm instead of the full tab width.
module sd_tongue() {    // J9 microSD: shell X 21.7..33.7, top Z 1.45 -> opening X 21.4..34.0, Z up to 1.75
  translate([19.85, cav_y1 + 0.05, 1.75]) cube([15.8, wall - 0.05, z_split - 1.75 + 0.01]);
  for (x = [[19.85, 21.4], [34.0, 35.65]]) translate([x[0], cav_y1 + 0.05, 0.1]) cube([x[1] - x[0], wall - 0.05, 1.7]);
}
module usba_tongue() {  // J7 USB-A: shell X 47.6..61.4, top Z 7.9 -> opening X 47.3..61.7, Z up to 8.2
  translate([46.75, cav_y1 + 0.05, 8.2]) cube([15.5, wall - 0.05, z_split - 8.2 + 0.01]);
  for (x = [[46.75, 47.3], [61.7, 62.25]]) translate([x[0], cav_y1 + 0.05, 0.1]) cube([x[1] - x[0], wall - 0.05, 8.15]);
}
module j1_tongue() {    // J1 USB-C power: shell Y 24.6..33.6, top Z 3.2 -> opening Y 24.3..33.9, Z up to 3.5
  translate([cav_x1 + 0.05, 23.45, 3.5]) cube([wall - 0.05, 11.3, z_split - 3.5 + 0.01]);
  for (y = [[23.45, 24.3], [33.9, 34.75]]) translate([cav_x1 + 0.05, y[0], 0.1]) cube([wall - 0.05, y[1] - y[0], 3.45]);
}
module lid() {
  difference() {
    union() { intersection() { whole(); translate([-50, -50, z_split]) cube([200, 200, 50]); } skirt(); sd_tongue(); j1_tongue(); usba_tongue(); lid_style(); guide_wall(); }
    slot_cut(); left_zone(); lid_left_cut();
  }
}


// ===================== battery / UPS compartment (added 2026-12-04) =====================
// part = "base_ups": the base with a battery compartment under the floor; part = "ups_cover": its bottom plate.
// Contents: a 1S2P 21700 pack (max 74 x 44 x 22.3 mm, with its own protection board) lying along X, and the sled board
// (sled_board/snowCrash_Sled, 46 x 21 x 1.6 mm) standing upright at the right-hand end, component side facing the right wall.
// Sled board frame: board x (100..146) -> case Y = x - 100.65 ; board y (100..121) -> case Z = ups_ztop - 0.3 - (y - 100).
ups_h    = 22.5;                 // inside height (21700 cell 21.2-21.7 mm + wrap)
ups_ztop = z_bot;                // compartment ceiling = underside of the case floor (-21)
ups_zbot = ups_ztop - ups_h;     // inside bottom (-43.5)
ups_cov  = 2.0;                  // cover plate thickness
ups_x0 = cav_x0; ups_x1 = pod_x1;            // inside X: -1 .. 90.6 (shrank 2 mm with the pod on 2026-12-04)
ups_y0 = cav_y0; ups_y1 = cav_y1;            // inside Y: -1 .. 46.4
sled_pcb_x0 = 83.3; sled_pcb_t = 1.6;        // sled board back face X, thickness (component face at 84.9; 5.7 mm from the right wall, as before the 2 mm shrink)
sled_face = sled_pcb_x0 + sled_pcb_t;
function sled_y(bx) = bx - 100.65;
function sled_z(by) = ups_ztop - 0.3 - (by - 100);
ups_boss = [[0.8, 0.8], [0.8, 44.6], [88.9, 44.6]];     // M2 x 8 self-tapping screws hold the cover
module ups_walls() {
  difference() {
    translate([ups_x0 - wall, ups_y0 - wall, ups_zbot]) cube([ups_x1 - ups_x0 + 2*wall, ups_y1 - ups_y0 + 2*wall, ups_h + 0.01]);
    translate([ups_x0, ups_y0, ups_zbot - 1]) cube([ups_x1 - ups_x0, ups_y1 - ups_y0, ups_h + 2]);
  }
  // roof over the part of the compartment that sticks out beside the knob pod
  translate([cav_x1 + wall - 0.01, pod_y1 + wall - 0.01, z_bot]) cube([ups_x1 + wall - (cav_x1 + wall) + 0.01, ups_y1 + wall - (pod_y1 + wall) + 0.01, floor_t]);
  // screw bosses
  for (b = ups_boss) translate([b[0], b[1], ups_zbot]) cylinder(d = 5.0, h = ups_h, $fn = 32);
  // ceiling clip: holds the top edge of the sled board (board x 118..129.5, clear of parts)
  translate([sled_pcb_x0 - 1.1, sled_y(118), ups_ztop - 2.0]) cube([sled_pcb_t + 2.2, 11.5, 2.01]);
  ups_style();
}
module ups_style() {   // battery box outer layer, same language as the case above it
  if (style) difference() {
    union() {
      if (variant == 3) { cage3([[ups_zbot, ups_zbot + 2.5], [ups_ztop - 2.5, ups_ztop]], ups_zbot, ups_ztop, true); panels3_ups(); }
      else {
        slab(xo0 - sk_t, xp1 + sk_t, yo0 - sk_t, yo1 + sk_t, ups_zbot, ups_ztop, e_bot, 0);
        if (variant == 2) bumpers2(ups_zbot, ups_ztop, true);
      }
    }
    ups_pockets();
    translate([0, 0, ups_zbot - 2]) linear_extrude(ups_h + 2) ups2d(-0.3);
  }
}
module ups_pockets() {   // recesses round the sled USB-C plug, switch, LEDs and the air slots
  translate([80.4, yo0 - 20, ups_zbot - 1]) cube([12.6, 20.3, sled_z(115.65) + 7.5 - ups_zbot]);
  translate([xp1 - 0.3, sled_y(136.6) - 6, sled_z(104.9) - 3.5]) cube([20, 12, 7]);
  translate([xp1 - 0.3, sled_y(113.2) - 2.5, sled_z(117.6) - 2.2]) cube([20, 5, 6]);
  for (i = [0:5]) translate([9 + i * 10, yo1 - 0.3, ups_ztop - 4.5]) cube([8, 20, 3.6]);
}
module ups_cuts() {
  // FRONT wall: sled USB-C charge port J1 (centre board y 115.65), sized for the plug overmould
  translate([sled_face + 1.6 - 3.8, ups_y0 - wall - 1, ups_zbot - 0.01]) cube([7.6, wall + 2, sled_z(115.65) + 6.5 - ups_zbot]);
  // RIGHT wall: slide switch SW1 (board 136.6, 104.9); recessed, use a fingernail or pen tip
  translate([ups_x1 - 0.5, sled_y(136.6) - 4.5, sled_z(104.9) - 2.0]) cube([wall + 2, 9.0, 4.0]);
  // RIGHT wall: charge / power-good LEDs (board 113.2, 115.9 and 117.6)
  translate([ups_x1 - 0.5, sled_y(113.2) - 1.3, sled_z(117.6) - 1.0]) cube([wall + 2, 2.6, 3.7]);
  // CEILING: cable slot from the sled wire pads up to carrier J11 (the pack must end before X 78)
  translate([78.4, 2.5, ups_ztop - 0.5]) cube([2.5, 12.0, floor_t + 1.5]);
  // slot in the ceiling clip for the board
  translate([sled_pcb_x0 - 0.1, sled_y(118) - 1, ups_ztop - 2.5]) cube([sled_pcb_t + 0.2, 13.5, 2.3]);
  // screw pilots
  for (b = ups_boss) translate([b[0], b[1], ups_zbot - 0.01]) cylinder(d = 1.7, h = 9, $fn = 20);
  // BACK wall: air slots near the ceiling (the floor vents under the Zero open into the compartment)
  for (i = [0:5]) translate([10 + i*10, ups_y1 - 0.5, ups_ztop - 4.0]) cube([6, wall + 2, 2.5]);
}
module base_ups() {
  difference() { union() { base(); ups_walls(); } ups_cuts(); }
}
module ups_cover() {
  difference() {
    union() {
      translate([ups_x0 - wall, ups_y0 - wall, ups_zbot - ups_cov]) cube([ups_x1 - ups_x0 + 2*wall, ups_y1 - ups_y0 + 2*wall, ups_cov]);
      // locating lip inside the walls
      difference() {
        translate([ups_x0 + 0.25, ups_y0 + 0.25, ups_zbot - 0.01]) cube([ups_x1 - ups_x0 - 0.5, ups_y1 - ups_y0 - 0.5, 1.2]);
        translate([ups_x0 + 1.45, ups_y0 + 1.45, ups_zbot - 1]) cube([ups_x1 - ups_x0 - 2.9, ups_y1 - ups_y0 - 2.9, 4]);
        for (b = ups_boss) translate([b[0], b[1], ups_zbot - 1]) cylinder(d = 5.8, h = 4, $fn = 32);
        translate([sled_pcb_x0 - 4, ups_y0, ups_zbot - 1]) cube([12, 12, 4]);     // clear of the USB-C port
      }
      // bottom clip for the sled board (board x 109.5..118, clear of parts)
      translate([sled_pcb_x0 - 1.1, sled_y(109.5), ups_zbot - 0.01]) cube([sled_pcb_t + 2.2, 8.5, 1.6]);
    }
    translate([sled_pcb_x0 - 0.1, sled_y(109.5) - 1, ups_zbot + 0.4]) cube([sled_pcb_t + 0.2, 10.5, 2]);
    for (b = ups_boss) translate([b[0], b[1], ups_zbot - ups_cov - 1]) { cylinder(d = 2.4, h = 10, $fn = 20); cylinder(d = 4.4, h = 1 + 1.0, $fn = 24); }
  }
}

// ===================== link cover (2026-12-05; reshaped the same evening) =====================
// Covers the USB-C link between carrier J4 and the Zero's USB 3 port. It is the middle section of the variant's front
// feature (variant 1 chin, variant 2 bumper bar, variant 3 framed block), so it no longer sticks out on its own.
// It sits on the link seat (flat back face at Y -4.6, print it back-face down) and is held by two M2 x 6 self-tapping
// screws in counterbores from the front.
module link_cover() {
  difference() {
    if (variant == 3) cbox(seat_u[0] + 0.2, seat_u[1] - 0.2, lc_face, lc_y, seat_v[0] + 0.2, seat_v[1] - 0.2, 1.6);
    else intersection() { style_all(); cover_zone(0.2); }
    translate([lc_in[0], lc_face + lc_w, lc_in[2]]) cube([lc_in[1] - lc_in[0], lc_y - lc_face - lc_w + 0.01, lc_in[3] - lc_in[2]]);   // cable space
    for (s = lc_scr) {
      translate([s[0], lc_y + 0.1, s[1]]) rotate([90, 0, 0]) cylinder(d = 2.4, h = 30, $fn = 20);
      translate([s[0], lc_y - 2.0, s[1]]) rotate([90, 0, 0]) cylinder(d = 4.4, h = 30, $fn = 24);    // counterbore, 2 mm left under the head
    }
    if (variant == 3) emblem3();
  }
}

// ===================== two-colour version: body + accent (2026-12-05, colours per variant since the restyle) =====================
// Export <part>_body and <part>_accent and load them together as one multi-material object (Bambu AMS / Prusa MMU etc.).
// They share faces but do not overlap. Single-colour printer: print the plain part in the body colour.
// Suggested filaments: 1 gunmetal grey + safety orange, 2 olive drab + coyote tan, 3 white + cobalt blue.
module knob_marker() { intersection() { translate([0, -(knob_d/2 - 1.2), knob_h - 0.6]) cube([1.0, 3, 1.3], center = true); cylinder(d = knob_d, h = knob_h, $fn = 96); } }
// ===================== printed knob for the Alps EC11N1524402 — added 2026-12-04, halved 2026-12-06 =====================
// Local Z runs along the shaft, 0 = knob underside. In the case it sits at X = knob_x0 (0.6 mm above the recess floor).
// Shaft geometry (from the pod wall face pod_x1 = the encoder's mounting face): M7 bushing 5 mm, flat (D) on the last 7 mm,
// tip at 15 mm as supplied. 2026-12-06: the knob is half as long (7.6 mm, ~7.2 mm proud of the case face instead of ~14.8).
// That needs the shaft CUT to enc_cut = 8.0 mm from the mounting face, i.e. 3.0 mm left beyond the end of the threaded
// bushing. The cut removes the D flat, so the knob clamps the round stub with an M2 x 3 grub screw (set screw) from the side.
// Under the skirt: a pocket for the M7 nut + washer and the bushing, with >= 0.8 mm left for the 0.5 mm push travel.
// Print it standing on its top face, 0.12-0.16 mm layers; the bore is 6.1 mm (clearance), the grub screw threads into
// the 1.7 mm hole (or tap it M2).
knob_d = 15; knob_top_t = 1.2;
knob_x0 = pod_x1 + 1.6;                         // knob underside (92.2): recess floor is pod_x1 + 1.0
enc_bush_l = 5; enc_shaft_l = 15; enc_flat_l = 7;
enc_cut = 8.0;                                  // shaft length after cutting, from the mounting face
knob_h = pod_x1 + enc_cut + 0.2 + knob_top_t - knob_x0;   // 7.8 mm tall, ~7.2 mm proud of the case face
module knob() {
  nut_top  = pod_x1 + 1.0 + 0.5 + 2.0 - knob_x0;             // washer 0.5 + nut 2.0 on the recess floor
  bush_top = pod_x1 + enc_bush_l - knob_x0;
  bore_top = pod_x1 + enc_cut + 0.2 - knob_x0;
  screw_z  = (bush_top + 0.8 + bore_top) / 2;                // grub screw in the middle of the gripped stub
  difference() {
    union() {
      cylinder(d = knob_d, h = knob_h, $fn = 96);
      for (i = [0:23]) rotate([0, 0, i * 15]) translate([knob_d/2, 0, 0.8]) cylinder(d = 0.9, h = knob_h - 1.6, $fn = 12);   // grip ribs
    }
    translate([0, 0, -0.01]) cylinder(d = 12.6, h = nut_top + 0.8, $fn = 64);           // nut + washer pocket (nut 10 mm AF)
    translate([0, 0, -0.01]) cylinder(d = 7.8, h = bush_top + 0.8, $fn = 48);           // bushing pocket
    translate([0, 0, -0.01]) cylinder(d = 6.1, h = bore_top, $fn = 48);                 // round bore for the cut shaft stub
    translate([0, 0, screw_z]) rotate([-90, 0, 0]) cylinder(d = 1.7, h = knob_d, $fn = 16);   // M2 grub screw, opposite the marker
    translate([0, -(knob_d/2 - 1.2), knob_h - 0.6]) cube([1.0, 3, 1.3], center = true);  // marker notch on top
  }
}

if (part == "base") base();
else if (part == "lid") lid();
else if (part == "base_ups") base_ups();
else if (part == "ups_cover") ups_cover();
else if (part == "link_cover") link_cover();
else if (part == "slot_cover") slot_cover();
else if (part == "knob") knob();
else if (part == "base_body")          difference()   { base(); all_zones(); }
else if (part == "base_accent")        intersection() { base(); accent_zone(); }
else if (part == "base_accent2")       intersection() { base(); accent2_zone(); }
else if (part == "base_ups_body")      difference()   { base_ups(); all_zones(); }
else if (part == "base_ups_accent")    intersection() { base_ups(); accent_zone(); }
else if (part == "base_ups_accent2")   intersection() { base_ups(); accent2_zone(); }
else if (part == "lid_body")           difference()   { lid(); all_zones(); }
else if (part == "lid_accent")         union() { intersection() { lid(); accent_zone(); } if (!three_col) eng_fill(); }
else if (part == "lid_accent2")        eng_fill();
else if (part == "lid_accent3")        { if (four_col) logo_fill(); }
else if (part == "link_cover_body")    difference()   { link_cover(); all_zones(); }
else if (part == "link_cover_accent")  union() { intersection() { link_cover(); accent_zone(); } if (variant == 3 && !three_col) emblem3(); }
else if (part == "link_cover_accent2") { if (variant == 3) emblem3(); }
else if (part == "ups_cover_body")     ups_cover();
else if (part == "knob_body")          knob();
else if (part == "knob_accent")        knob_marker();
else if (part == "colour_preview") {
  bc = body_col(); ac = acc_col(); a2 = three_col ? acc2_col() : acc_col();
  color(bc) difference() { if (battery) base_ups(); else base(); all_zones(); }
  color(ac) intersection() { if (battery) base_ups(); else base(); accent_zone(); }
  color(a2) intersection() { if (battery) base_ups(); else base(); accent2_zone(); }
  translate([0, 0, lift]) { color(bc) difference() { lid(); all_zones(); } color(ac) intersection() { lid(); accent_zone(); } color(a2) eng_fill(); if (four_col) color(acc3_col_v1) logo_fill(); }
  translate([0, -lift, 0]) { color(bc) difference() { link_cover(); all_zones(); } color(ac) intersection() { link_cover(); accent_zone(); } if (variant == 3) color(a2) emblem3(); }
  if (battery) color(bc) translate([0, 0, -lift]) ups_cover();
}
else if (part == "all_ups") { base_ups(); translate([0, 0, 12]) lid(); translate([0, 0, -8]) ups_cover(); translate([0, -8, 0]) link_cover(); }
else { base(); translate([0, 0, 12]) lid(); translate([0, -8, 0]) link_cover(); }
