# snowCrash documentation

| Document | What it covers |
|---|---|
| [`DESIGN.md`](DESIGN.md) | The design: boards, block diagram, ports, Zero 3W pin map, firmware hooks, case, rule-check status and known risks |
| [`ERASE_CAPABILITY.md`](ERASE_CAPABILITY.md) | What it can erase, how, how long it takes, the SATA-bridge Secure Erase question, drive power, suggested software |
| [`BRINGUP.md`](BRINGUP.md) | Staged bring-up and troubleshooting of a new board, including safe use of the Zero's USB-C port |
| [`snowCrash_assembly_guide.html`](snowCrash_assembly_guide.html) | Illustrated assembly guide (download and open in a browser) |
| [`../mechanical/README.md`](../mechanical/README.md) | Printing the case, hardware list |
| [`../PCB_BOARDS.md`](../PCB_BOARDS.md) | Where each KiCad project and its order files live |

## Drawings
- `schematic_main.pdf` (main carrier, all sheets), `schematic_ui.pdf`, `schematic_knob.pdf`.
- `assembly_top.pdf`, `assembly_bottom.pdf`: part placement on the main carrier (bottom is mirrored, as seen from below).

## Pictures
- `renders/`: raytraced by KiCad from the real layouts and part models. `main_*`, `ui_*` and `knob_*` show single boards; `assembly_*` shows the whole device with the case; `assembly_ssd_*` adds a generic 7 mm 2.5" SSD in the drive slot.
- `case_variants/`: the case as a tumbling GIF (each frame raytraced by KiCad, so the underside shows too) and four OpenSCAD stills.
