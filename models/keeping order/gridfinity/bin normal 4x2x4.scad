// ============================================================
// Gridfinity Bin 4x2x4 mit Cricut-Tool-Ausschnitten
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
_grid_x = 4;         // Raster X [Einheiten]
_grid_y = 2;         // Raster Y [Einheiten]
_grid_z = 4;         // Höhe [7-mm-Einheiten, ohne Stacking Lip]
_top_clearance = 10; // Abstand Oberkante bis Fachebene [mm]

// --- Computed Values ----------------------------------------
_bin_height = height(_grid_z, 0, true);                                 // 28 mm
_top_z = _bin_height + stacking_lip_height();                           // 31,55 mm
// Massiver Boden bis zur Fachebene (oberste Kante inkl. Lip)
_fill_height = _top_z - _top_clearance - BASE_HEIGHT;                   // 14,55 mm
// Schnitttiefe des Fachs - entspricht `depth` aus bin normal.scad
_depth = _bin_height - BASE_HEIGHT - STACKING_LIP_SUPPORT_HEIGHT
    - _fill_height;                                                     // 5,25 mm

_bin = new_bin(
    grid_size = [_grid_x, _grid_y],
    height_mm = _bin_height,
    fill_height = 0,          // automatisch: Füllung = gesamter Innenraum
    include_lip = true,
    hole_options = bundle_hole_options(refined_hole = false, magnet_hole = true)
);

echo(str("Fachebene z = ", BASE_HEIGHT + _fill_height,
    " mm, Oberkante z = ", _top_z, " mm"));

// --- Main Model ---------------------------------------------
bin_4x2x4(_bin);

// --- Modules ------------------------------------------------
module bin_4x2x4(b) {
    bin_render(b) {
        bin_subdivide(b, [1, 1])
            cut_compartment_auto(cgs(height = _depth), 5, false, 0);

        // Ausschnitte liegen auf der Fachebene
        translate([0, 0, -_depth])
            cricut_tool();
    }
}

// Cricut-Tool: 6 liegende Zylinder Ø 25 x 11 mm, 1 mm Abstand,
// Achse quer zur langen Achse, halber Durchmesser versenkt
module cricut_tool() {
    for (x = [-65 : 26 : 65])
        translate([x, -30, 0])
            rotate([90, 0, 0])
                cylinder(d = 25, h = 11, center = true);
}
