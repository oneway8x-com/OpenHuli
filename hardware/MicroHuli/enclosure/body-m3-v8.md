# MicroHuli M3 v8 enclosure

This revision is based on the [M3 v7 shell and chassis](body-cute-50mm.md). The shell and chassis each occupy **65 × 70 mm**, including the fasteners' printed supports. The removable cover retains the sloped shoulder, brings the shell to **50 mm** high, and carries the right-side rocker switch panel.

| Part | Export | Print orientation |
| --- | --- | --- |
| Shell | `MicroHuli_body_M3_v8_switch.stl` | Bottom rim flat on the bed |
| Chassis | `MicroHuli_chassis_M3_v8.stl` | Flat plate on the bed, with the servo brackets pointing up |
| Cover | `MicroHuli_cover_M3_v8_switch.stl` | Outer roof on the bed, with PCB standoffs pointing up |

## Fit and mounting

- **Front display.** There are two rounded **5.5 × 3 mm** slots, 25 mm apart, centered 20 mm above the chassis seating plane. They sit below the existing OLED cable passage and have thicker plastic around them. Check your display and tie against these provisional dimensions. Route the tie around the PCB edge or a spacer so it clears the glass and components.
- **Rear opening.** The **15 × 15 mm** opening runs from Z=13 to Z=28, 10 mm lower than v7. The PCB is still near the roof. Check whether your connector needs a short extension to reach the lower opening.
- **Cover and battery.** Undo the two top screws and lift the cover, with the PCB attached if used. Leave enough wire slack to rest the cover beside the shell. The original 50 × 50 mm PCB screw pattern remains, with the PCB contact plane at Z=38. The measured 60 × 50 × 16 mm holder fits lengthwise through the opening in CAD. Secure it to the chassis and check plug and wire clearance before closing.
- **Power switch.** The right side of the cover has a **19.2 × 13.2 mm** snap-in cutout with a **1.4 mm** clip land. The section that holds the switch and its terminals comes out with the cover, leaving the battery loading path open. The model leaves 22 mm inward from the side face for the bare switch and terminals. Check your KCD1-101's actual size, terminal insulation and wire bends. The rocker occupies some of the older full-size controller envelope, so use a compact board or verify its position with the actual components. The drawing is for the mechanical mount. [Daier KCD1 drawing](https://www.ecbazis.hu/pdf/switchkcd1-101.pdf)
- **Fasteners.** The shell has two downward-opening insert pockets for the chassis and two upward-opening pockets for the cover. The modeled pockets are **Ø4.0 × 4.5 mm deep** for suitable M3 heat-set inserts. Verify the specified pilot size and depth for your inserts. Fit the inserts to the empty shell first. Insert the chassis screws from underneath and the cover screws from above. Measure the screw stack to leave about 3–4 mm of insert engagement and clearance at the bottom of each pocket.
- **Servo mounts.** The original unscaled brackets and screw bores are retained. Tapered gussets connect the bracket roots to the plate and add support below the screw holes. The outer screw panels have additional backing on their free sides. The fastener path and servo bays passed CAD clearance checks. Print and fit-check the chassis with the actual servos and screws before relying on its strength.

## Export

With OpenSCAD on `PATH`, run from the repository root:

```sh
python3 hardware/MicroHuli/enclosure/build_body_v8.py
```

The script uses CGAL and writes the three STLs and a geometry report to `exports/`. Use `--output DIRECTORY` to put them elsewhere. The [OpenSCAD source](body-m3-v8.scad) also supports `assembly`, `cutaway`, and `exploded` views through the `part` parameter.
