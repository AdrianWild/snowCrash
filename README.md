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


Section 1 -- Definitions.

  a. Adapted Material means material subject to Copyright and Similar
     Rights that is derived from or based upon the Licensed Material
     and in which the Licensed Material is translated, altered,
     arranged, transformed, or otherwise modified in a manner requiring
     permission under the Copyright and Similar Rights held by the
     Licensor. For purposes of this Public License, where the Licensed
     Material is a musical work, performance, or sound recording,
     Adapted Material is always produced where the Licensed Material is
     synched in timed relation with a moving image.

  b. Adapter's License means the license You apply to Your Copyright
     and Similar Rights in Your contributions to Adapted Material in
     accordance with the terms and conditions of this Public License.

  c. BY-NC-SA Compatible License means a license listed at
     creativecommons.org/compatiblelicenses, approved by Creative
     Commons as essentially the equivalent of this Public License.

  d. Copyright and Similar Rights means copyright and/or similar rights
     closely related to copyright including, without limitation,
     performance, broadcast, sound recording, and Sui Generis Database
     Rights, without regard to how the rights are labeled or
     categorized. For purposes of this Public License, the rights
     specified in Section 2(b)(1)-(2) are not Copyright and Similar
     Rights.

  e. Effective Technological Measures means those measures that, in the
     absence of proper authority, may not be circumvented under laws
     fulfilling obligations under Article 11 of the WIPO Copyright
     Treaty adopted on December 20, 1996, and/or similar international
     agreements.

  f. Exceptions and Limitations means fair use, fair dealing, and/or
     any other exception or limitation to Copyright and Similar Rights
     that applies to Your use of the Licensed Material.

  g. License Elements means the license attributes listed in the name
     of a Creative Commons Public License. The License Elements of this
     Public License are Attribution, NonCommercial, and ShareAlike.

  h. Licensed Material means the artistic or literary work, database,
     or other material to which the Licensor applied this Public
     License.

  i. Licensed Rights means the rights granted to You subject to the
     terms and conditions of this Public License, which are limited to
     all Copyright and Similar Rights that apply to Your use of the
     Licensed Material and that the Licensor has authority to license.

  j. Licensor means the individual(s) or entity(ies) granting rights
     under this Public License.

  k. NonCommercial means not primarily intended for or directed towards
     commercial advantage or monetary compensation. For purposes of
     this Public License, the exchange of the Licensed Material for
     other material subject to Copyright and Similar Rights by digital
     file-sharing or similar means is NonCommercial provided there is
     no payment of monetary compensation in connection with the
     exchange.

  l. Share means to provide material to the public by any means or
     process that requires permission under the Licensed Rights, such
     as reproduction, public display, public performance, distribution,
     dissemination, communication, or importation, and to make material
     available to the public including in ways that members of the
     public may access the material from a place and at a time
     individually chosen by them.

  m. Sui Generis Database Rights means rights other than copyright
     resulting from Directive 96/9/EC of the European Parliament and of
     the Council of 11 March 1996 on the legal protection of databases,
     as amended and/or succeeded, as well as other essentially
     equivalent rights anywhere in the world.

  n. You means the individual or entity exercising the Licensed Rights
     under this Public License. Your has a corresponding meaning.


Section 2 -- Scope.

  a. License grant.

       1. Subject to the terms and conditions of this Public License,
          the Licensor hereby grants You a worldwide, royalty-free,
          non-sublicensable, non-exclusive, irrevocable license to
          exercise the Licensed Rights in the Licensed Material to:

            a. reproduce and Share the Licensed Material, in whole or
               in part, for NonCommercial purposes only; and

            b. produce, reproduce, and Share Adapted Material for
               NonCommercial purposes only.

       2. Exceptions and Limitations. For the avoidance of doubt, where
          Exceptions and Limitations apply to Your use, this Public
          License does not apply, and You do not need to comply with
          its terms and conditions.

       3. Term. The term of this Public License is specified in Section
          6(a).

       4. Media and formats; technical modifications allowed. The
          Licensor authorizes You to exercise the Licensed Rights in
          all media and formats whether now known or hereafter created,
          and to make technical modifications necessary to do so. The
          Licensor waives and/or agrees not to assert any right or
          authority to forbid You from making technical modifications
          necessary to exercise the Licensed Rights, including
          technical modifications necessary to circumvent Effective
          Technological Measures. For purposes of this Public License,
          simply making modifications authorized by this Section 2(a)
          (4) never produces Adapted Material.

       5. Downstream recipients.

            a. Offer from the Licensor -- Licensed Material. Every
               recipient of the Licensed Material automatically
               receives an offer from the Licensor to exercise the
               Licensed Rights under the terms and conditions of this
               Public License.

            b. Additional offer from the Licensor -- Adapted Material.
               Every recipient of Adapted Material from You
               automatically receives an offer from the Licensor to
               exercise the Licensed Rights in the Adapted Material
               under the conditions of the Adapter's License You apply.

            c. No downstream restrictions. You may not offer or impose
               any additional or different terms or conditions on, or
               apply any Effective Technological Measures to, the
               Licensed Material if doing so restricts exercise of the
               Licensed Rights by any recipient of the Licensed
               Material.

       6. No endorsement. Nothing in this Public License constitutes or
          may be construed as permission to assert or imply that You
          are, or that Your use of the Licensed Material is, connected
          with, or sponsored, endorsed, or granted official status by,
          the Licensor or others designated to receive attribution as
          provided in Section 3(a)(1)(A)(i).

  b. Other rights.

       1. Moral rights, such as the right of integrity, are not
          licensed under this Public License, nor are publicity,
          privacy, and/or other similar personality rights; however, to
          the extent possible, the Licensor waives and/or agrees not to
          assert any such rights held by the Licensor to the limited
          extent necessary to allow You to exercise the Licensed
          Rights, but not otherwise.

       2. Patent and trademark rights are not licensed under this
          Public License.

       3. To the extent possible, the Licensor waives any right to
          collect royalties from You for the exercise of the Licensed
          Rights, whether directly or through a collecting society
          under any voluntary or waivable statutory or compulsory
          licensing scheme. In all other cases the Licensor expressly
          reserves any right to collect such royalties, including when
          the Licensed Material is used other than for NonCommercial
          purposes.


Section 3 -- License Conditions.

Your exercise of the Licensed Rights is expressly made subject to the
following conditions.

  a. Attribution.

       1. If You Share the Licensed Material (including in modified
          form), You must:

            a. retain the following if it is supplied by the Licensor
               with the Licensed Material:

                 i. identification of the creator(s) of the Licensed
                    Material and any others designated to receive
                    attribution, in any reasonable manner requested by
                    the Licensor (including by pseudonym if
                    designated);

                ii. a copyright notice;

               iii. a notice that refers to this Public License;

                iv. a notice that refers to the disclaimer of
                    warranties;

                 v. a URI or hyperlink to the Licensed Material to the
                    extent reasonably practicable;

            b. indicate if You modified the Licensed Material and
               retain an indication of any previous modifications; and

            c. indicate the Licensed Material is licensed under this
               Public License, and include the text of, or the URI or
               hyperlink to, this Public License.

       2. You may satisfy the conditions in Section 3(a)(1) in any
          reasonable manner based on the medium, means, and context in
          which You Share the Licensed Material. For example, it may be
          reasonable to satisfy the conditions by providing a URI or
          hyperlink to a resource that includes the required
          information.
       3. If requested by the Licensor, You must remove any of the
          information required by Section 3(a)(1)(A) to the extent
          reasonably practicable.

  b. ShareAlike.

     In addition to the conditions in Section 3(a), if You Share
     Adapted Material You produce, the following conditions also apply.

       1. The Adapter's License You apply must be a Creative Commons
          license with the same License Elements, this version or
          later, or a BY-NC-SA Compatible License.

       2. You must include the text of, or the URI or hyperlink to, the
          Adapter's License You apply. You may satisfy this condition
          in any reasonable manner based on the medium, means, and
          context in which You Share Adapted Material.

       3. You may not offer or impose any additional or different terms
          or conditions on, or apply any Effective Technological
          Measures to, Adapted Material that restrict exercise of the
          rights granted under the Adapter's License You apply.


Section 4 -- Sui Generis Database Rights.

Where the Licensed Rights include Sui Generis Database Rights that
apply to Your use of the Licensed Material:

  a. for the avoidance of doubt, Section 2(a)(1) grants You the right
     to extract, reuse, reproduce, and Share all or a substantial
     portion of the contents of the database for NonCommercial purposes
     only;

  b. if You include all or a substantial portion of the database
     contents in a database in which You have Sui Generis Database
     Rights, then the database in which You have Sui Generis Database
     Rights (but not its individual contents) is Adapted Material,
     including for purposes of Section 3(b); and

  c. You must comply with the conditions in Section 3(a) if You Share
     all or a substantial portion of the contents of the database.

For the avoidance of doubt, this Section 4 supplements and does not
replace Your obligations under this Public License where the Licensed
Rights include other Copyright and Similar Rights.


Section 5 -- Disclaimer of Warranties and Limitation of Liability.

  a. UNLESS OTHERWISE SEPARATELY UNDERTAKEN BY THE LICENSOR, TO THE
     EXTENT POSSIBLE, THE LICENSOR OFFERS THE LICENSED MATERIAL AS-IS
     AND AS-AVAILABLE, AND MAKES NO REPRESENTATIONS OR WARRANTIES OF
     ANY KIND CONCERNING THE LICENSED MATERIAL, WHETHER EXPRESS,
     IMPLIED, STATUTORY, OR OTHER. THIS INCLUDES, WITHOUT LIMITATION,
     WARRANTIES OF TITLE, MERCHANTABILITY, FITNESS FOR A PARTICULAR
     PURPOSE, NON-INFRINGEMENT, ABSENCE OF LATENT OR OTHER DEFECTS,
     ACCURACY, OR THE PRESENCE OR ABSENCE OF ERRORS, WHETHER OR NOT
     KNOWN OR DISCOVERABLE. WHERE DISCLAIMERS OF WARRANTIES ARE NOT
     ALLOWED IN FULL OR IN PART, THIS DISCLAIMER MAY NOT APPLY TO YOU.

  b. TO THE EXTENT POSSIBLE, IN NO EVENT WILL THE LICENSOR BE LIABLE
     TO YOU ON ANY LEGAL THEORY (INCLUDING, WITHOUT LIMITATION,
     NEGLIGENCE) OR OTHERWISE FOR ANY DIRECT, SPECIAL, INDIRECT,
     INCIDENTAL, CONSEQUENTIAL, PUNITIVE, EXEMPLARY, OR OTHER LOSSES,
     COSTS, EXPENSES, OR DAMAGES ARISING OUT OF THIS PUBLIC LICENSE OR
     USE OF THE LICENSED MATERIAL, EVEN IF THE LICENSOR HAS BEEN
     ADVISED OF THE POSSIBILITY OF SUCH LOSSES, COSTS, EXPENSES, OR
     DAMAGES. WHERE A LIMITATION OF LIABILITY IS NOT ALLOWED IN FULL OR
     IN PART, THIS LIMITATION MAY NOT APPLY TO YOU.

  c. The disclaimer of warranties and limitation of liability provided
     above shall be interpreted in a manner that, to the extent
     possible, most closely approximates an absolute disclaimer and
     waiver of all liability.


Section 6 -- Term and Termination.

  a. This Public License applies for the term of the Copyright and
     Similar Rights licensed here. However, if You fail to comply with
     this Public License, then Your rights under this Public License
     terminate automatically.

  b. Where Your right to use the Licensed Material has terminated under
     Section 6(a), it reinstates:

       1. automatically as of the date the violation is cured, provided
          it is cured within 30 days of Your discovery of the
          violation; or

       2. upon express reinstatement by the Licensor.

     For the avoidance of doubt, this Section 6(b) does not affect any
     right the Licensor may have to seek remedies for Your violations
     of this Public License.

  c. For the avoidance of doubt, the Licensor may also offer the
     Licensed Material under separate terms or conditions or stop
     distributing the Licensed Material at any time; however, doing so
     will not terminate this Public License.

  d. Sections 1, 5, 6, 7, and 8 survive termination of this Public
     License.


Section 7 -- Other Terms and Conditions.

  a. The Licensor shall not be bound by any additional or different
     terms or conditions communicated by You unless expressly agreed.

  b. Any arrangements, understandings, or agreements regarding the
     Licensed Material not stated herein are separate from and
     independent of the terms and conditions of this Public License.


Section 8 -- Interpretation.

  a. For the avoidance of doubt, this Public License does not, and
     shall not be interpreted to, reduce, limit, restrict, or impose
     conditions on any use of the Licensed Material that could lawfully
     be made without permission under this Public License.

  b. To the extent possible, if any provision of this Public License is
     deemed unenforceable, it shall be automatically reformed to the
     minimum extent necessary to make it enforceable. If the provision
     cannot be reformed, it shall be severed from this Public License
     without affecting the enforceability of the remaining terms and
     conditions.

  c. No term or condition of this Public License will be waived and no
     failure to comply consented to unless expressly agreed to by the
     Licensor.

  d. Nothing in this Public License constitutes or may be interpreted
     as a limitation upon, or waiver of, any privileges and immunities
     that apply to the Licensor or You, including from the legal
     processes of any jurisdiction or authority.

=======================================================================

Creative Commons is not a party to its public
licenses. Notwithstanding, Creative Commons may elect to apply one of
its public licenses to material it publishes and in those instances
will be considered the “Licensor.” The text of the Creative Commons
public licenses is dedicated to the public domain under the CC0 Public
Domain Dedication. Except for the limited purpose of indicating that
material is shared under a Creative Commons public license or as
otherwise permitted by the Creative Commons policies published at
creativecommons.org/policies, Creative Commons does not authorize the
use of the trademark "Creative Commons" or any other trademark or logo
of Creative Commons without its prior written consent including,
without limitation, in connection with any unauthorized modifications
to any of its public licenses or any other arrangements,
understandings, or agreements concerning use of licensed material. For
the avoidance of doubt, this paragraph does not form part of the
public licenses.

Creative Commons may be contacted at creativecommons.org.
