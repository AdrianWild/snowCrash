# snowCrash bring-up and troubleshooting (written 2026-12-05)

How to check a newly arrived, assembled main board, and how to find the fault when something doesn't work. Bring the board up in stages, with no Zero and no drive attached at first, so a fault shows up before it can damage anything expensive.

Related documents:
- `DESIGN.md`, "Known risks": what to watch for.
- `ERASE_CAPABILITY.md`: the erase-specific tests and the open question about the SATA bridge.
- `assembly_top.pdf`, `assembly_bottom.pdf`: part positions and orientation.

## Tools
- Multimeter with continuity and resistance modes.
- A current-limited bench supply or a USB power meter. This matters most: it turns a short into a reading instead of a burnt part.
- Magnifier or microscope.
- Oscilloscope (for the spin-up measurement and the crystal).
- A spare SSD and a spare 2.5" hard disk you don't mind wiping.

## Stage 1: before applying power
1. **Inspect under magnification.** Look for solder bridges on the fine-pitch chips (hub U3, bridge U4, card reader), tombstoned passives, and connector pins that are not soldered.
2. **Check chip orientation** against the assembly drawings.
   - **J5 (vertical SATA, since 2026-12-05):** check that the S1 end (signal segment) faces the board's back edge as on `docs/assembly_top.pdf`, all 22 pins and both plated pegs are soldered, and the drive keys the right way round in a test fit (unpowered) before first use.
3. **Measure resistance to ground on each rail**, on a capacitor of that rail. A reading under a few ohms means a short; find it before powering. The board has no dedicated test points, so probe on capacitor pads.

| Rail | Source | Where to probe | Expected |
|---|---|---|---|
| VCC_5V_EF | eFuse U19 output | C1 | 5 V |
| VCC_5V | USB/battery mux U21 output | C179 | 5 V (slightly below VCC_5V_EF) |
| VCC_3V3 | AMS1117-3.3 | its output capacitor | 3.3 V |
| VCC_1V2 | TPS563201 buck | its output capacitor | 1.2 V |
| VCC_SATA_5V | switch U5 (SY6280) | C106 | 0 V until SATA_PWR_EN is high |

## Stage 2: first power, nothing attached
1. Feed 5 V through USB-C with the current limit at about 200 mA. If the current hits the limit, switch off and find the hot part by touch or thermal camera.
2. Measure the rails in this order: VCC_5V_EF, VCC_5V, VCC_3V3, VCC_1V2. Each depends on the one before it, so the first wrong one points at the fault.
3. VCC_SATA_5V must read 0 V. The switch is held off by R64 (100 k pull-down) until software enables it.
4. If VCC_5V_EF is missing, check the USB-C socket soldering and the eFuse U19. If VCC_5V is missing but VCC_5V_EF is present, look at the mux U21.

## Stage 3: add the Zero
1. Raise the current limit to 3 A, fit the Zero and boot it.
2. Run `lsusb -t` and compare against the table.

| Device | USB ID | Expected |
|---|---|---|
| USB5744 hub (U3) | vendor 0424; appears twice, as a USB 2 hub and a USB 3 hub | 5000M on the USB 3 side |
| JMS578 bridge (U4) | 152d:0578 | 5000M, `Driver=uas` |
| GL3224 card reader | vendor 05e3 | 5000M |

How to read the failures:
- **Nothing appears, not even the hub.** Check the USB-C link cable, then the hub's 1.2 V rail, then the 25 MHz crystal Y1 with a scope.
- **The hub appears, a downstream chip doesn't.** Check that chip's own rails (JMS_3V3 and JMS_1V2 for the bridge, GL_3V3 and GL_1V2 for the reader) and its soldering.
- **A device shows 480M instead of 5000M.** The USB 3 pairs aren't training. The first suspect is the pairs crossing the split power plane (QA report risk 1). Reflow the chip before blaming the layout.
- **The bridge doesn't enumerate at all.** Its SPI flash U16 ships blank. Programming it over USB with `jms578flash` is unproven, and there are no test pads on the flash, so prove this on the first board.

## Using the Zero's own USB-C port (added 2026-12-05)
The case has an opening in the front hatch for the Zero's USB-C OTG port (USB 2.0), for flashing the eMMC in maskrom mode or a USB gadget console.
- The carrier feeds the Zero 5 V on header pins 2/4 through the LM66100 ideal diode U20. A PC on this port can therefore power the Zero but not the carrier, while the carrier can still push 5 V back into the PC's port through the Zero's VBUS.
- **Either use a data-only USB-C cable (VBUS not connected), or switch snowCrash off** (no USB-C power on J1). With snowCrash off the PC powers only the Zero, which is all that eMMC flashing in maskrom mode needs; the hub, bridge and drives stay unpowered.
- Never plug a charger into this port.

## Stage 4: each function in turn
1. **microSD (J9).** Insert a card; it should appear in `lsblk` and be writable.
   - If every card reads as read-only, the write-protect polarity is inverted.
   - If a phantom card shows in the reader's second slot, remove R102.
   - The reader always presents two drives; the second stays empty.
2. **USB-A (J7).** Plug in a stick. If there's no power, switch the port on with `uhubctl`; the hub controls the power switch U8.
3. **SATA with an SSD.** Drive Zero pin 31 (SATA_PWR_EN) high, confirm 5 V on VCC_SATA_5V, then run `hdparm -I` and a short `dd` write.
4. **SATA with a hard disk.** Scope VCC_SATA_5V during spin-up. It should stay above 4.75 V. If it dips or the Zero resets, use a 5.1 V supply and a shorter cable. Keep the USB-A port unpowered while a drive spins up.
5. **ATA Secure Erase.** Follow `ERASE_CAPABILITY.md`. The JMS578 is not proven for this; if the drive ends up locked, unlock it with `hdparm --user-master u --security-disable <password>`.
6. **UI and knob boards.** Check the OLED answers on I2C (`i2cdetect`), then the encoder, the push button and each LED. Activity LEDs for the bridge and reader may read inverted (polarity unproven).

## General method when something fails
- **Power first, then clock, then data.** Most dead-chip faults are a missing rail or a bad solder joint, not a design error.
- **Compare two boards.** If one works and one doesn't, it's assembly. If both fail the same way, it's design.
- **Change one thing at a time** and write down each measurement.
- **Keep a log per board** (serial or marker number, what was measured, what was reworked), so results from different boards don't get mixed up.
