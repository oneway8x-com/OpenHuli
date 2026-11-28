# MicroHuli M3 v8 enclosure

## Goal

Revise the M3 v7 enclosure with two OLED zip-tie slots, a rear opening 10 mm lower, a removable roof, a 65 × 70 mm shell and chassis, and reinforced servo mounts.

## Notes

Issue-less work on `microhuli-m3-v8` from `origin/main`. Preserve v7 and the original unscaled servo mounting geometry. Apply the 65 × 70 mm target to the complete printed footprint. Put chassis and cover fasteners inside the footprint. The screw-retained cover lifts with the original PCB mounting pattern and gives the measured battery holder a straight loading path. M3 heat-set insert pockets and OLED tie placement are provisional mechanical assumptions.

## Verification

- `python3 hardware/MicroHuli/enclosure/build_body_v8.py` with OpenSCAD 2026.10.08 and the CGAL backend. All three meshes are single-piece and watertight, with 65 × 70 mm footprints. All 21 clearance and geometry checks passed.
- Checked the exploded render and verified the three print-oriented meshes in a geometry-only 3MF. Python compilation, CLI argument parsing and `git diff --check` passed.

## Remaining work / risks

Physical tie fit, insert fit, cable access and printed servo-mount durability need a hardware check.

Draft review: [OpenHuli PR #58](https://github.com/oneway8x-com/OpenHuli/pull/58).
