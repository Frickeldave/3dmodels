// ============================================================
// Silica Container (Gefäß, Deckel und Halter mit Wandaufnahme)
// Parametrischer Silica-Gel-Behälter:
//   - Gefäß:  hohler Zylinder mit Wabengrill-Wand, massivem Boden
//              und massivem oberen Rand mit Außengewinde.
//   - Deckel: hohler Zylinder mit Innengewinde, schraubt auf das Gefäß.
//   - Halter: hohler Zylinder als Standfuß für das Gefäß.
//   - Gegenstück: dreiseitig geschlossene Aufnahmetasche, in die der
//              Halter-Mount von oben eingeschoben wird.
// ============================================================

// --- Module -------------------------------------------------
include <../../../modules/scad/BOSL2/std.scad>
include <../../../modules/scad/BOSL2/threading.scad>
use <../../../modules/scad/hex_grid_v02.scad>

// --- Render Settings ----------------------------------------
$fn = 100;

// --- Parameters ---------------------------------------------
// Gefäß
_outer_diameter   = 50;   // Außendurchmesser Gefäß [mm]
_height           = 100;  // Gesamthöhe Gefäß [mm]
_wall_thickness   = 2;    // Tiefe der Wabenwand (radial) [mm]
_bottom_thickness = 2;    // Dicke des massiven Bodens [mm]
_top_rim_height   = 15;   // Höhe des massiven oberen Rands mit Gewinde [mm]
_enable_grid      = true; // Wabengrill in der Gefäßwand aktivieren [bool]
_grid_hole        = 3;    // Wabenöffnung, Ecken-Durchmesser [mm]
_grid_wall        = 2;    // Stegstärke, Ecken zu Ecken [mm]
// Gewinde
_thread_pitch     = 4;    // Gewindesteigung (Trapez) [mm]
_thread_depth     = 2;    // Gewindetiefe (radial) [mm]
// Passung
_thread_clearance = 0.6;  // Durchmesserspiel im Gewinde (0.3 je Seite) [mm]
_holder_clearance = 0.8;  // Durchmesserspiel Gefäß im Halter (0.4 je Seite) [mm]
// Deckel
_top_thickness    = 2;    // Dicke der Deckel-Oberseite [mm]
_lid_wall         = 4;    // Wandstärke des Deckels [mm]
_lid_lead_in      = 1.2;  // Einlauffase am Deckelmund (0 = aus) [mm]
_lid_gap          = 20;   // Anzeige: Abstand Deckel über dem Gefäß [mm]
// Halter
_holder_wall         = 2;  // Wandstärke des Halters [mm]
_holder_bottom       = 2;  // Dicke des Halterbodens [mm]
_holder_holes        = 4;  // Anzahl ovaler Löcher im Halter
_holder_hole_spacing = 10; // Abstand zwischen den Löchern [mm]
_holder_hole_margin  = 10; // Abstand der Löcher zum oberen/unteren Rand [mm]
// Anzeige (einzelne Elemente ein-/ausblenden)
_show_container   = true;    // Gefäß anzeigen [bool]
_show_lid         = true;    // Deckel anzeigen [bool]
_show_holder      = true;    // Halter anzeigen [bool]
_show_counterpart = true;    // Gegenstück (Aufnahmetasche) anzeigen [bool]
// Befestigungs-Cube (seitlich am Halter)
_enable_mount   = true;    // Cube anzeigen [bool]
_mount_height   = 40;      // Höhe des Cubes (Z) [mm]
_mount_width    = 30;      // Breite des Cubes (tangential) [mm]
_mount_thickness = 7;     // Dicke des Cubes (radial, über die Außenwand) [mm]
_mount_bevel     = 45;    // Winkel der Unterseiten-Abschrägung [Grad]
// Schwalbenschwanz-Wandhalterung (gemeinsame Parameter)
_dovetail_width     = 10;   // Öffnungsbreite der Führung [mm]
_dovetail_depth     = 5;    // Tiefe der Führung [mm]
_dovetail_angle     = 60;   // Schwalbenschwanzwinkel [Grad]
_dovetail_length    = 30;   // Länge der Führung (vertikal) [mm]
_dovetail_clearance = 0.25; // Drucktoleranz pro Kontaktseite [mm]
_dovetail_chamfer   = 0.8;  // Fase gegen scharfe Innenecken [mm]
// Gegenstück (Aufnahmetasche: dreiseitig geschlossen, oben offen)
_pocket_wall      = 2;    // Wandstärke der Aufnahmetasche [mm]
_pocket_bottom    = 2;    // Bodenstärke der Aufnahmetasche [mm]
_pocket_clearance = 0.25; // seitliche Passung pro Seite [mm]
_stop_clearance   = 0.2;  // Abstand zwischen den unteren Schrägen [mm]
_explode          = 0;    // Gegenstück entlang der Einschubachse auseinanderziehen [mm]
_counterpart_x_offset = 30; // Anzeige: Versatz des Gegenstücks in X [mm]

// --- Computed Values ----------------------------------------
_outer_radius          = _outer_diameter / 2;                       // Außenradius Gefäß [mm]
_inner_diameter        = _outer_diameter - 2 * _wall_thickness;     // Innendurchmesser Gefäß [mm]
_thread_outer_diameter = _outer_diameter + 2 * _thread_depth;       // Gewinde-Außendurchmesser [mm]
_lid_thread_diameter   = _thread_outer_diameter + _thread_clearance; // Nenndurchmesser Deckel-Innengewinde [mm]
_lid_inner_diameter    = _outer_diameter + _thread_clearance;       // Bezugsdurchmesser Deckelrohling [mm]
_lid_outer_diameter    = _lid_inner_diameter + 2 * _lid_wall;       // Deckel-Außendurchmesser [mm]
_lid_height            = _top_rim_height + _top_thickness;          // Deckelhöhe [mm]
_holder_height         = _height - 20;                              // Halterhöhe [mm]
_holder_inner_diameter = _outer_diameter + _holder_clearance;       // Halter-Innendurchmesser [mm]
_holder_outer_diameter = _holder_inner_diameter + 2 * _holder_wall; // Halter-Außendurchmesser [mm]
_holder_inner_radius   = _holder_inner_diameter / 2;                // Halter-Innenradius [mm]
_dovetail_inner_width  = _dovetail_width + 2 * _dovetail_depth * tan(_dovetail_angle / 2); // innere Breite der Führung [mm]
_holder_cube_outer_x   = _holder_outer_diameter / 2 + _mount_thickness;                   // Cube-Außenfläche X [mm]
_holder_cube_bottom_z  = _holder_height / 2 - _mount_height / 2;                          // Cube-Unterkante Z [mm]
_holder_display_x      = _outer_diameter + _holder_wall + 20;                             // Halter-Anzeigeposition X [mm]

// --- Main Model ---------------------------------------------
// Gefäß
if (_show_container)
    hollow_cylinder(
        outer_diameter   = _outer_diameter,
        height           = _height,
        wall_thickness   = _wall_thickness,
        bottom_thickness = _bottom_thickness,
        top_rim_height   = _top_rim_height,
        thread_pitch     = _thread_pitch,
        thread_depth     = _thread_depth,
        enable_grid      = _enable_grid,
        grid_hole        = _grid_hole,
        grid_wall        = _grid_wall
    );

// Deckel (Öffnung nach unten, schwebt über dem Gefäß)
if (_show_lid)
    translate([0, 0, _height + _lid_gap])
        lid(
            outer_diameter  = _lid_outer_diameter,
            height          = _lid_height,
            thread_length   = _top_rim_height,
            thread_diameter = _lid_thread_diameter,
            thread_pitch    = _thread_pitch,
            thread_depth    = _thread_depth,
            lead_in         = _lid_lead_in
        );

// Halter (steht neben dem Gefäß)
if (_show_holder)
    translate([_holder_display_x, 0, 0])
        holder(
            inner_diameter   = _holder_inner_diameter,
            height           = _holder_height,
            wall             = _holder_wall,
            bottom           = _holder_bottom,
            hole_count       = _holder_holes,
            hole_spacing     = _holder_hole_spacing,
            hole_margin      = _holder_hole_margin,
            enable_mount     = _enable_mount,
            mount_height     = _mount_height,
            mount_width      = _mount_width,
            mount_thickness  = _mount_thickness,
            mount_bevel      = _mount_bevel,
            dovetail_width   = _dovetail_width,
            dovetail_depth   = _dovetail_depth,
            dovetail_angle   = _dovetail_angle,
            dovetail_length  = _dovetail_length,
            dovetail_chamfer = _dovetail_chamfer
        );

// Gegenstück: Aufnahmetasche, in montierter Position am Halter
// (_explode > 0 zieht sie entlang der Einschubachse nach oben).
if (_show_counterpart)
    color("DeepSkyBlue")
        translate([_holder_display_x + _counterpart_x_offset, 0, _explode])
            counterpart(
                mount_width           = _mount_width,
                mount_height          = _mount_height,
                mount_bevel           = _mount_bevel,
                dovetail_width        = _dovetail_width,
                dovetail_depth        = _dovetail_depth,
                dovetail_angle        = _dovetail_angle,
                dovetail_length       = _dovetail_length,
                dovetail_clearance    = _dovetail_clearance,
                dovetail_chamfer      = _dovetail_chamfer,
                wall                  = _pocket_wall,
                bottom                = _pocket_bottom,
                lateral_clearance     = _pocket_clearance,
                stop_clearance        = _stop_clearance,
                holder_outer_diameter = _holder_outer_diameter,
                holder_inner_radius   = _holder_inner_radius,
                cube_outer_x          = _holder_cube_outer_x,
                cube_bottom_z         = _holder_cube_bottom_z
            );

// --- Modules ------------------------------------------------
// Gefäß: massiver Boden, Wabengrill- oder massive Wand, Gewinderand.
module hollow_cylinder(outer_diameter, height, wall_thickness, bottom_thickness, top_rim_height, thread_pitch, thread_depth, enable_grid, grid_hole, grid_wall) {
    eps            = 0.01; // Toleranz gegen Z-Fighting
    inner_diameter = outer_diameter - 2 * wall_thickness;

    assert(wall_thickness > 0 && wall_thickness < outer_diameter / 2,
        "wall_thickness muss > 0 und < outer_diameter/2 sein");
    assert(bottom_thickness >= 0 && bottom_thickness < height,
        "bottom_thickness muss >= 0 und < height sein");
    assert(top_rim_height > 0 && top_rim_height + bottom_thickness < height,
        "top_rim_height + bottom_thickness muss < height sein");
    assert(grid_hole > 0 && grid_wall > 0,
        "grid_hole und grid_wall müssen > 0 sein");
    assert(thread_pitch > 0 && thread_depth > 0,
        "thread_pitch und thread_depth müssen > 0 sein");

    if (enable_grid) {
        // Massiver Boden, schließt bündig mit der Wand ab
        cylinder(h = bottom_thickness, d = outer_diameter);

        // Wabengrill-Wand, auf den mittleren Bereich begrenzt
        intersection() {
            cylinder_hex_grid(outer_diameter, height, wall_thickness, grid_hole, grid_wall);
            translate([0, 0, bottom_thickness - eps])
                cylinder(h = height - top_rim_height - bottom_thickness + 2 * eps, d = outer_diameter);
        }
    } else {
        // Massiver hohler Zylinder (Fallback ohne Wabengrill)
        difference() {
            cylinder(h = height, d = outer_diameter);
            translate([0, 0, bottom_thickness])
                cylinder(h = height - bottom_thickness + eps, d = inner_diameter);
        }
    }

    // Massiver oberer Rand mit Außengewinde
    translate([0, 0, height - top_rim_height])
        top_rim(outer_diameter, inner_diameter, top_rim_height, thread_pitch, thread_depth);
}

// Druckfreundliches Gewinde: untere Flanke als 45°-Schräge (kein Support
// nötig), obere Flanke senkrecht. internal=true erzeugt das passende
// Innengewinde am Gegenstück.
module printable_thread(d, l, pitch, thread_depth, internal = false) {
    df   = thread_depth / pitch;  // Gewindetiefe als Bruchteil der Steigung
    cw   = 0.125;                 // Kammlänge in Steigungs-Einheiten
    x_cr = 7 / 16;                // rechte Kammkante (obere Flanke)
    x_cl = x_cr - cw;             // linke Kammkante
    x_sb = x_cl - df;             // Fuß der unteren 45°-Schräge

    assert(df > 0 && df <= 0.75, "thread_depth muss > 0 und <= 0.75 * pitch sein");

    profile = [
        [-1 / 2, -df - 0.02],
        [ x_sb, -df],
        [ x_cl,  0],
        [ x_cr,  0],
        [ x_cr, -df],
        [ 1 / 2, -df - 0.02]
    ];

    generic_threaded_rod(
        d        = d,
        l        = l,
        pitch    = pitch,
        profile  = profile,
        internal = internal,
        anchor   = BOTTOM
    );
}

// Massiver oberer Rand mit druckfreundlichem Außengewinde.
module top_rim(outer_diameter, inner_diameter, rim_height, thread_pitch, thread_depth) {
    eps          = 0.01; // Toleranz gegen Z-Fighting
    thread_outer = outer_diameter + 2 * thread_depth;

    difference() {
        printable_thread(
            d            = thread_outer,
            l            = rim_height,
            pitch        = thread_pitch,
            thread_depth = thread_depth
        );
        translate([0, 0, -eps])
            cylinder(h = rim_height + 2 * eps, d = inner_diameter);
    }
}

// Deckel: hohler Zylinder mit Innengewinde, Öffnung unten (z = 0).
module lid(outer_diameter, height, thread_length, thread_diameter, thread_pitch, thread_depth, lead_in = 0) {
    eps     = 0.5;                                 // Überstand über die Öffnung gegen Z-Fighting
    crest_r = thread_diameter / 2 - thread_depth;  // Kammradius des Innengewindes

    assert(lead_in >= 0, "lead_in muss >= 0 sein");

    difference() {
        cylinder(h = height, d = outer_diameter);
        translate([0, 0, -eps])
            printable_thread(
                d            = thread_diameter,
                l            = thread_length + eps,
                pitch        = thread_pitch,
                thread_depth = thread_depth,
                internal     = true
            );
        // Einlauffase am Mund: erleichtert das Ansetzen des Gewindes
        if (lead_in > 0)
            translate([0, 0, -eps])
                cylinder(h = lead_in + eps, r1 = crest_r + lead_in + eps, r2 = crest_r);
    }
}

// Halter: hohler Standzylinder mit ovalen Löchern und Befestigungs-Cube.
module holder(inner_diameter, height, wall, bottom, hole_count, hole_spacing, hole_margin, enable_mount, mount_height, mount_width, mount_thickness, mount_bevel, dovetail_width, dovetail_depth, dovetail_angle, dovetail_length, dovetail_chamfer) {
    eps            = 0.01; // Toleranz gegen Z-Fighting
    outer_diameter = inner_diameter + 2 * wall;
    outer_radius   = outer_diameter / 2;
    mid_radius     = outer_radius - wall / 2;

    oval_height = height - 2 * hole_margin;                // ovale Höhe
    pitch_deg   = 360 / hole_count;                        // Winkelteilung der Löcher
    gap_deg     = hole_spacing / outer_radius * 180 / PI;  // Lochabstand in Grad
    ang_deg     = pitch_deg - gap_deg;                     // Winkelbreite eines Lochs
    first_hole  = enable_mount ? 1 : 0;                    // Loch 0 entfällt für den Cube

    // Abschrägung der Unterseite: konischer Kegel folgt der Halterrundung
    z_bottom = height / 2 - mount_height / 2;         // Cube-Unterkante Z
    outer_x  = outer_diameter / 2 + mount_thickness;  // Cube-Außenfläche X
    inner_r  = inner_diameter / 2;                    // Halter-Innenradius

    assert(hole_count >= 2, "hole_count muss >= 2 sein");
    assert(oval_height > 0, "hole_margin ist zu groß");
    assert(ang_deg > 0 && ang_deg < 180, "hole_count passt nicht zum Umfang");
    assert(mount_height > 0 && mount_width > 0 && mount_thickness >= 0,
        "mount_height/mount_width müssen > 0 und mount_thickness >= 0 sein");
    assert(mount_bevel > 0 && mount_bevel < 90, "mount_bevel muss 0..90 Grad sein");
    assert(dovetail_length < mount_height, "dovetail_length muss < mount_height sein");
    assert(dovetail_width < mount_width, "dovetail_width muss < mount_width sein");
    assert(dovetail_depth < mount_thickness + wall, "dovetail_depth muss < mount_thickness + wall sein");

    difference() {
        cylinder(h = height, d = outer_diameter);
        translate([0, 0, bottom])
            cylinder(h = height - bottom + eps, d = inner_diameter);
        for (i = [first_hole : hole_count - 1])
            holder_oval_hole(mid_radius, wall, oval_height, ang_deg / 2, i * pitch_deg, height / 2);
    }

    // Befestigungs-Cube seitlich (Z mittig), zuletzt am Innenraum beschnitten
    if (enable_mount)
        difference() {
            translate([0, -mount_width / 2, z_bottom])
                cube([outer_x, mount_width, mount_height]);
            translate([0, 0, -eps])
                cylinder(h = height + 2 * eps, d = inner_diameter);
            // Abschrägung der Unterseite: Kegel folgt der Halterrundung
            difference() {
                translate([0, -mount_width / 2 - eps, z_bottom - eps])
                    cube([outer_x + eps, mount_width + 2 * eps, mount_height + 2 * eps]);
                translate([0, 0, z_bottom - inner_r * tan(mount_bevel)])
                    cylinder(r1 = 0, r2 = 100, h = 100 * tan(mount_bevel));
            }
            // Schwalbenschwanznut: geht bis unten durch (öffnet nach unten), Anschlag oben
            translate([outer_x + eps, 0, z_bottom - eps])
                linear_extrude(height = dovetail_length + eps)
                    dovetail_groove_2d(dovetail_width, dovetail_depth, dovetail_angle, dovetail_chamfer);
        }
}

// 2D-Querschnitt der weiblichen Schwalbenschwanznut (Öffnung bei x=0,
// Boden bei x=-depth; untere Ecken gefast).
module dovetail_groove_2d(width, depth, angle, chamfer) {
    inner_w = width + 2 * depth * tan(angle / 2);

    polygon([
        [0, -width / 2],
        [0,  width / 2],
        [-depth + chamfer,  inner_w / 2],
        [-depth,            inner_w / 2 - chamfer],
        [-depth,           -inner_w / 2 + chamfer],
        [-depth + chamfer, -inner_w / 2]
    ]);
}

// 2D-Querschnitt der männlichen Schiene (Basis bei x=0, außen breiter;
// um das Clearance verkleinert, äußere Ecken gefast).
module dovetail_rail_2d(width, depth, angle, clearance, chamfer) {
    inner_w = width + 2 * depth * tan(angle / 2);
    base_w  = width - 2 * clearance;
    top_w   = inner_w - 2 * clearance;
    d       = depth - clearance;

    polygon([
        [0, -base_w / 2],
        [0,  base_w / 2],
        [d - chamfer,  top_w / 2],
        [d,            top_w / 2 - chamfer],
        [d,           -top_w / 2 + chamfer],
        [d - chamfer, -top_w / 2]
    ]);
}

// Gegenstück: dreiseitig geschlossene Aufnahmetasche als Negativform des
// gelben Mounts. Oben offen (Einschub von oben) und zur Halterachse hin
// offen. Untere Schräge und Dovetail-Nut werden komplementär abgebildet.
module counterpart(mount_width, mount_height, mount_bevel,
                   dovetail_width, dovetail_depth, dovetail_angle, dovetail_length,
                   dovetail_clearance, dovetail_chamfer,
                   wall, bottom, lateral_clearance, stop_clearance,
                   holder_outer_diameter, holder_inner_radius, cube_outer_x, cube_bottom_z) {
    eps = 0.01; // Toleranz gegen Z-Fighting
    lat = lateral_clearance;

    cav_half_y = mount_width / 2 + lat;                  // Kavität halbe Breite
    cav_bottom = cube_bottom_z - stop_clearance - eps;   // Kavität unten (pokes below)
    cav_top    = cube_bottom_z + mount_height + eps;     // Kavität oben (offen)

    wall_x       = cube_outer_x + wall;                  // Grundplatte außen
    wall_half_y  = cav_half_y + wall;                    // Seitenwände außen
    outer_bottom = cube_bottom_z - stop_clearance - bottom; // Boden außen
    outer_top    = cube_bottom_z + mount_height;              // oben offen (bündig)

    apex_z = (cube_bottom_z - stop_clearance) - holder_inner_radius * tan(mount_bevel);
    big    = 100; // Reichweite des Schrägen-Kegels

    difference() {
        // Außenkörper
        translate([0, -wall_half_y, outer_bottom])
            cube([wall_x, 2 * wall_half_y, outer_top - outer_bottom]);

        // Vorn öffnen: Halter-Außenzylinder (mit seitlichem Spiel)
        translate([0, 0, outer_bottom - eps])
            cylinder(h = outer_top - outer_bottom + 2 * eps, d = holder_outer_diameter + 2 * lateral_clearance);

        // Kavität: Schlitz mit komplementärer konischer Unterkante
        intersection() {
            translate([0, -cav_half_y, cav_bottom])
                cube([cube_outer_x + eps, 2 * cav_half_y, cav_top - cav_bottom]);
            translate([0, 0, apex_z])
                cylinder(r1 = 0, r2 = big, h = big * tan(mount_bevel));
        }
    }

    // Dovetail-Schiene (männlich) an der Grundplatte, ragt in die Kavität
    translate([cube_outer_x, 0, cube_bottom_z - stop_clearance])
        rotate([0, 0, 180])
            linear_extrude(height = dovetail_length - stop_clearance)
                dovetail_rail_2d(dovetail_width, dovetail_depth, dovetail_angle, dovetail_clearance, dovetail_chamfer);
}

// Ovales Loch durch die Halterwand: radial ausgerichteter Fächer aus
// Segmenten, der die Wand vollständig durchstößt (0,5 mm Überstand).
module holder_oval_hole(mid_radius, wall_thickness, oval_height, ang_half_deg, angle_center, z_center) {
    overhang  = 0.5; // Überstand über die Wandflächen gegen Z-Fighting
    steps     = 72;  // Segmentanzahl entlang des Ovals
    arc_total = 2 * PI * mid_radius * (2 * ang_half_deg) / 360; // Bogenlänge
    blade_w   = arc_total / steps * 1.05;                        // Segmentbreite

    for (s = [0 : steps - 1]) {
        t            = -1 + (2 * s + 1) / steps;         // -1 .. 1 (Segmentmitten)
        angle        = angle_center + t * ang_half_deg;  // Winkel des Segments
        blade_height = oval_height * sqrt(max(0, 1 - t * t)); // Höhe (Ellipse)

        px = mid_radius * cos(angle);
        py = mid_radius * sin(angle);
        m  = [
            [-sin(angle), 0, cos(angle), px],
            [ cos(angle), 0, sin(angle), py],
            [          0, 1,          0, z_center],
            [          0, 0,          0, 1]
        ];

        multmatrix(m)
            cube([blade_w, blade_height, wall_thickness + 2 * overhang], center = true);
    }
}

// Zylindrische Wabengrill-Wand: hex()-Ringe um den Umfang gewickelt.
module cylinder_hex_grid(outer_diameter, height, wall_thickness, grid_hole, grid_wall) {
    radius        = outer_diameter / 2;
    circle_radius = radius - wall_thickness / 2;                 // mittlerer Wickelradius
    a             = (grid_hole + grid_wall / 2) * sin(60);       // Teilung am Umfang
    row_step      = 2 * a * sin(60);                             // Teilung in der Höhe

    n_around = max(1, floor(2 * PI * circle_radius / a));
    ang_step = 360 / n_around;

    z_start = (grid_hole + grid_wall) * cos(30) / 2;             // halbe Wabenbreite in der Höhe
    rows    = (height > 2 * z_start + row_step / 2) ? floor((height - 2 * z_start - row_step / 2) / row_step) + 1 : 0;

    for (j = [0 : rows - 1]) {
        z = z_start + j * row_step;
        for (i = [0 : n_around - 1]) {
            hex_ring_radial(radius, wall_thickness, grid_hole, grid_wall, i * ang_step, z);
            hex_ring_radial(radius, wall_thickness, grid_hole, grid_wall, i * ang_step + ang_step / 2, z + row_step / 2);
        }
    }
}

// Einzelner Wabenring, tangential auf der Zylinderfläche ausgerichtet
// (Waben-Spitze zeigt nach oben, Stege verlaufen wie im flachen hexgrid).
module hex_ring_radial(radius, wall_thickness, grid_hole, grid_wall, angle, z) {
    mid = radius - wall_thickness / 2; // mittlerer Wickelradius
    px  = mid * cos(angle);
    py  = mid * sin(angle);

    // Tangenten-Basis: lokal X -> tangential, lokal Y -> oben, lokal Z -> radial.
    m = [
        [-sin(angle), 0, cos(angle), px],
        [ cos(angle), 0, sin(angle), py],
        [          0, 1,          0, z ],
        [          0, 0,          0, 1 ]
    ];

    multmatrix(m)
        translate([0, 0, -wall_thickness / 2])
            hex(grid_hole, grid_wall, wall_thickness);
}