// MicroHuli M3 v8. Millimetres; front = -Y; chassis plate top = Z=0.
use <body-cute-50mm.scad>

part = "body"; // body, chassis, cover, assembly, cutaway, exploded
print_orientation = true;
width = 65;
depth = 70;
height = 50;
shoulder = 5;
wall = 1.6;
roof_thickness = 1.6;
base_wall = 1;
base_band = 16;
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
switch_center = [17, 27]; // Y (toward the rear) and Z on the right side.
switch_seat_t = 1.4;
switch_frame_t = 2.4;
switch_panel_width = 26;
switch_panel_bottom = 17.5;
switch_panel_gap = 0.25;
m3_clearance = 3.4;
insert_axis_x = 29.2;
insert_boss_d = 6.8;
insert_pilot_d = 4;
insert_pilot_depth = 4.5;
insert_boss_h = 6.5;
chassis_rim_t = 3.2;
board_pitch = [50, 50];
board_mount_z = height - 12;
board_post_d = 8;
eps = 0.02;
$fn = 64;

assert(insert_axis_x + m3_clearance/2 < width/2);
assert(insert_boss_h > insert_pilot_depth);
assert(board_mount_z < seam_z - lip_depth);
assert(oled_slot_z + oled_slot_size[1] < seam_z - lip_depth);
assert(zip_slot_size[0] > zip_slot_size[1]);
assert(switch_panel_width > switch_opening[0] + 4 + 2*switch_panel_gap);
assert(switch_center[1] - switch_opening[1]/2 - 2 > switch_panel_bottom + switch_panel_gap);
assert(switch_center[0] - switch_panel_width/2 > insert_boss_d/2);
assert(switch_center[0] + switch_panel_width/2 < depth/2 - corner_radius);

module footprint(w,d,r,z,h) {
    translate([0,0,z]) linear_extrude(height=h) rounded_rectangle(w,d,r);
}

module insert_axes() {
    for (side=[-1,1]) translate([side*insert_axis_x,0,0]) children();
}

module board_axes() {
    for (x=[-board_pitch[0]/2,board_pitch[0]/2],
         y=[-board_pitch[1]/2,board_pitch[1]/2]) translate([x,y,0]) children();
}

module shell_wall() {
    difference() {
        union() {
            translate([-width/2,-depth/2,0]) cube([width,depth,base_band+wall]);
            footprint(width,depth,corner_radius,base_band,seam_z-base_band);
        }
        translate([-width/2+base_wall,-depth/2+base_wall,-1])
            cube([width-2*base_wall,depth-2*base_wall,base_band+1+eps]);
        footprint(width-2*wall,depth-2*wall,corner_radius-wall,base_band,seam_z-base_band+eps);
    }
}

module body_insert_bosses() {
    intersection() {
        union() {
            insert_axes() cylinder(d=insert_boss_d,h=insert_boss_h);
            insert_axes() translate([0,0,seam_z-insert_boss_h])
                cylinder(d=insert_boss_d,h=insert_boss_h);
            for (side=[-1,1]) scale([side,1,1]) hull() {
                translate([width/2-wall,-1,seam_z-insert_boss_h-5.3]) cube([0.6,2,eps]);
                translate([insert_axis_x,0,seam_z-insert_boss_h]) cylinder(d=insert_boss_d,h=eps);
            }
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

module body() {
    difference() {
        union() {
            shell_wall();
            body_insert_bosses();
            for (side=[-1,1])
                translate([side*zip_slot_pitch/2-4.75,-depth/2+wall-eps,zip_slot_z-3.5])
                    cube([9.5,1.3,7]);
        }
        translate([-usb_size/2,depth/2-wall-1,height-usb_top_offset-usb_size])
            cube([usb_size,wall+2,usb_size]);
        translate([-oled_slot_size[0]/2,-depth/2-1,oled_slot_z])
            cube([oled_slot_size[0],wall+2,oled_slot_size[1]]);
        for (side=[-1,1]) front_capsule(side*zip_slot_pitch/2,zip_slot_z,
                                       zip_slot_size[0],zip_slot_size[1]);
        // The switch and its terminals lift out with the roof.
        translate([width/2-switch_frame_t-switch_panel_gap,
                   switch_center[0]-switch_panel_width/2,switch_panel_bottom])
            cube([switch_frame_t+1,switch_panel_width,seam_z-switch_panel_bottom+eps]);
        insert_axes() {
            translate([0,0,-eps]) cylinder(d=insert_pilot_d,h=insert_pilot_depth+eps);
            translate([0,0,seam_z-insert_pilot_depth])
                cylinder(d=insert_pilot_d,h=insert_pilot_depth+eps);
        }
    }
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
        insert_axes() translate([0,0,seam_z-lip_depth-eps])
            cylinder(d=insert_boss_d+2*fit_clearance,h=lip_depth+0.5+2*eps);
    }
}

module switch_panel() {
    panel_y = switch_center[0]-switch_panel_width/2+switch_panel_gap;
    panel_z = switch_panel_bottom+switch_panel_gap;
    panel_w = switch_panel_width-2*switch_panel_gap;
    frame_x = width/2-switch_frame_t;
    difference() {
        union() {
            translate([frame_x,panel_y,panel_z])
                cube([switch_frame_t,panel_w,seam_z-panel_z]);
            // Taper into the roof shoulder and overlap it above the seam.
            hull() {
                translate([frame_x,panel_y,seam_z-eps]) cube([switch_frame_t,panel_w,eps]);
                translate([frame_x-0.5,panel_y,seam_z+1.1]) cube([1.65,panel_w,eps]);
            }
        }
        translate([frame_x-eps,switch_center[0]-switch_opening[0]/2-2,
                   switch_center[1]-switch_opening[1]/2-2])
            cube([switch_frame_t-switch_seat_t+eps,switch_opening[0]+4,switch_opening[1]+4]);
        translate([frame_x-eps,switch_center[0]-switch_opening[0]/2,
                   switch_center[1]-switch_opening[1]/2])
            cube([switch_frame_t+2*eps,switch_opening[0],switch_opening[1]]);
    }
}

module cover() {
    difference() {
        union() {
            cover_skin();
            cover_lip();
            switch_panel();
            board_axes() translate([0,0,board_mount_z]) cylinder(d=board_post_d,h=height-board_mount_z);
            insert_axes() translate([0,0,seam_z]) cylinder(d=6.4,h=height-seam_z);
        }
        board_axes() translate([0,0,board_mount_z-eps])
            cylinder(d=m3_clearance,h=height-board_mount_z+2*eps);
        insert_axes() translate([0,0,seam_z-eps]) cylinder(d=m3_clearance,h=height-seam_z+2*eps);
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

if (part == "body") body();
else if (part == "chassis") {
    if (print_orientation) chassis_printed();
    else chassis();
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
    color("SteelBlue") translate([0,0,part=="exploded" ? 23 : 0]) cover();
} else assert(false,"Unknown part");
