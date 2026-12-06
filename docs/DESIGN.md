# snowCrash design

snowCrash is a portable media eraser built around a **Radxa Zero 3W** (RK3566, eMMC boot) on a custom carrier board. This document describes the current design (rev A).

## Boards
KiCad 10 projects are in `pcb/`, and order files are in `fab/`. See `PCB_BOARDS.md`.

| Board | What it carries |
|---|---|
| **Main carrier**, 4 layers, 80 × 45 mm plus 4 edge tabs | USB5744 USB 3 hub, JMS578 USB-SATA bridge, GL3224 microSD reader, power path, all external ports except the knob |
| **UI board**, 2 layers, above the carrier | 2.42" 128×64 SSD1309 OLED module (I2C), pull-ups, OLED reset RC, 14-way JST-SH socket to the knob board. Linked to the carrier by a Minitek127 2×10 header (UI J1 ↔ carrier J10) on 6 mm standoffs |
| **Knob board**, upright in the right-hand pod | Alps EC11N1524402 encoder with push (15 mm D shaft, cut to 8 mm for the half-length knob) and 3 LEDs (status green, SATA yellow, SD orange). Flat 14-way JST-SH cable: UI pin n ↔ knob pin 15−n |

**Stack** (Z = 0 at the carrier top): the Zero 3W hangs under the carrier on a 2×20 SMD socket and 4 × 10 mm standoffs (Zero top at −11.6). Then the carrier at −1.6…0, the UI board at 6.0…7.6, the OLED PCB at 12.6…13.8 (glass ≈ 16.7), and the lid underside at 17.0.

## Block diagram
```
USB-C J1 (5 V / 3 A) ─► TVS D1 ─► eFuse U19 (TPS259472) ─► power mux U21 (TPS2121) ─► VCC_5V
   VCC_5V ─┬─► LM66100 ideal diode U20 ─► Zero 3W (header pins 2/4)
           ├─► TPS563201 U15 ─► VCC_3V3
           ├─► TPS563201 U2  ─► VCC_1V2 (hub core)
           ├─► SY6280 U5 (SATA_PWR_EN) ─► SATA drive 5 V (J5 P7–P9)
           └─► SY6280 U8 (hub port power) ─► USB-A VBUS (J7)

Zero 3W USB 3 port ══ short FPC USB-C link ══► J4 ─► USB5744 hub U3
   DN1 ─► JMS578 U4 (+ SPI flash U16) ─► vertical SATA J5
   DN2 ─► GL3224 U6 ─► microSD J9
   DN3 ─► USB-A 3.0 J7
```
- **J11 and the mux U21:** J11 is a battery input for an optional battery board, which is not part of this build. U21 stays fitted. With nothing on J11, U21 runs from USB.
- **J4** wires one SuperSpeed lane only. If the link cable is flipped at the carrier, the link falls back to USB 2.0.
- **Hub pair polarity:** the hub deliberately swaps P/N on DN3 and DN4 to avoid crossovers; USB 3 receivers correct lane polarity automatically. Do not "fix" them.

## Ports
| Where | Port |
|---|---|
| Top left | **SATA J5**, a vertical receptacle (Lian Xin XUTS-2218-0127, LCSC C19193804) on a tab at the left edge. A 2.5" drive (7 or 9.5 mm) plugs in from the top, connector end down, and stands upright in a slot in the case. |
| Left, low | The Zero's own microSD slot, reachable through a pocket in the wall |
| Back | microSD J9 (Molex 104031-0811) and USB-A 3.0 J7 |
| Right | USB-C power J1, and the knob pod with knob and 3 LEDs |
| Front | Link cover over the internal USB-C link (J4 ↔ Zero). The Zero's own USB-C OTG port (USB 2.0) is exposed through a stepped opening. |

**Zero OTG port and power.**
- The carrier feeds the Zero through U20, so a PC on the OTG port can power the Zero but not the carrier.
- The carrier can still drive 5 V into a PC through the Zero's VBUS. Use a **data-only cable**, or keep snowCrash unpowered, when connecting a PC. Never plug a charger into it.

## Zero 3W header (from the board)
| Pin | Net | Use |
|---|---|---|
| 2, 4 | ZERO_5V | 5 V from the carrier (through U20) |
| 3 / 5 | OLED_SDA / OLED_SCL | I2C3 to the OLED (the Zero has pull-ups) |
| 8 / 10 | DBG_TX / DBG_RX | UART2 debug console (1500000 8N1), test pads |
| 11 / 13 | ENC_A / ENC_B | Encoder |
| 15 | BTN_PUSH | Encoder push |
| 16, 18, 22, 29 | BTN_UP / LEFT / DOWN / RIGHT | Unused, held high |
| 12 | LED_STATUS | Status LED |
| 7 | BUZZER_PWM | Unused (no buzzer fitted) |
| 31 | SATA_PWR_EN | Drive 5 V on/off (100 k pull-down: off by default) |
| 32 | HUB_RESET_N | Hub reset |
| 35 / 37 / 36 | BAT_SDA / BAT_SCL / PWR_ON_BATT_N | Battery board link on J11 (unused in this build) |
| 6, 9, 14, 20, 25, 30, 34, 39 | GND | |
| others | — | Not connected; pins 1 and 17 (3.3 V out) are deliberately left open |

**Zero 3W mechanics** (Radxa v1.11 DXF): 65.0 × 30.0 mm, mounting holes Ø2.82 mm. The USB 3 host port is the middle USB-C (J4 is aligned to it). The microSD slot is on the underside at the short edge.

## Firmware hooks
- Encoder: `rotary-encoder` overlay, `steps-per-period = <2>`; push = key.
- OLED on I2C3 (pins 3/5). Set the OLED module to I2C mode with its resistor jumpers.
- SATA drive power: pin 31.
- USB-A port power: hub port-power control (`uhubctl`).
- JMS578 firmware: the SPI flash U16 ships blank. Program it over USB on first bring-up (see `BRINGUP.md`).
- Use a deliberate confirm (hold-to-confirm) before any erase.

What it can erase and how: `ERASE_CAPABILITY.md`.

## SATA connector J5
- **Footprint:** `SecureEraser:SATA_LianXin_XUTS-2218-0127_Vertical`. It has 22 pads at 1.27 mm pitch, a 31.75 mm row span, 6.35 mm between S7 and P1, and two plated Ø1.6 mm pegs to GND. It was checked against the manufacturer's drawing; the 3D model is a stand-in.
- **Pin order:** S1 is at the outer end of the 7-pad signal group. S2/S3 = A+/A−, S5/S6 = B−/B+, P7–P9 = 5 V, P4–P6/P10/P12 = GND.
- **Orientation:** only one orientation mates. The drive's PCB (bottom) face is toward the left wall.
- **Mated position:** the connector body goes 4.6 mm into the drive's connector cavity, so the drive's end face sits 4.4 mm above the carrier.

## Case
Source: `mechanical/snowCrash_case.scad`, style **"Frame"**. Print files, hardware and settings: `mechanical/README.md`.

- **Outside:** a cage of edge tubes with 8 mm rounded vertical corners and raised panels.
- **Colours:** matte black body, gunmetal grey frame (`_accent`) and white details (`_accent2`).
- **Decoration:** Blade Runner motifs: stepped corner brackets round the screen, a graduated readout scale above it, a stepped pyramid on the knob pod, three italic livery stripes on the link cover.
- **Name:** "SNOWCRASH" engraved under the screen in custom lettering in the style of the 1982 Blade Runner poster title (4.5 mm high), filled with the details colour.
- **Size:** 111.5 × 67.0 × 39.6 mm. The knob adds about 7 mm on the right (half-length knob on the encoder shaft cut to 8 mm; M2 grub screw). A plugged-in drive stands about 86 mm above the lid and overhangs the back by about 14 mm.
- **Drive slot:** X −7.88 … 2.72 in case coordinates, with 0.55 mm clearance each side for 9.5 mm drives. It runs between the base's full-height left wall and a 1 mm guide wall on the lid. A 0.8 mm slot cover with a window for J5 hides the carrier when no drive is fitted. Checked against a 0.2 mm oversize drive model: no contact.
- **Assembly view:** `mechanical/snowCrash_assembly.scad` (`case_look = "xray"` or `"colour"`).

## Board rule checks (main carrier)
- **DRC:** 0 unconnected items. Six errors are accepted:
  - five courtyard overlaps between parts that are meant to overlap (C45/C46/J4, J9/C130, J9/U6, C5/U15);
  - J4 sits 0.298 mm from the board edge.
- **DRC warnings:**
  - reference labels are 0.5 mm high with a 0.1 mm stroke;
  - the J1 and J5 outlines are clipped by the board edge;
  - seven bottom-side label strokes run over pads (the fab clips silkscreen at pads);
  - 19 footprints differ from the library on purpose.
- **ERC:** 0 errors, and 4 intentional multiple-net-name warnings.

## Known risks
- **ATA Secure Erase through the JMS578 bridge is unproven.** One community report says it fails and leaves the drive locked. Bench-test USB-SATA adapters with candidate chips (JMS578, JMS580, ASM1051E family) before ordering the main board. Overwrite-based wiping is unaffected.
- **USB 3 signal integrity:** some USB 3 pairs on the bottom layer cross the split inner power plane, and three pairs have 0.8–1.6 mm skew. If a port links at USB 2 speed only, this is the first suspect.
- **Vias:** 300+ vias are 0.45–0.5 mm pad with a 0.2 mm drill. Choose a fab class that allows a 0.125 mm annular ring.
- **Zero 5 V feed:** the LM66100 (U20) is rated 1.5 A, about the Zero 3W's peak.
- **HDD spin-up:** use a 5.1 V supply and check that at least 4.75 V reaches the drive.
- **Silkscreen:** 0.5 mm labels may print faintly. `assembly_top.pdf` and `assembly_bottom.pdf` carry every designator.
- **Not yet tested:**
  - the case has not been printed;
  - the FPC link must fit the 13 mm link space (plug + paddle ≤ 8 mm);
  - the J5 and OLED 3D models are stand-ins.
