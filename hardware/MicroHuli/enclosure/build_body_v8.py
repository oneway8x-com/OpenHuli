#!/usr/bin/env python3
"""Export and check the MicroHuli M3 v8 shell, chassis, roof and battery tray."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import json
import math
from pathlib import Path
import shutil
import tempfile

from build import mesh
from build_body import render, volume

ROOT = Path(__file__).resolve().parent
SOURCE = ROOT / "body-m3-v8.scad"
PARTS = {
    "body": (65, 70, 45),
    "chassis": (65, 70, 15.996),
    "cover": (65, 70, 6.6),
    "battery_tray": (60.8, 62.4, 4.5),
}
STL_OPTIONS = ("--backend=CGAL", "--export-format", "binstl")


def box(x, y, z, w, d, h):
    return f"translate([{x},{y},{z}]) cube([{w},{d},{h}]);"


def cylinder(x, y, z, diameter, height):
    return f"translate([{x},{y},{z}]) cylinder(d={diameter},h={height});"


def check_assembly(openscad):
    checks = []

    def check(name, shape, probe, minimum=0, maximum=0.01):
        checks.append((name, shape, probe, minimum, maximum))

    # The parts touch at their intended seating faces. Translate the cover by
    # 0.01 mm to measure actual interference independently of shared triangles.
    check("cover and shell do not interfere", "body();", "translate([0,0,0.01]) cover();")
    check("cover lifts clear of the shell", "body();", "translate([0,0,4]) cover();")
    check("chassis stays below the shell seat", "chassis();", box(-40, -40, 0.01, 80, 80, 50))
    battery_holder = box(-30, -27.5, 22.5, 60, 55, 20)
    check("measured battery holder can enter vertically through the uncovered shell", "body();",
          box(-30.25, -27.75, 22.501, 60.5, 55.5, 46))
    check("seated tray clears the shell above its four supports", "body();",
          "translate([0,0,0.01]) battery_tray();")
    check("tray passes the top screw bosses during vertical removal", "body();",
          "translate([0,0,18.4]) battery_tray();")
    check("front-left pad bears on the tray underside", "body();",
          box(-29.8, -23.8, 19.92, 1.5, 5.5, 0.12), 0.97, 1.01)
    check("rear-right pad bears on the tray underside", "body();",
          box(28.2, 30.15, 19.92, 1.1, 0.35, 0.12), 0.043, 0.049)
    check("cover closes over the measured holder", "cover();", battery_holder)
    check("holder clears the tray's locating rails", "battery_tray();",
          box(-30, -27.5, 22.51, 60, 55, 19.99))
    check("compact ESP32-C3 bay clears the battery tray and shell",
          "union() { body(); chassis(); battery_tray(); }", box(-28, -30, 0.25, 19.5, 25, 18.25))
    check("front cable notch passes through the shelf and locating rail", "battery_tray();",
          box(-7.45, -32, 19, 14.9, 8.7, 7))
    check("rear opening is clear at Z=13–28 mm", "body();", box(-7.49, 33, 13.01, 14.98, 3, 14.98))
    check("wall remains above the lowered rear opening", "body();", box(-5, 33, 30, 10, 3, 2), 31, 33)
    check("front OLED cable passage remains clear with the lid installed",
          "union() { body(); cover(); }", box(-9.99, -36, 40.01, 19.98, 3, 2.98))

    # Compare the measured opening and retention thickness to the Daier panel
    # drawing. The 22 mm inward envelope includes the bare switch terminals.
    check("KCD1 opening is clear through the right wall", "body();",
          box(29, 7.41, 6.41, 5, 19.18, 13.18))
    check("switch seat has a 1.4 mm clip land", "body();",
          box(29, 12, 5, 5, 10, 1), 13.9, 14.1)
    switch_envelope = box(10.51, 7.41, 6.41, 20.57, 19.18, 13.18)
    check("rocker and bare terminals clear the shell, chassis, and tray",
          "union() { body(); chassis(); battery_tray(); }", switch_envelope)
    check("seated battery holder clears the rocker and terminals", switch_envelope, battery_holder)
    # The printable shell adds a narrow, sacrificial support at the center of
    # each long bridge. The opening checks above use the trimmed shell.
    ribs = "difference() { body_printed(); body(); }"
    check("OLED bridge has a removable center rib", ribs,
          box(-0.38, -34.96, 40.02, 0.76, 1.5, 2.96), 3.36, 3.39)
    check("rear bridge has a removable center rib", ribs,
          box(-0.38, 33.44, 13.02, 0.76, 1.5, 14.96), 17.04, 17.07)
    check("switch bridge has a removable center rib", ribs,
          box(31.14, 16.62, 6.42, 1.3, 0.76, 13.16), 12.99, 13.02)

    for side in (-1, 1):
        x = side * 12.5
        check(f"OLED tie slot {side:+}: clear through the doubler", "body();",
              f"union() {{ {box(x-2.65, -36, 19.7, 5.3, 5, 0.6)}"
              f"translate([{x},-31,20]) rotate([90,0,0]) cylinder(d=2.85,h=5); }}")
        x = side * 29.2
        check(f"chassis screw and insert path {side:+}", "union() { body(); chassis(); }",
              cylinder(x, 0, -5, 3.2, 9.45))
        check(f"cover screw and insert path {side:+}", "union() { body(); cover(); }",
              cylinder(side*23.6, side*32.2, 40.55, 3.2, 10.5))
        check(f"flush tray screw and insert path {side:+}", "union() { body(); battery_tray(); }",
              cylinder(side*26, -side*22, 15.65, 3.2, 7.1))
        check(f"tray insert boss {side:+} has a bearing ring", "body();",
              f"difference() {{ {cylinder(side*26, -side*22, 19.8, 6, 0.25)}"
              f"{cylinder(side*26, -side*22, 19.7, 4.1, 0.5)} }}", 3.7, 4)
        check(f"battery strap slot {side:+} passes through shelf and rail", "battery_tray();",
              box(8.05, side*28.6-0.85, 19, 10.9, 1.7, 7))
        x = -24 if side < 0 else 18
        check(f"servo gusset support under the center screws {side:+}",
              "difference() { chassis_printed(); baseline_chassis(); }",
              box(x, -3.8, 2.6, 6, 8, 4.4), 35, 160)

    check("no original chassis material removed", "difference() { baseline_chassis(); chassis_printed(); }",
          box(-40, -40, -2, 80, 80, 30))
    check("servo bays are clear of new plastic", "difference() { chassis_printed(); baseline_chassis(); }",
          f"union() {{ {box(-22, -27, 2.41, 44, 22.5, 14)} {box(-22, 4.95, 2.41, 44, 22.5, 14)} }}")
    # Original screw-hole centers were extracted from the chassis mesh. Hole
    # axes run along X, with a slight Z slope. Probe all eight at once.
    screw_cores = []
    tool_paths = []
    for start, stop in ((-18, -7), (7, 18)):
        for y in (-29, -2, 3, 30):
            core = (f"hull() {{ {cylinder(start, y, 9.74-0.01*start, 1.3, 0.2)} "
                    f"{cylinder(stop, y, 9.74-0.01*stop, 1.3, 0.2)} }}")
            screw_cores.append(core)
            outer = -24 if start < 0 else 17.8
            tool_paths.append(f"translate([{outer},{y},9.68]) rotate([0,90,0]) cylinder(d=4.4,h=6.2);")
    check("all eight original servo screw bores remain clear", "chassis_printed();",
          "union() { " + " ".join(screw_cores) + " }")
    check("servo screws retain an outside driver path", "chassis_printed();",
          "union() { " + " ".join(tool_paths) + " }")

    with tempfile.TemporaryDirectory(prefix="microhuli-m3-v8-checks-") as directory:
        scratch = Path(directory)

        def run(case):
            index, (name, shape, probe, minimum, maximum) = case
            source = scratch / f"check-{index}.scad"
            output = scratch / f"check-{index}.stl"
            source.write_text(f"use <{SOURCE.as_posix()}>\n$fn=64;\n"
                              f"intersection() {{ {shape} {probe} }}\n", encoding="utf-8")
            render(openscad, source, output, *STL_OPTIONS, allow_empty=True)
            measured = volume(output)
            if not minimum <= measured <= maximum:
                raise ValueError(f"{name}: {measured:.4f} mm³, expected {minimum}–{maximum}")
            return {"check": name, "intersection_mm3": round(measured, 4)}

        with ThreadPoolExecutor(max_workers=4) as pool:
            results = []
            for result in pool.map(run, enumerate(checks)):
                results.append(result)
                print(f"PASS {result['check']}: {result['intersection_mm3']:.4f} mm³")
    return results


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=ROOT / "exports")
    args = parser.parse_args()
    openscad = shutil.which("openscad.com") or shutil.which("openscad")
    if not openscad:
        parser.error("Put an OpenSCAD build with CGAL support on PATH")
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    reports = {}
    for part, expected in PARTS.items():
        suffix = {"body": "_stack_print", "cover": "_stack"}.get(part, "")
        path = output / f"MicroHuli_{part}_M3_v8{suffix}.stl"
        render(openscad, SOURCE, path, *STL_OPTIONS, "-D", f'part="{part}"')
        reports[part] = mesh(path)[2]
        dimensions = reports[part]["size_mm"]
        if any(not math.isclose(a, b, abs_tol=0.01) for a, b in zip(dimensions, expected)):
            raise ValueError(f"{part}: got {dimensions}, expected {expected} mm")
        print(f"PASS {part}: watertight {dimensions} mm")
    checks = check_assembly(openscad)
    (output / "body_M3_v8_stack_print_report.json").write_text(json.dumps({
        "parts": reports, "checks": checks,
        "qualification": "CAD geometry only; no print, load or physical fit testing",
    }, indent=2) + "\n", encoding="utf-8")
    print(f"Exports: {output}")


if __name__ == "__main__":
    main()
