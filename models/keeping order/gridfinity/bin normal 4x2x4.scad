// ============================================================
// Gridfinity Bin 4x2x4
// Standard-Behälter (ein Fach, ohne Tabs) auf Basis von bin normal.scad
// ============================================================

// --- Render Settings ----------------------------------------
$fa = 4;
$fs = 0.25;

// --- Imports ------------------------------------------------
use <bin normal.scad>

// --- Parameters ---------------------------------------------
_grid_x = 4; // Raster X [Einheiten]
_grid_y = 2; // Raster Y [Einheiten]
_grid_z = 4; // Höhe [7-mm-Einheiten, ohne Stacking Lip]
height_internal = 3;

// --- Main Model ---------------------------------------------
gridbin(gridx = _grid_x, gridy = _grid_y, gridz = _grid_z);
