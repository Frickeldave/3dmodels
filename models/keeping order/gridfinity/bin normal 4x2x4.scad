// ============================================================
// Gridfinity Bin 4x2x4 mit 25-mm-Zylindertaschen
// Ein Fach, massiver Boden 12 mm -> Fach 7,8 mm tief
// 6 Taschen Ø 25 x 11 mm entlang der langen Achse (1 mm Abstand)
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

// --- Parameters ---------------------------------------------
_grid_x = 4;        // Raster X [Einheiten]
_grid_y = 2;        // Raster Y [Einheiten]
_grid_z = 4;        // Höhe [7-mm-Einheiten, ohne Stacking Lip]
_fill_height = 12;  // Massiver Boden im Innenraum [mm]
_cyl_diameter = 25; // Durchmesser der Zylindertaschen [mm]
_cyl_height = 11;   // Tiefe der Zylindertaschen [mm]
_cyl_gap = 1;       // Abstand zwischen den Taschen [mm]

// --- Computed Values ----------------------------------------
_gridz_define = 0;   // 7-mm-Raster (ohne Stacking Lip)
_enable_zsnap = true;
_include_lip = true;
_magnet_holes = true;

_bin_height = height(_grid_z, _gridz_define, _enable_zsnap);            // 28 mm
_inner_height = _bin_height
    - BASE_HEIGHT
    - (_include_lip ? STACKING_LIP_SUPPORT_HEIGHT : 0);                 // 19,8 mm
// Entspricht dem Parameter `depth` aus bin normal.scad:
// Der Fach-Cutter schneidet von der Oberkante der Füllung nach unten,
// der Rest bleibt als massiver Boden stehen.
_depth = _inner_height - _fill_height;                                  // 7,8 mm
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

echo(str(
    "Zylindertaschen: ", _cyl_count, " x Ø", _cyl_diameter, " mm",
    ", Reihenbreite ", _cyl_row_width, " mm",
    " (Fachfläche ", _compartment.x, " x ", _compartment.y, " mm)"));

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

        // Taschen von der Fachebene nach unten ausschneiden
        translate([0, 0, -_depth])
        for (i = [0 : _cyl_count - 1]) {
            translate([_cyl_first_x + i * (_cyl_diameter + _cyl_gap), 0, -_cyl_height])
            cylinder(d = _cyl_diameter, h = _cyl_height + TOLLERANCE);
        }
    }
}
