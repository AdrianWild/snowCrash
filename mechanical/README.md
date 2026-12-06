# snowCrash case: printing and assembly hardware

<p align="center"><img src="../docs/renders/assembly_front.png" alt="The Frame case" width="600"></p>

The case is fully parametric OpenSCAD (`snowCrash_case.scad`). The STLs in this folder are the chosen **"Frame"** style.

## Files to print
| File | Qty | Orientation | Notes |
|---|---|---|---|
| `snowCrash_case_base.stl` | 1 | as exported (floor down) | Includes the full-height left wall of the drive slot; no supports needed |
| `snowCrash_case_lid.stl` | 1 | top face down | The lid slips over the base on a skirt; no screws. Its left edge carries the drive guide wall |
| `snowCrash_case_link_cover.stl` | 1 | back face down | Covers the internal USB-C link; 2 × M2 × 6 screws |
| `snowCrash_case_slot_cover.stl` | 1 | flat | 0.8 mm plate under the drive slot, with a window for the SATA connector. It hides the carrier board when no drive is fitted. Print in the body colour |
| `snowCrash_knob.stl` | 1 | top face down | Half-length knob (7.8 mm, sticks out about 7 mm). Before fitting it, **cut the encoder shaft to 8.0 mm from the encoder's mounting face** (3.0 mm left past the end of the threaded bushing) with a fine saw or cutting disc and deburr it. The cut removes the shaft's D flat, so the knob clamps the round stub with an M2 grub screw. 0.12–0.16 mm layers |

**Colours (Frame):** matte black body, gunmetal grey frame, white details.

**Decoration (Frame):** taken from the Blade Runner films rather than any logo: stepped "ziggurat" corner brackets round the screen (the Tyrell pyramid), a graduated readout scale above it (the Voight-Kampff and Esper machines), a small stepped pyramid on the knob pod, and three italic livery stripes on the link cover (the police Spinner). All are engraved 0.6–0.8 mm and fill with the details colour, like the name.

**Name plate:** "SNOWCRASH" is engraved under the screen on the lid (all three styles), in the case's own lettering, drawn in the manner of the 1982 Blade Runner poster title (heavy italic capitals, slot counters, one horizontal cut through every letter): 52 × 4.5 mm, 0.77 mm counters, 0.5 mm cut, 0.6 mm deep. On a multi-colour print it fills with the details colour (white on Frame); on a single-colour print it stays a plain engraving.
- On a multi-material printer, load the three files of each part from `two_colour/` as one object: `_body` black, `_accent` grey, `_accent2` white.
- For two colours, set `three_col = false` in `snowCrash_case.scad` and re-export; the white parts then print grey.
- On a single-colour printer, print the plain STLs above.

**Material:** PETG or PLA, 0.2 mm layers, 3 walls. The thin features (USB-C lip 0.5 mm, port-tongue cheeks 0.55–0.85 mm) need a 0.4 mm nozzle.

## Hardware
| Part | Qty | Where |
|---|---|---|
| M2.5 × 14 pan-head screw | 4 | Up through the case floor into the Zero 3W's posts and the carrier's 10 mm standoffs |
| M2 × 6 self-tapping screw | 2 | Link cover (top edge) |
| M2 self-tapping screw, about 5 mm | 2 | Knob board into the pod posts |
| M2 × 3 grub (set) screw | 1 | Clamps the knob on the cut encoder shaft; it threads into the knob's 1.7 mm side hole (or tap it M2) |
| M2 screw, about 4 mm | 3 | UI board onto the carrier's SMT standoffs H5–H7 |
| M2.5 × 5 standoff + screw | 1 | OLED module corner (H4) |
| M7 nut + washer | 1 | Locks the encoder bushing to the pod wall (inside the knob recess) |
| Short FPC USB-C ↔ USB-C link | 1 | Carrier J4 ↔ the Zero's USB 3 port. It must fit 13 mm in front of the board edge (plug + paddle ≤ 8 mm). |
| 14-way JST-SH cable, 30–50 mm | 1 | UI J3 ↔ knob board J1 (UI pin n ↔ knob pin 15−n) |

## What the case does
- **Top left:** the drive slot. J5 is a vertical SATA receptacle, so a 2.5" drive plugs in from the top, connector end down, PCB side facing the left wall, and stands upright.
  - The slot (about 10.6 × 70 mm for 9.5 mm drives, 0.55 mm clearance each side) runs between two bearing strips on the base's full-height left wall and a 1 mm guide wall on the lid edge, so the drive cannot tip. J5 only carries its weight.
  - The drive does not sit on top of J5: the connector body goes 4.6 mm into the drive's connector cavity, so the drive's end face is 4.4 mm above the carrier.
  - A cover plate lies under the slot, 0.7 mm below the drive end, with a window for J5 only, so the carrier is not visible in the empty slot. Fit it after the carrier and before the lid: tilt it, push its left edge into the groove in the left wall, lay it on the lowered front and back walls, then the lid's guide wall holds its right edge down. If a drive is pushed down hard it lands on this plate and the walls under it. The drive sticks out about 14 mm past the back and stands about 86 mm above the lid.
  - `drive_max_h`: 9.5 (default) or 7 for a snugger fit with 7 mm drives. 12.5 / 15 mm drives no longer fit.
- **Left, low down:** the opening at the bottom of the left wall, under the SATA connector, is for the Zero's own microSD card (its boot card). The Zero sits under the carrier with its card slot at that edge, so the wall steps in there and leaves a pocket open from below, with a finger notch.
- **Back:** microSD and USB-A openings, each the connector shell + 0.3 mm.
- **Right:** USB-C power, then the knob pod with the knob and 3 LEDs.
- **Front:** the faceplate and link cover on the left. To the right, the Zero's own USB-C port (OTG, USB 2.0) sits behind a stepped opening: a shallow recess for the plug body and a 9.6 × 4 mm slot.
  - ⚠ Use a data-only cable, or have snowCrash unpowered, when connecting a PC there. Never plug a charger in.

## Regenerating the STLs
- Open `snowCrash_case.scad` in OpenSCAD, keep `variant = 3` (Frame), set `part` (`base`, `lid`, `link_cover`, `slot_cover`, `knob`), render (F6) and export STL.
- Useful parameters at the top of `snowCrash_case.scad`:
  - `drive_max_h` (7 or 9.5), `three_col`;
  - `link_reach`: link space; set 18 for a round cable with moulded plugs;
  - `deep_x1`, `cg_r`: front split position and corner radius.
- `snowCrash_assembly.scad` shows the boards, case and an optional upright drive (`show_drive`, `drive_h`, `case_look = "colour"` or `"xray"`, `explode`).

## Not yet test-printed
Check on the first print:
- a real USB-C plug seats fully through the 0.5 mm lip;
- the link-cover and lid fit, including the lid's port tongues;
- plug clearance in the recesses;
- the drive slot with a real drive: it must slide in freely and mate fully with J5;
- the slot cover: it tilts into the wall groove, lies flat, and the drive still mates fully above it;
- the knob on the cut shaft: the grub screw holds it, and pressing the knob still clicks the encoder's push switch.
