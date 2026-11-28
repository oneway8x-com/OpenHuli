# MicroHuli M3 v8 stacked enclosure

This revision is based on the [M3 v7 shell and chassis](body-cute-50mm.md). The shell and chassis each occupy **65 × 70 mm**, including the printed screw supports. The removable roof retains the sloped shoulder and brings the shell to **50 mm** high.

The assembly stacks from top to bottom as **roof → battery holder and tray → ESP32-C3 → chassis**.

| Part | Export | Print orientation |
| --- | --- | --- |
| Shell | `MicroHuli_body_M3_v8_stack_print.stl` | Bottom rim flat on the bed |
| Chassis | `MicroHuli_chassis_M3_v8.stl` | Flat plate on the bed, with the servo brackets pointing up |
| Cover | `MicroHuli_cover_M3_v8_stack.stl` | Outer roof on the bed |
| Battery tray | `MicroHuli_battery_tray_M3_v8.stl` | Flat underside on the bed |

## Printing the shell

Place the bottom rim flat on the bed. The shell uses tapered transitions under the wall steps, OLED tie reinforcements and tray supports. The printable shell includes a **0.8 mm breakaway rib** across the middle of each long opening (OLED cable, rear USB, and right rocker). The ribs shorten the bridges. Clip them flush at both ends before routing cables or snapping in the rocker. The CAD clearances are measured with the ribs removed.

## Fit and mounting

- **Battery holder.** Set the measured **60 × 55 × 20 mm** holder on the tray with the 60 mm side across the shell. The tray sits 22.5 mm above the chassis. Its two locating rails constrain the holder front to back. Thread an insulating strap through the two slots to tie the holder to the tray. Measure the holder with its leads and use the **15 × 8 mm** front notch to route them below the tray.
- **Controller.** The battery tray forms a physical divider above the controller. The chassis has a checked **19.5 × 25 × 18.25 mm** placement envelope on the front-left deck for a compact ESP32-C3, including its low mounting hardware. Use insulating mounting hardware sized for your board. Check the connector, PCB outline and components with your board in place.
- **Tray and roof.** The tray rests on four supports and takes two flush M3 screws into inserts in the shell. Fit the tray after mounting the C3 on the chassis. The roof has independent M3 screws near the front and rear edges. Lift the roof to reach the battery, then release the strap to remove it. The tray can lift through the roof opening after removing its two screws.
- **Power switch.** The fixed right wall has a **19.2 × 13.2 mm** KCD1-101 snap-in opening with a **1.4 mm** clip land. The switch sits below the tray and its wiring stays with the shell when the roof lifts. The CAD check reserves 22 mm inward from the wall for the bare switch and terminals. Check actual clip dimensions, terminal insulation and wire-bend clearance, especially near the tray underside. [Daier KCD1 drawing](https://www.ecbazis.hu/pdf/switchkcd1-101.pdf)
- **Front display.** Two rounded **5.5 × 3 mm** slots are centered 20 mm above the chassis seating plane and 25 mm apart, below the OLED cable passage. Check the tie against your PCB and route it clear of the glass and components.
- **Rear opening.** The **15 × 15 mm** opening runs from Z=13 to Z=28, 10 mm lower than v7. Check connector reach and routing from the controller bay.
- **Fasteners.** The shell has two downward-opening inserts for the chassis and two upward-opening inserts each for the cover and tray. The modeled pockets are **Ø4.0 × 4.5 mm deep**, subject to the dimensions for your actual M3 heat-set inserts. Fit the inserts with the shell empty. Use flush countersunk screws on the tray and leave clearance at the bottom of all insert pockets.
- **Servo mounts.** The original unscaled brackets and screw bores are retained. Tapered gussets support the bracket roots and the outer panels have additional backing. Fit-check the actual servos and screws and check the printed chassis under load.

## Export

With OpenSCAD on `PATH`, run from the repository root:

```sh
python3 hardware/MicroHuli/enclosure/build_body_v8.py
```

The script uses CGAL and writes the four STLs and the geometry report to `exports/`. Use `--output DIRECTORY` to put them elsewhere. The [OpenSCAD source](body-m3-v8.scad) also supports `assembly`, `cutaway`, and `exploded` views through the `part` parameter.
