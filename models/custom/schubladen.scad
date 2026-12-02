// ============================================================
// Schubladen-Teil (679 x 15 x 80)
// Zweimal vertikal geschnitten -> 3 farbige Segmente,
// verbunden mit Schwalbenschwänzen (Flanken in Z, Einführung von vorne)
// _part 4..6: kleine Teststücke für die Passprobe
// ============================================================

// --- Render Settings ----------------------------------------
$fn = 60;

// --- Parameters ---------------------------------------------
// Grundkörper
_length      = 684;  // Gesamtlänge [mm]
_width       = 15;   // Breite (Dicke) [mm]
_height      = 80;   // Gesamthöhe [mm]
_base_height = 39;   // Höhe des geschlossenen Querschnitts [mm]
_wall_left   = 17;   // Wandstärke linkes Ende [mm]
_wall_right  = 21;   // Wandstärke rechtes Ende [mm]

// Teilung
_enable_split = true; // false = Original in einem Stück
_cut_a        = 226;  // Position 1. Schnitt [mm]
_cut_b        = 453;  // Position 2. Schnitt [mm]

// Schwalbenschwanz, 90° gedreht: Flanken in Z, eingeschoben wird von der
// Frontseite (y = 0). Der Zapfen liegt in der Höhe, nicht mehr in der Dicke.
_dovetail_depth = 7.0;  // Einschubtiefe in X [mm]
_dovetail_neck  = 14.0; // Höhe am Stoß [mm]
_dovetail_head  = 28.0; // Höhe am Kopf (innen) [mm]
_dovetail_width = 11.5; // Breite in Y, Tasche ist zur Frontseite offen [mm]

// Toleranz für die Schiebepassung
_fit_clearance = 0.10; // Spiel pro Fläche [mm], 0.15 = stramm, 0.30 = leicht
_seam_gap      = 0.10; // Luft an der Stoßfläche [mm], verhindert Kantenkontakt

// Teststücke für die Passprobe
_test_wall = 3.0;  // Restwand hinter der Tasche [mm]
_test_gap  = 5.0;  // Abstand der beiden Teile im Druckbett [mm]

// Farben der drei Segmente (nur für die Vorschau)
_color_1 = [0.85, 0.30, 0.20]; // Segment 1 – rot
_color_2 = [0.20, 0.55, 0.85]; // Segment 2 – blau
_color_3 = [0.35, 0.75, 0.35]; // Segment 3 – grün

// Ausgabe
_part    = 0;  // 0 = montiert, 1/2/3 = Segment, 4 = Teststück Zapfen,
               // 5 = Teststück Tasche, 6 = beide Teststücke zusammen
_explode = 20;  // Vorschau: Segmente um diesen Wert in Y auseinanderziehen [mm]

// --- Computed Values ----------------------------------------
_eps         = 0.01;                        // Toleranz für Boolesche Operationen [mm]
_cutout_h    = _height - _base_height + 1;  // Aussparung inkl. 1 mm Überstand [mm]
_joint_h     = _base_height;                // Höhe des Verbindungsbereichs [mm]
_dovetail_z0 = _joint_h / 2;                // Mittenlage des Schwalbenschwanzes [mm]

// Teststücke: gleiche Tiefe und Höhe wie die Verbindung,
// Breite nur Zapfenbreite + 10 mm
_test_width  = _dovetail_width + 10;  // Breite in Y [mm]
_test_height = _joint_h;              // Höhe wie im Verbindungsbereich [mm]
_test_depth  = _dovetail_depth;       // Tiefe in X wie der Zapfen [mm]

// --- Main Model ---------------------------------------------
// render() je Segment: sonst fasst der OpenSCAD-Preview die aneinanderliegenden
// Teile zu einem Objekt zusammen und faerbt alle in der letzten Farbe.
if (!_enable_split) {
    rail_full();
} else if (_part == 1) {
    color(_color_1) render() part_single(0, _cut_a, tenon = true);
} else if (_part == 2) {
    color(_color_2) render() part_single(_cut_a, _cut_b, tenon = true, socket = true);
} else if (_part == 3) {
    color(_color_3) render() part_single(_cut_b, _length, socket = true);
} else if (_part == 4) {
    color(_color_1) render() test_tenon_part();
} else if (_part == 5) {
    color(_color_2) render() test_socket_part();
} else if (_part == 6) {
    color(_color_1) render() test_tenon_part();
    color(_color_2) render() translate([_test_depth + _dovetail_depth + _test_gap, 0, 0])
        test_socket_part();
} else {
    color(_color_1) render() segment(0, _cut_a, tenon = true);
    color(_color_2) render() translate([0, -_explode, 0])
        segment(_cut_a, _cut_b, tenon = true, socket = true);
    color(_color_3) render() translate([0, -2 * _explode, 0])
        segment(_cut_b, _length, socket = true);
}

// --- Modules ------------------------------------------------
// Originalprofil über die volle Länge
module rail_full() {
    difference() {
        cube([_length, _width, _height]);
        translate([_wall_left, -_eps, _base_height])
            cube([_length - _wall_left - _wall_right, _width + 2 * _eps, _cutout_h]);
    }
}

// Segment von x_from bis x_to, global positioniert.
// Zapfen und Tasche sitzen auf derselben Fläche (x_to - _seam_gap), damit die
// Stoßflächen sich nicht berühren - sonst kleben die Segmente im Preview zusammen.
module segment(x_from, x_to, tenon = false, socket = false) {
    difference() {
        union() {
            intersection() {
                rail_full();
                translate([x_from, -_eps, -_eps])
                    cube([x_to - x_from - (tenon ? _seam_gap : 0),
                          _width + 2 * _eps, _height + 1 + _eps]);
            }
            if (tenon) translate([x_to - _seam_gap, 0, 0]) dovetail_tenon();
        }
        if (socket) translate([x_from - _seam_gap, 0, 0]) dovetail_socket();
    }
}

// Einzelteil für den Druck, linke Kante im Ursprung
module part_single(x_from, x_to, tenon = false, socket = false) {
    translate([-x_from, 0, 0]) segment(x_from, x_to, tenon, socket);
}

// Schwalbenschwanz-Querschnitt in der XZ-Ebene (2D-y entspricht Modell-Z),
// Hals bei x = 0, Kopf bei x = _dovetail_depth
module dovetail_profile(clearance = 0) {
    offset(delta = clearance)
        polygon(points = [
            [0,               _dovetail_z0 - _dovetail_neck / 2],
            [_dovetail_depth, _dovetail_z0 - _dovetail_head / 2],
            [_dovetail_depth, _dovetail_z0 + _dovetail_head / 2],
            [0,               _dovetail_z0 + _dovetail_neck / 2]
        ]);
}

// Zapfen: ragt in +X aus dem Segmentende, von der Frontseite (y = 0) offen
module dovetail_tenon() {
    translate([0, _dovetail_width, 0])
        rotate([90, 0, 0])
            linear_extrude(height = _dovetail_width, convexity = 4)
                dovetail_profile();
}

// Tasche: gleicher Querschnitt mit Toleranz, zur Frontseite offen
module dovetail_socket() {
    translate([0, _dovetail_width + _fit_clearance, 0])
        rotate([90, 0, 0])
            linear_extrude(height = _dovetail_width + _fit_clearance + _eps, convexity = 4)
                dovetail_profile(clearance = _fit_clearance);
}

// --- Modules: Teststücke ------------------------------------
// Beide Teststücke werden liegend ausgegeben: die Schwalbenschwanz-Kontur
// liegt in der Druckebene, die Tasche zeigt nach oben - kein Überhang,
// keine Brücke. Höhe im Druck = _test_width.
module test_tenon_part() {
    translate([0, 0, _test_width])
        rotate([-90, 0, 0])
            union() {
                cube([_test_depth, _test_width, _test_height]);
                translate([_test_depth, 0, 0]) dovetail_tenon();
            }
}

module test_socket_part() {
    translate([0, 0, _test_width])
        rotate([-90, 0, 0])
            difference() {
                cube([_test_depth + _test_wall, _test_width, _test_height]);
                dovetail_socket();
            }
}