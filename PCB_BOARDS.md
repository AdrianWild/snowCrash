# snowCrash: where each PCB lives

Every KiCad project (KiCad 10) is in the **`pcb/`** folder.

| Board | KiCad project (open this) | Order files | What it is |
|---|---|---|---|
| **Main carrier** | `pcb/snowCrash.kicad_pro` | `fab/main/` | 4-layer carrier: USB 3 hub, SATA bridge, microSD reader, power |
| **UI board** | `pcb/ui_board/snowCrash_UI.kicad_pro` | `fab/ui/` | 2-layer board on top of the carrier: OLED header, pull-ups, knob cable socket |
| **Knob board** | `pcb/knob_board/snowCrash_Knob.kicad_pro` | `fab/knob/` | Small upright board in the side pod: Alps EC11N1524402 encoder (15 mm shaft) + 3 status LEDs |

Each `fab/` folder holds a Gerber + drill zip, a BOM and a pick-and-place (CPL) file in PCBWay's format.

`pcb/lib/` holds the custom symbols, footprints and 3D models shared by all three boards. Keep everything in `pcb/` together: the boards find `lib/` by relative path. Some manufacturer 3D models are not included; see "Third-party 3D models" in `README.md`.

Design summary: `docs/DESIGN.md`. Assembly guide: `docs/snowCrash_assembly_guide.html`. Bring-up: `docs/BRINGUP.md`.
