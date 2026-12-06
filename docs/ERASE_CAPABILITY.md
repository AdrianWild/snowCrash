# Can snowCrash erase drives quickly? (assessment 2026-12-05)

Short answer: **yes for 2.5" SATA SSDs and HDDs, USB drives and SD/microSD cards, with the limits below.** Two items need confirming on the first built unit: ATA Secure Erase through the JMS578 bridge, and the 5 V level at the drive during HDD spin-up.

## Warning: ATA Secure Erase through the JMS578 is NOT proven (research 2026-12-05)
- **Evidence against.** The ShredOS/nwipe project's tested-adapter list (github.com/PartialVolume/shredos.x86_64/discussions/128) puts a JMS578 adapter (USB ID 152d:0578) under "avoid": the secure erase starts, fails with an SG_IO error, and **leaves the drive locked with security enabled**. The firmware version is not given, and it is one report.
- **Evidence for.** None found. JMS578 does pass SMART and `hdparm -I` (ODROID HC1/HC2), but no report of a completed secure erase.
- **Chips the same list marks as working for secure erase:** JMicron JMS580 (152d:0580), JMicron JMS851D/JMS581D (Unitek S1232A), ASMedia ASM1051E (174c:55aa; ASM1153/ASM1153E share that USB ID). No test logs are quoted for these either.
- **No vendor documentation exists.** No bridge manufacturer states that ATA Secure Erase works; at most they list "ATA pass-through", and firmware can still block the security commands. Certainty only comes from testing the exact chip and firmware.
- **Decision pending:** test real adapters before choosing a replacement for U4. Until then treat secure erase on SATA as unconfirmed; overwrite is unaffected.
- **Recovery if a drive ends up locked:** `hdparm --user-master u --security-disable <password>` with the same password that was set.

## Data paths (all USB 3, 5 Gb/s, through the USB5744 hub to the Zero's single USB 3 port)
| Target | Path | Practical write speed | Erase methods |
|---|---|---|---|
| 2.5" SATA SSD (top slot, J5) | hub → JMS578 USB-SATA bridge (UASP) | ≈ 300–380 MB/s (the shared USB 3 link is the limit) | ATA Secure Erase / Enhanced (`hdparm --security-erase[-enhanced]`), ATA Sanitize (`hdparm --sanitize-crypto-scramble` / `--sanitize-block-erase`), TRIM-all (`blkdiscard`), full overwrite (`dd`, `nwipe`, `shred`) |
| 2.5" SATA HDD, 5400/7200 rpm, 7 / 9.5 mm (12.5 / 15 mm drives only through a USB dock) | same | the drive's own speed, ≈ 80–140 MB/s | ATA Secure Erase (time ≈ one full overwrite), overwrite (`dd` / `nwipe` / `shred`) |
| microSD (back wall, J9) | hub → GL3224 reader | ≈ 20–90 MB/s (card-limited) | overwrite only. The reader does not pass SD ERASE/discard, so overwrite is the method; on flash it can't reach spare blocks |
| microSD in the Zero's own slot (left side, underside) | native SDMMC on the RK3566 | card-limited | `blkdiscard` (SD ERASE, and secure discard where the card supports it) + overwrite. **The best route for microSD** |
| USB-A sticks / USB drives (back wall, J7) | hub port 3 | device-limited | overwrite; for USB-SATA enclosures, ATA commands if their bridge passes them |
| USB-C drives | A-to-C cable on J7 | same as USB-A | same |
| NVMe / M.2 | **not supported directly** (no M.2 slot); a USB NVMe enclosure on J7 can be overwritten | | |

## Rough times (one pass)
| Media | Overwrite | Secure Erase / Sanitize |
|---|---|---|
| 500 GB SATA SSD | ≈ 25 min | usually under 2 min (crypto/block erase in the drive) |
| 1 TB SATA SSD | ≈ 50 min | usually under 2 min |
| 1 TB 2.5" HDD | ≈ 2.5–3.5 h | about the same; the drive reports its estimate in `hdparm -I` |
| 2 TB 2.5" HDD (15 mm) | ≈ 5–7 h | about the same |
| 64 GB microSD (reader) | ≈ 12–50 min | n/a (use the Zero slot + `blkdiscard`) |

snowCrash runs from USB-C power only.

## Spinning drives: yes, 2.5" only
- **Power to J5.**
  - 5 V on all three 5 V pins (P7–P9), through its own switch U5 (SY6280).
  - Current limit 1.89 A (R65 3.6 k). A 2.5" HDD spin-up draws ≈ 0.8–1.3 A, so this has margin.
  - 47 µF + 10 µF + 100 nF at the connector.
  - Enable is Zero pin 31 (SATA_PWR_EN), with a 100 k pull-down, so the drive is off until the software turns it on.
- **3.3 V pins (P1–P3) are not connected.** That's deliberate and good: drives with the "power disable" feature on P3 still spin up. **12 V pins (P13–P15) are not connected.** 2.5" drives never use 12 V.
- **3.5" desktop drives are not supported.** They need 12 V and don't fit the direct-plug connector. Use a powered USB-SATA dock on the USB-A port: it is wiped like any USB drive, and ATA commands work if the dock's bridge passes them.
- **Supply margin (check on the bench).** The drive's 5 V tolerance is ±5 % (4.75 V min). During spin-up the 5 V path to the drive loses roughly 0.3–0.5 V in total:
  - the USB-C cable;
  - the eFuse U19 and the USB/battery mux U21 (about 0.15 V at 2.7 A);
  - the SATA switch U5 (about 0.1 V at 1.2 A).

  Use a supply that delivers **5.1 V** (e.g. the official Raspberry Pi 5.1 V / 3 A or 27 W supply), with a short cable.
- **5 V budget.** Zero + hub + bridge + an HDD spin-up ≈ 2.5–2.8 A peak against a 3 A supply (eFuse limit 3.66 A). Firmware rule: **one target powered at a time**; keep the USB-A port unpowered while a SATA drive spins up. The USB-A switch U8 is enabled by the hub's port-power control, so use `uhubctl` to switch it.

## Mechanical: the drive stands upright (since 2026-12-05, night)
- **J5 is a vertical SATA receptacle** (Lian Xin XUTS-2218-0127) on a tab at the carrier's left edge. A 2.5" drive plugs in from the top, connector end down, with its PCB side facing the left wall, and stands upright in a slot in the case top.
- **Support:** the slot runs between the base's full-height left wall and a guide wall on the lid edge, so the drive cannot tip and J5 only carries its weight. The drive drops 4.6 mm over the connector body, so its end face is 4.4 mm above the carrier. The front and back walls under the slot stop 0.4 mm below the drive end and catch it if it is pushed down hard.
- **Drive sizes:** 7 and 9.5 mm drives (`drive_max_h` = 9.5, the default; set 7 for a snugger fit with thin drives). 12.5 / 15 mm drives no longer fit: their extra thickness would run into the OLED.
- **Overhang:** a plugged-in drive stands about 86 mm above the lid and overhangs the back by about 14 mm. Keep the unit on a flat surface while a drive is plugged in; don't carry it by the drive.
- **History:** the earlier horizontal J5 could not reach a drive through the wall at all, then needed a side slot, a lip and a separate stand. All three are gone.
- **Fit check:** `snowCrash_assembly.scad` with `show_drive = true`, `drive_h` = 7 or 9.5.

## Things to confirm at bring-up (in order)
1. `lsusb -t`: the JMS578 enumerates at 5000M with `Driver=uas`.
2. `hdparm -I /dev/sdX` works through the bridge (needs SAT ATA pass-through). It must list the Security feature set, show **"not frozen"**, and give the erase-time estimate.
   - If the drive shows frozen, power-cycle it with SATA_PWR_EN. snowCrash never sends FREEZE LOCK, so a freshly powered drive should not be frozen.
3. ATA Secure Erase on a spare SSD: `hdparm --user-master u --security-set-pass p` then `--security-erase p`. Check the drive afterwards: it reads zeros or random data, and security is disabled.
   - Some bridge firmware accepts the command but drops it (seen on other JMicron bridges). If so, fall back to overwrite, or update the JMS578 firmware: its SPI flash U16 can be programmed.
   - For HDD-length erases, set a long command timeout. The drive keeps erasing even if the USB link times out, so keep it powered until it finishes.
4. TRIM: `lsblk -D`. JMS578 TRIM over UAS often needs enabling by hand (`provisioning_mode=unmap`, or a udev rule).
5. Measure VCC_SATA_5V at J5 during an HDD spin-up. It should stay above 4.6 V; aim for ≥ 4.75 V with a 5.1 V supply.

## Software stack (suggested)
- Debian/Armbian on the Zero's eMMC.
- `hdparm` and `sg3_utils` (`sg_sanitize`, `sg_format`) for the drive's own erase commands.
- `nwipe` for verified overwrite passes.
- `blkdiscard` for TRIM / SD erase.
- `smartctl -d sat` for drive identity and health, recorded in the log.
- A small front end on the OLED and knob:
  - pick the target, then the method;
  - hold to confirm;
  - progress and ETA;
  - a final verify pass that samples random sectors for non-zero data;
  - an erase log with model, serial, method and result.

Sources: SFF-8223 rev 2.7 (connector location, members.snia.org/document/dl/25855); kernel bug 200679 (JMS578 TRIM over UAS); LKML thread on hdparm security erase over USB bridges.
