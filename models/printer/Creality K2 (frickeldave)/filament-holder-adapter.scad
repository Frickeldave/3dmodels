
difference() {
    cube([39, 43, 30]);
    translate([33, 37, -1])
    cylinder(h = 32, d = 4);
    translate([33, 6, -1])
    cylinder(h = 32, d = 4);

    color("red")
    translate([-1, 10, 15])
    rotate([0, 90, 0])
    cylinder(h = 41, d = 4);

    color("red")
    translate([-1, 10, 15])
    rotate([0, 90, 0])
    cylinder(h = 4, d1 = 8, d2 = 4);

    color("red")
    translate([-1, 33, 15])
    rotate([0, 90, 0])
    cylinder(h = 41, d = 4);

    color("red")
    translate([-1, 33, 15])
    rotate([0, 90, 0])
    cylinder(h = 4, d1 = 8, d2 = 4);

}

