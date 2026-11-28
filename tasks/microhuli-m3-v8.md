# MicroHuli M3 v8 enclosure

## Goal

Revise the M3 v7 enclosure with two OLED zip-tie slots, a rear opening 10 mm lower, a removable roof, a 65 × 70 mm shell and chassis, and reinforced servo mounts.

## Notes

Issue-less work on `microhuli-m3-v8` from `origin/main`. Preserve v7 and the original unscaled servo mounting geometry. Apply the 65 × 70 mm target to the complete printed footprint. Put chassis and cover fasteners inside the footprint. The screw-retained cover lifts with the original PCB mounting pattern and gives the measured battery holder a straight loading path. M3 heat-set insert pockets and OLED tie placement are provisional mechanical assumptions.

The KCD1-101 follow-up puts a flush snap-in panel on the removable cover's right side. The 19.2 × 13.2 mm opening and 1.4 mm clip land follow the Daier drawing. Lifting the cover removes the switch from the battery loading path. The installed rocker overlaps the old oversized controller envelope; check the actual PCB and insulated terminal arrangement before printing.

The owner measured the actual holder at 60 × 55 × 20 mm. Orient its long side across the 65 mm shell. A removable, strap-retained tray above the board gives the holder its own support. Move the rocker to the fixed right wall under the tray and relocate the cover screws to clear the new loading path. The compact C3 bay is a checked envelope; the exact PCB and mount are still a physical fit check.

A QIDI floating-cantilever warning on the upright shell prompted shallower tray braces, tapered inner walls and OLED doublers, plus 0.8 mm clip-out ribs in the three long openings. The assembled body model keeps the clear openings and the print mesh adds the ribs.

## Verification

- `python3 hardware/MicroHuli/enclosure/build_body_v8.py` with OpenSCAD 2026.10.08 and the CGAL backend. All three meshes are single-piece and watertight, with 65 × 70 mm footprints. All 21 clearance and geometry checks passed.
- Checked the exploded render and verified the three print-oriented meshes in a geometry-only 3MF. Python compilation, CLI argument parsing and `git diff --check` passed.

- The switch revision passed all 26 CAD checks, including rocker opening, clip land, bare terminal clearance, battery clearance and vertical extraction. All three meshes are watertight and the exploded render shows the opening and matching shell notch.

- The stacked revision passed all 37 CAD checks. Four watertight STLs passed their dimension checks. Verified tray bearing, extraction, cable and strap openings, the updated holder clearance and the rocker clip land. Inspected the revised exploded render.

- The print revision passed all 40 CAD checks. A mesh cross-section scan at 0.2 mm moved the maximum reach from unsupported plastic to the lower layer from about 10.0 mm to 4.8 mm. QIDI slicing and physical print behavior remain to be checked with the owner’s profile.

## Remaining work / risks

Physical tie fit, insert fit, cable access and printed servo-mount durability need a hardware check.

Draft review: [OpenHuli PR #58](https://github.com/oneway8x-com/OpenHuli/pull/58).
