// MicroHuli M3 v8. Millimetres; front = -Y; chassis plate top = Z=0.
use <body-cute-50mm.scad>

part = "body"; // body, chassis, cover, battery_tray, assembly, cutaway, exploded
print_orientation = true;
width = 65;
depth = 70;
height = 50;
shoulder = 5;
wall = 1.6;
roof_thickness = 1.6;
base_wall = 1;
base_band = 16;
base_transition_h = 2.6;
corner_radius = 4;
seam_z = height - shoulder;
fit_clearance = 0.3;
lip_depth = 1.6;
lip_wall = 1.2;
usb_size = 15;
usb_top_offset = 22;
oled_slot_size = [20.005, 3];
oled_slot_z = 40;
zip_slot_size = [5.5, 3];
zip_slot_pitch = 25;
zip_slot_z = 20;
// Daier KCD1 snap-in drawing. Check the clip dimensions on the actual switch.
switch_opening = [19.2, 13.2];
switch_center = [17, 13]; // Y (toward the rear) and Z on the right side.
switch_seat_t = 1.4;
switch_frame_t = 2.4;
switch_panel_width = 26;
m3_clearance = 3.4;
insert_axis_x = 29.2;
insert_boss_d = 6.8;
insert_pilot_d = 4;
insert_pilot_depth = 4.5;
insert_boss_h = 6.5;
chassis_rim_t = 3.2;
cover_insert = [23.6, 32.2];
// Owner-measured holder, rotated so the long dimension runs across the shell.
battery_size = [60, 55, 20];
battery_tray_size = [60.8, 62.4];
battery_tray_top = 22.5;
battery_tray_t = 2.4;
battery_tray_bottom = battery_tray_top - battery_tray_t;
battery_tray_screw = [26, -22];
battery_cable_notch = [15, 8];
battery_strap_slot = [11, 1.8];
bridge_rib_w = 0.8;
eps = 0.02;
$fn = 64;

assert(insert_axis_x + m3_clearance/2 < width/2);
assert(insert_boss_h > insert_pilot_depth);
assert(battery_tray_top+battery_size[2] < seam_z-lip_depth);
assert(battery_tray_size[0]/2 < width/2-wall);
assert(switch_center[1]+switch_opening[1]/2 < battery_tray_bottom);
assert(cover_insert[1]-insert_boss_d/2 > battery_size[1]/2);
assert(oled_slot_z + oled_slot_size[1] < seam_z - lip_depth);
assert(zip_slot_size[0] > zip_slot_size[1]);
assert(switch_panel_width > switch_opening[0]+4);
assert(switch_center[0] - switch_panel_width/2 > insert_boss_d/2);
assert(switch_center[0] + switch_panel_width/2 < depth/2 - corner_radius);

module footprint(w,d,r,z,h) {
    translate([0,0,z]) linear_extrude(height=h) rounded_rectangle(w,d,r);
}

module insert_axes() {
    for (side=[-1,1]) translate([side*insert_axis_x,0,0]) children();
}

module cover_axes() {
    for (side=[-1,1]) translate([side*cover_insert[0],side*cover_insert[1],0]) children();
}

module battery_tray_axes() {
    for (side=[-1,1]) translate([side*battery_tray_screw[0],side*battery_tray_screw[1],0]) children();
}

module shell_wall() {
    difference() {
        union() {
            translate([-width/2,-depth/2,0]) cube([width,depth,base_band+wall]);
            footprint(width,depth,corner_radius,base_band,seam_z-base_band);
        }
        transition_z = base_band-base_transition_h;
        translate([-width/2+base_wall,-depth/2+base_wall,-1])
            cube([width-2*base_wall,depth-2*base_wall,transition_z+1+eps]);
        // Taper the lower square cavity into the rounded upper walls.
        hull() {
            translate([-width/2+base_wall,-depth/2+base_wall,transition_z])
                cube([width-2*base_wall,depth-2*base_wall,eps]);
            footprint(width-2*wall,depth-2*wall,corner_radius-wall,base_band-eps,2*eps);
        }
        footprint(width-2*wall,depth-2*wall,corner_radius-wall,base_band,seam_z-base_band+eps);
    }
}

module body_insert_bosses() {
    intersection() {
        union() {
            insert_axes() cylinder(d=insert_boss_d,h=insert_boss_h);
            cover_axes() translate([0,0,seam_z-insert_boss_h])
                cylinder(d=insert_boss_d,h=insert_boss_h);
            for (side=[-1,1]) scale([side,side,1]) hull() {
                translate([cover_insert[0]-1,depth/2-wall,seam_z-insert_boss_h-5.3])
                    cube([2,0.6,eps]);
                translate([cover_insert[0],cover_insert[1],seam_z-insert_boss_h])
                    cylinder(d=insert_boss_d,h=eps);
            }
        }
        footprint(width,depth,corner_radius,0,seam_z);
    }
}

module tray_supports() {
    boss_z = battery_tray_bottom-insert_boss_h;
    for (side=[-1,1]) scale([side,side,1]) {
        hull() {
            translate([width/2-base_wall-eps,battery_tray_screw[1]-2,boss_z-9.2])
                cube([base_wall+eps,4,eps]);
            translate([battery_tray_screw[0],battery_tray_screw[1],boss_z])
                cylinder(d=insert_boss_d,h=insert_boss_h);
            translate([width/2-wall-eps,battery_tray_screw[1]-2,boss_z])
                cube([wall,4,insert_boss_h]);
        }
    }
    // Opposite corners catch the tray edges. The rear pad stays beyond the rocker.
    hull() {
        translate([-width/2,-24,battery_tray_bottom-5.1]) cube([base_wall+eps,6,eps]);
        translate([-width/2,-24,battery_tray_bottom-1.2]) cube([4.5,6,1.2]);
    }
    intersection() {
        hull() {
            translate([width/2-base_wall-eps,30.4,battery_tray_bottom-5.1])
                cube([base_wall+eps,2.4,eps]);
            translate([width/2-4.5,29.9,battery_tray_bottom-1.2]) cube([4.5,2.9,1.2]);
        }
        footprint(width,depth,corner_radius,0,seam_z);
    }
}

module front_capsule(x,z,w,h) {
    translate([x,-depth/2+wall+2.2,z]) rotate([90,0,0]) hull() {
        for (side=[-1,1]) translate([side*(w-h)/2,0,0])
            cylinder(d=h,h=wall+3.4);
    }
}

module switch_pad() {
    pad_y = switch_center[0]-switch_panel_width/2;
    pad_z = switch_center[1]-switch_opening[1]/2-2;
    pad_top = battery_tray_bottom-0.1;
    hull() {
        translate([width/2-base_wall-eps,pad_y,pad_z-1.5])
            cube([base_wall+eps,switch_panel_width,eps]);
        translate([width/2-switch_frame_t,pad_y,pad_z])
            cube([switch_frame_t,switch_panel_width,pad_top-pad_z]);
    }
}

module switch_cutout() {
    frame_x = width/2-switch_frame_t;
    translate([frame_x-eps,switch_center[0]-switch_opening[0]/2-2,
               switch_center[1]-switch_opening[1]/2-2])
        cube([switch_frame_t-switch_seat_t+eps,switch_opening[0]+4,switch_opening[1]+4]);
    translate([frame_x-eps,switch_center[0]-switch_opening[0]/2,
               switch_center[1]-switch_opening[1]/2])
        cube([switch_frame_t+2*eps,switch_opening[0],switch_opening[1]]);
}

module oled_tie_doublers() {
    for (side=[-1,1]) translate([side*zip_slot_pitch/2-4.75,-depth/2,0]) hull() {
        translate([0,0,zip_slot_z-6.1]) cube([9.5,base_wall+eps,eps]);
        translate([0,0,zip_slot_z-3.5]) cube([9.5,wall+1.28,7]);
    }
}

module body() {
    difference() {
        union() {
            shell_wall();
            body_insert_bosses();
            tray_supports();
            switch_pad();
            oled_tie_doublers();
        }
        translate([-usb_size/2,depth/2-wall-1,height-usb_top_offset-usb_size])
            cube([usb_size,wall+2,usb_size]);
        translate([-oled_slot_size[0]/2,-depth/2-1,oled_slot_z])
            cube([oled_slot_size[0],wall+2,oled_slot_size[1]]);
        for (side=[-1,1]) front_capsule(side*zip_slot_pitch/2,zip_slot_z,
                                       zip_slot_size[0],zip_slot_size[1]);
        switch_cutout();
        insert_axes() translate([0,0,-eps]) cylinder(d=insert_pilot_d,h=insert_pilot_depth+eps);
        cover_axes() translate([0,0,seam_z-insert_pilot_depth])
            cylinder(d=insert_pilot_d,h=insert_pilot_depth+eps);
        battery_tray_axes() translate([0,0,battery_tray_bottom-insert_pilot_depth])
            cylinder(d=insert_pilot_d,h=insert_pilot_depth+eps);
    }
}

module body_bridge_ribs() {
    // Sacrificial center ribs split each long horizontal bridge. Clip them
    // out after printing to restore the full rectangular openings.
    translate([-bridge_rib_w/2,-depth/2+eps,oled_slot_z-eps])
        cube([bridge_rib_w,wall-2*eps,oled_slot_size[1]+2*eps]);
    translate([-bridge_rib_w/2,depth/2-wall+eps,height-usb_top_offset-usb_size-eps])
        cube([bridge_rib_w,wall-2*eps,usb_size+2*eps]);
    translate([width/2-switch_seat_t+eps,
               switch_center[0]-bridge_rib_w/2,switch_center[1]-switch_opening[1]/2-eps])
        cube([switch_seat_t-2*eps,bridge_rib_w,switch_opening[1]+2*eps]);
}

module body_printed() {
    body();
    body_bridge_ribs();
}

module cover_skin() {
    inner_top = height-roof_thickness;
    inner_shrink = inner_top-(seam_z-wall*(sqrt(2)-1));
    difference() {
        hull() {
            profile_at(width,depth,corner_radius,seam_z);
            profile_at(width-2*shoulder,depth-2*shoulder,3,height-0.01);
        }
        hull() {
            profile_at(width-2*wall,depth-2*wall,corner_radius-wall,seam_z-0.3);
            profile_at(width-2*wall-2*inner_shrink,depth-2*wall-2*inner_shrink,1.4,inner_top-0.01);
        }
    }
}

module cover_lip() {
    lip_w = width-2*(wall+fit_clearance);
    lip_d = depth-2*(wall+fit_clearance);
    lip_r = corner_radius-wall-fit_clearance;
    // Skip the two insert bosses so the ring can enter the body vertically.
    difference() {
        difference() {
            footprint(lip_w,lip_d,lip_r,seam_z-lip_depth,lip_depth+0.5);
            footprint(lip_w-2*lip_wall,lip_d-2*lip_wall,lip_r-lip_wall,
                      seam_z-lip_depth-eps,lip_depth+0.5+2*eps);
        }
        cover_axes() translate([0,0,seam_z-lip_depth-eps])
            cylinder(d=insert_boss_d+2*fit_clearance,h=lip_depth+0.5+2*eps);
    }
}

module cover() {
    difference() {
        union() {
            cover_skin();
            cover_lip();
            intersection() {
                cover_axes() translate([0,0,seam_z]) cylinder(d=6.4,h=height-seam_z);
                footprint(width,depth,corner_radius,seam_z,height-seam_z);
            }
        }
        cover_axes() translate([0,0,seam_z-eps]) cylinder(d=m3_clearance,h=height-seam_z+2*eps);
    }
}

module battery_tray() {
    cut_height = battery_tray_t+2.1+2*eps;
    difference() {
        union() {
            footprint(battery_tray_size[0],battery_tray_size[1],1.5,
                      battery_tray_bottom,battery_tray_t);
            for (side=[-1,1]) scale([1,side,1])
                translate([-26,battery_size[1]/2+0.5,battery_tray_top-eps])
                    cube([52,1.2,2.1+eps]);
        }
        translate([-battery_cable_notch[0]/2,-battery_tray_size[1]/2-eps,battery_tray_bottom-eps])
            cube([battery_cable_notch[0],battery_cable_notch[1]+eps,cut_height]);
        for (side=[-1,1]) scale([1,side,1])
            translate([13.5-battery_strap_slot[0]/2,28.6-battery_strap_slot[1]/2,battery_tray_bottom-eps])
                cube([battery_strap_slot[0],battery_strap_slot[1],cut_height]);
        // Leave clearance around the roof bosses during vertical removal.
        cover_axes() translate([0,0,battery_tray_bottom-eps])
            cylinder(d=insert_boss_d+2*fit_clearance,h=cut_height);
        battery_tray_axes() {
            translate([0,0,battery_tray_bottom-eps])
                cylinder(d=m3_clearance,h=battery_tray_t+2*eps);
            translate([0,0,battery_tray_top-1.35])
                cylinder(d1=m3_clearance,d2=6.1,h=1.35+eps);
        }
    }
}

module chassis_rim() {
    difference() {
        footprint(width,depth,1.5,0,chassis_rim_t);
        translate([-24.5,-31,-eps]) cube([49,62,chassis_rim_t+2*eps]);
    }
}

module servo_gussets() {
    // Print coordinates from the unscaled original mesh. Tapered gussets stay
    // outside the servo bays and beneath the original horizontal screw axes.
    for (span=[[-31.8,-27.6],[-4,4.4],[28.05,31.8]], side=[-1,1])
        scale([side,1,1]) hull() {
            translate([16.65,span[0],1.45]) cube([7.5,span[1]-span[0],1.6]);
            translate([16.65,span[0],6.75]) cube([0.6,span[1]-span[0],0.25]);
        }
    // Back the outer screw panels from their free side; retain the original
    // servo-facing planes, hole tunnels and tool approach along X.
    for (x=[-16.95,8], y=[-33.7,31.8])
        translate([x,y,2.1]) cube([9.2,1.9,12.4]);
}

module baseline_chassis() {
    original_chassis();
}

module chassis_printed() {
    difference() {
        union() {
            baseline_chassis();
            chassis_rim();
            servo_gussets();
        }
        insert_axes() translate([0,0,-eps]) cylinder(d=m3_clearance,h=chassis_rim_t+2*eps);
    }
}

module chassis() {
    rotate([180,0,0]) chassis_printed();
}

if (part == "body") {
    if (print_orientation) body_printed();
    else body();
}
else if (part == "chassis") {
    if (print_orientation) chassis_printed();
    else chassis();
} else if (part == "battery_tray") {
    if (print_orientation) translate([0,0,-battery_tray_bottom]) battery_tray();
    else battery_tray();
} else if (part == "cover") {
    if (print_orientation) translate([0,0,height]) rotate([180,0,0]) cover();
    else cover();
} else if (part == "assembly" || part == "cutaway" || part == "exploded") {
    color("SlateGray") chassis();
    color("Goldenrod")
        if (part == "cutaway") difference() {
            body();
            translate([-40,-40,-1]) cube([80,40,60]);
        } else body();
    color("DarkOrange") translate([0,0,part=="exploded" ? 33 : 0]) battery_tray();
    color("SteelBlue") translate([0,0,part=="exploded" ? 50 : 0]) cover();
} else assert(false,"Unknown part");
