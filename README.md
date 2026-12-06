# snowCrash: a portable secure-media eraser

<p align="center"><img src="docs/renders/assembly_front.png" alt="snowCrash in its black and grey case, raytraced in KiCad" width="720"></p>

snowCrash is a pocket-sized box for wiping storage media without a PC. Stand a 2.5" SATA SSD or hard drive in the slot on top, plug a microSD card or USB stick into the back, pick the target and method on the OLED with the knob, and hold to confirm.

Inside is a **Radxa Zero 3W** (RK3566, eMMC) on a custom carrier board with a USB 3 hub, a USB-SATA bridge and an SD reader. Everything sits in a 3D-printed, mecha-style case.

> **Status: design complete, not yet built.** All three PCBs are routed and rule-checked, and the case is ready to print. Nothing has been manufactured, printed or tested yet. Read [Known risks](#known-risks) before ordering anything.

| | |
|---|---|
| ![Assembly, case translucent](docs/renders/assembly_xray.png) | ![Board stack](docs/renders/assembly_boards.png) |
| Case shown translucent | The board stack |
| ![Main carrier, top](docs/renders/main_top_iso.png) | ![Case, knob side](docs/renders/assembly_knob_side.png) |
| Main carrier with the Zero 3W underneath | Knob side: rotary encoder + 3 status LEDs |
| ![With a 2.5" SSD plugged in](docs/renders/assembly_ssd_front.png) | ![SSD from the back](docs/renders/assembly_ssd_back.png) |
| A 2.5" SSD standing in the top slot | From the back: the drive overhangs about 14 mm |

<p align="center"><img src="docs/case_variants/v3_rotate.gif" alt="The case tumbling, raytraced in KiCad" width="480"></p>

## What it does
| Target | Where it plugs in | Erase methods |
|---|---|---|
| 2.5" SATA SSD / HDD (7 or 9.5 mm) | Top-left slot: the drive stands upright in a vertical SATA connector | ATA Secure Erase / Sanitize *(unproven through the bridge, see below)*, TRIM, verified overwrite |
| microSD | Back slot (USB 3 reader), or the Zero's own slot | Overwrite; discard + overwrite in the Zero's slot |
| USB sticks and USB drives | Back USB-A 3.0 port | Overwrite (ATA commands if the drive's own bridge passes them) |
| 3.5" drives | Through a powered USB-SATA dock on the USB-A port | As USB drives |

Rough times: a 1 TB SSD overwrite takes about 50 minutes, and a 1 TB 2.5" HDD about 2.5–3.5 hours. The full assessment, with timings and bench tests, is in [`docs/ERASE_CAPABILITY.md`](docs/ERASE_CAPABILITY.md).

## Hardware at a glance
- **Computer:** Radxa Zero 3W (RK3566, eMMC boot), mounted under the carrier.
- **Main carrier** (4 layers, 80 × 45 mm):
  - USB5744 USB 3 hub;
  - JMS578 USB-SATA bridge (UASP);
  - GL3224 microSD reader;
  - USB-A 3.0 port with a power switch;
  - power: 5 V eFuse, an ideal diode in the Zero's feed, and 3.3 V / 1.2 V supplies.
- **UI board:** a 2.42" 128×64 SSD1309 OLED on I2C.
- **Knob board:** Alps EC11 rotary encoder with push, plus 3 status LEDs (status, SATA, SD).
- **Power:** USB-C, 5 V / 3 A. Use a 5.1 V supply for hard drives.
- **Case:** 112 × 67 × 40 mm (the knob adds about 7 mm), printed in matte black, gunmetal grey and white, with **SNOWCRASH** engraved under the screen in Blade Runner-style lettering and Blade Runner-inspired lid and cover details. The knob is a short printed cap (the encoder shaft is cut to 8 mm). A plugged-in drive stands about 86 mm above the lid.

The architecture, pinouts and design decisions are in [`docs/DESIGN.md`](docs/DESIGN.md).

## Repository layout
| Folder | Contents |
|---|---|
| [`pcb/`](pcb/) | KiCad 10 projects: main carrier (`snowCrash.kicad_pro`), `ui_board/`, `knob_board/`, shared library `lib/`. See [`PCB_BOARDS.md`](PCB_BOARDS.md) |
| [`fab/`](fab/) | Order files for each board: Gerber + drill zip, BOM, pick-and-place |
| [`mechanical/`](mechanical/) | OpenSCAD case source, print-ready STLs and multi-colour sets. See [`mechanical/README.md`](mechanical/README.md) |
| [`docs/`](docs/) | Design, erase assessment, bring-up guide, schematics (PDF), renders and the [assembly guide](docs/snowCrash_assembly_guide.html). See [`docs/README.md`](docs/README.md) |

## Building one
1. **Read [Known risks](#known-risks)** and do the SATA-bridge bench test first.
2. **Order the boards.** The order files are in `fab/main`, `fab/ui` and `fab/knob`. The main carrier is 4 layers with fine-pitch QFNs, so assembly by the fab house is recommended.
3. **Buy the off-board parts:**
   - Radxa Zero 3W;
   - a 2.42" SSD1309 OLED module (set to I2C);
   - a short **flat-ribbon (FPC) USB-C to USB-C link**, plug + paddle ≤ 8 mm;
   - a 14-way JST-SH cable, 30–50 mm;
   - an M7 nut + washer for the encoder;
   - screws: see `mechanical/README.md`.
4. **Print the case** (Frame variant, matte black / gunmetal grey / white). See `mechanical/README.md` for files, orientation and supports.
5. **Assemble** using the [assembly guide](docs/snowCrash_assembly_guide.html).
6. **Bring it up in stages** with [`docs/BRINGUP.md`](docs/BRINGUP.md): pre-power resistance checks, current-limited first power, then each function.

## Known risks
- **ATA Secure Erase through the JMS578 bridge is unproven.** One community report says it fails and leaves the drive locked, and no bridge vendor documents support. Bench-test USB-SATA adapters with candidate chips (JMS578, JMS580, ASM1051E family) before ordering the main board. Overwrite-based wiping is unaffected.
- **HDD spin-up voltage:** use a 5.1 V supply and check that at least 4.75 V reaches the drive.
- **The Zero's own USB-C port** (OTG, USB 2.0) is reachable through the front for flashing or a console. Use a **data-only cable**, or have snowCrash unpowered, when connecting a PC, and never plug a charger into it.
- **The JMS578's SPI flash ships blank;** programming it over USB on the first board is unproven.
- **USB 3 signal integrity, small vias, the Zero's 1.5 A ideal diode:** see "Known risks" in `docs/DESIGN.md`.
- **Case fits** (USB-C slot, link cover, lid, drive slot) haven't been test-printed.
- **The vertical SATA connector J5** (Lian Xin XUTS-2218-0127) was checked against the manufacturer's drawing and the SATA standard (see `docs/DESIGN.md`); its 3D model is a stand-in.
- **Software:** the eraser front end isn't written yet. The suggested stack (Debian/Armbian, `hdparm`, `sg3_utils`, `nwipe`, `blkdiscard`, `smartctl`) and the hardware hooks are in `docs/ERASE_CAPABILITY.md` and `docs/DESIGN.md`.

## Renders
The pictures above are raytraced by KiCad from the real board layouts and part models, with the printed case added as 3D models.

## Third-party 3D models
Some part models in `pcb/lib/3dmodels/` come from manufacturers and are **not included in this repository**:

| File | Source |
|---|---|
| `Radxa_Zero_3W.step` | Radxa (Zero 3W documentation) |
| `EC11E18244AU.stp` | Alps Alpine product page |
| `20021121-00020C4LF.stp`, `20021321-00020C4LF.stp` | Amphenol (Minitek127) |
| `Molex_104031-0811_SamacSys.stp` | Molex / SamacSys |

Download them into `pcb/lib/3dmodels/` under those names to see them in KiCad's 3D viewer. The boards, Gerbers and order files don't depend on them.

## License
snowCrash: portable secure-media eraser
Copyright (c) 2026 the snowCrash authors

This project (KiCad schematics and PCB layouts, footprint and symbol libraries,
Gerber and fabrication files, OpenSCAD sources and STL print files, renders,
images and documentation) is licensed under the

    Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International
    License (CC BY-NC-SA 4.0)
    https://creativecommons.org/licenses/by-nc-sa/4.0/

In short (the legal code below is what applies):
  - Attribution: credit the snowCrash project and link to this repository.
  - NonCommercial: you may not use this material, or products made from it,
    for commercial purposes.
  - ShareAlike: if you remix, transform or build on this material, you must
    share your version under the same license.

Commercial use (for example selling boards, kits, cases or finished units)
needs separate permission. Open an issue on this repository to ask.

Third-party material is not covered by this license: manufacturer 3D models
(not included in this repository, see README.md), datasheets, and the KiCad
standard libraries keep their own licenses.

=======================================================================

Attribution-NonCommercial-ShareAlike 4.0 International

=======================================================================

Creative Commons Corporation ("Creative Commons") is not a law firm and
does not provide legal services or legal advice. Distribution of
Creative Commons public licenses does not create a lawyer-client or
other relationship. Creative Commons makes its licenses and related
information available on an "as-is" basis. Creative Commons gives no
warranties regarding its licenses, any material licensed under their
terms and conditions, or any related information. Creative Commons
disclaims all liability for damages resulting from their use to the
fullest extent possible.

Using Creative Commons Public Licenses

Creative Commons public licenses provide a standard set of terms and
conditions that creators and other rights holders may use to share
original works of authorship and other material subject to copyright
and certain other rights specified in the public license below. The
following considerations are for informational purposes only, are not
exhaustive, and do not form part of our licenses.

     Considerations for licensors: Our public licenses are
     intended for use by those authorized to give the public
     permission to use material in ways otherwise restricted by
     copyright and certain other rights. Our licenses are
     irrevocable. Licensors should read and understand the terms
     and conditions of the license they choose before applying it.
     Licensors should also secure all rights necessary before
     applying our licenses so that the public can reuse the
     material as expected. Licensors should clearly mark any
     material not subject to the license. This includes other CC-
     licensed material, or material used under an exception or
     limitation to copyright. More considerations for licensors:
    wiki.creativecommons.org/Considerations_for_licensors

     Considerations for the public: By using one of our public
     licenses, a licensor grants the public permission to use the
     licensed material under specified terms and conditions. If
     the licensor's permission is not necessary for any reason--for
     example, because of any applicable exception or limitation to
     copyright--then that use is not regulated by the license. Our
     licenses grant only permissions under copyright and certain
     other rights that a licensor has authority to grant. Use of
     the licensed material may still be restricted for other
     reasons, including because others have copyright or other
     rights in the material. A licensor may make special requests,
     such as asking that all changes be marked or described.
     Although not required by our licenses, you are encouraged to
     respect those requests where reasonable. More considerations
     for the public:
    wiki.creativecommons.org/Considerations_for_licensees

=======================================================================

Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International
Public License

By exercising the Licensed Rights (defined below), You accept and agree
to be bound by the terms and conditions of this Creative Commons
Attribution-NonCommercial-ShareAlike 4.0 International Public License
("Public License"). To the extent this Public License may be
interpreted as a contract, You are granted the Licensed Rights in
consideration of Your acceptance of these terms and conditions, and the
Licensor grants You such rights in consideration of benefits the
Licensor receives from making the Licensed Material available under
these terms and conditions.
