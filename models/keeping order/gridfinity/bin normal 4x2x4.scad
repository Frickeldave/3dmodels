// ============================================================
// Gridfinity Bin 4x2x4 mit liegenden Zylindertaschen
// 6 Halbzylinder-Taschen Ø 25 x 11 mm entlang der langen Achse (1 mm Abstand)
// Achse quer zur langen Achse; halber Durchmesser (12,5 mm) liegt in der Füllung
// Fachebene (= Oberkante der Ausschnitte) 10 mm unter der Oberkante
// Aufbau wie bin normal.scad, aber mit eigenen Parametern
// ============================================================

// --- Render Settings ----------------------------------------
$fa = 4;
$fs = 0.25;

// --- Imports ------------------------------------------------
include <../../../modules/gridfinity/src/core/standard.scad>
use <../../../modules/gridfinity/src/core/bin.scad>
use <../../../modules/gridfinity/src/core/cutouts.scad>
use <../../../modules/gridfinity/src/core/gridfinity-rebuilt-holes.scad>
use <../../../modules/gridfinity/src/core/gridfinity-rebuilt-utility.scad>
use <../../../modules/gridfinity/src/core/wall.scad>

// --- Parameters ---------------------------------------------
_grid_x = 4;           // Raster X [Einheiten]
_grid_y = 2;           // Raster Y [Einheiten]
_grid_z = 4;           // Höhe [7-mm-Einheiten, ohne Stacking Lip]
_cyl_diameter = 25;    // Durchmesser der Zylindertaschen [mm]
_cyl_length = 11;      // Länge der liegenden Taschen in Y [mm]
_cyl_gap = 1;          // Abstand zwischen den Taschen [mm]
_edge_margin = 5;      // Rand von der Tasche zur Fachkante in Y [mm]
_top_clearance = 10;   // Abstand Oberkante bis Fachebene (= Oberkante der Ausschnitte) [mm]

// --- Computed Values ----------------------------------------
_gridz_define = 0;   // 7-mm-Raster (ohne Stacking Lip)
_enable_zsnap = true;
_include_lip = true;
_magnet_holes = true;

_bin_height = height(_grid_z, _gridz_define, _enable_zsnap);            // 28 mm
_inner_height = _bin_height
    - BASE_HEIGHT
    - (_include_lip ? STACKING_LIP_SUPPORT_HEIGHT : 0);                 // 19,8 mm
// Massiver Boden bis zur Fachebene: 10 mm unter der Oberkante (oberste Kante inkl. Lip)
_lip_height = stacking_lip_height();                                    // 3,55 mm
_top_z = _bin_height + _lip_height;                                     // 31,55 mm
_fill_height = _top_z - _top_clearance - BASE_HEIGHT;                   // 14,55 mm
// Entspricht dem Parameter `depth` aus bin normal.scad:
// Der Fach-Cutter schneidet von der Oberkante der Füllung nach unten,
// der Rest bleibt als massiver Boden stehen.
_depth = _inner_height - _fill_height;                                  // 5,25 mm
_hole_options = bundle_hole_options(
    refined_hole = false,
    magnet_hole = _magnet_holes);

_bin = new_bin(
    grid_size = [_grid_x, _grid_y],
    height_mm = _bin_height,
    fill_height = 0,          // automatisch: Füllung = gesamter Innenraum
    include_lip = _include_lip,
    hole_options = _hole_options,
    only_corners = false,
    thumbscrew = false
);

// Fachfläche ohne Wandüberlappung - Basis für die Anordnung der Taschen
_compartment = bin_get_infill_size_mm(_bin) - [d_div / 2, d_div / 2, 0];
_cyl_count = floor((_compartment.x + _cyl_gap) / (_cyl_diameter + _cyl_gap));
_cyl_row_width = _cyl_count * _cyl_diameter + (_cyl_count - 1) * _cyl_gap;
_cyl_first_x = -_cyl_row_width / 2 + _cyl_diameter / 2;
// Y-Lage der Reihe: Tasche mit _edge_margin Abstand zur -Y-Fachkante
_cyl_y = -_compartment.y / 2 + _cyl_length / 2 + _edge_margin;          // -30 mm

echo(str(
    "Zylindertaschen: ", _cyl_count, " x Ø", _cyl_diameter, " mm",
    ", Reihenbreite ", _cyl_row_width, " mm",
    " (Fachfläche ", _compartment.x, " x ", _compartment.y, " mm)",
    ", Y-Lage ", _cyl_y, " mm"));
echo(str(
    "Fachebene z = ", BASE_HEIGHT + _fill_height, " mm",
    ", Oberkante z = ", _top_z, " mm",
    ", Abstand = ", _top_z - BASE_HEIGHT - _fill_height, " mm"));

// --- Main Model ---------------------------------------------
bin_4x2x4(_bin);

// --- Modules ------------------------------------------------
module bin_4x2x4(b) {
    bin_render(b) {
        bin_subdivide(b, [1, 1]) {
            cut_compartment_auto(
                cgs(height = _depth),
                5,      // style_tab: keine Tab
                false,
                0);     // scoop: keine Schaufel
        }

        // Taschenreihe: Ursprung liegt auf der Fachebene
        translate([0, 0, -_depth])
        for (i = [0 : _cyl_count - 1])
            translate([_cyl_first_x + i * (_cyl_diameter + _cyl_gap), _cyl_y, 0])
                cricut_tool();
    }
}

// Cricut-Tool-Ausschnitt. Ursprung = Zylinderachse auf der Fachebene,
// Achse quer zur langen Achse (90° um X), halber Durchmesser versenkt.
// Weitere Zylinder des Werkzeugs kommen hier dazu.
module cricut_tool(diameter = _cyl_diameter, length = _cyl_length) {
    rotate([90, 0, 0])
    cylinder(d = diameter, h = length + TOLLERANCE, center = true);
}
