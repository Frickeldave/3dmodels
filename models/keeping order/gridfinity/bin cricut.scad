// ============================================================
// Gridfinity Bin 2x2x4 mit Cricut-Tool-Ausschnitten
// Füllung so tief wie möglich: größter Werkzeug-Radius bis auf die Basis-Oberkante
// Anzahl und Lage der Werkzeuge folgen aus dem Werkzeug-Footprint
// Blaues Tool im Ausschnitt = Passkontrolle (_show_insert)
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
_grid_x = 2;         // Raster X [Einheiten]
_grid_y = 2;         // Raster Y [Einheiten]
_grid_z = 6;         // Höhe [7-mm-Einheiten, ohne Stacking Lip]
_min_floor = 0;      // Restboden über der Basis [mm]; 0 = bündig mit Basis-Oberkante
_tool_gap = 1;       // Abstand zwischen den Werkzeugen in X [mm]

// Passkontrolle: blaues Tool in einen Ausschnitt legen
_show_insert = false;      // für den Druck auf false setzen
_tool_clearance = 0.4;    // Spiel des eingelegten Tools (Ø und Länge) [mm]
_tool_insert_index = 1;   // Ausschnitt, in dem das Tool liegt

// Cricut-Tool-Zylinder entlang der lokalen Z-Achse: [Ø, Höhe, Z-Mitte]
// Lokales +Z zeigt nach rotate([90, 0, 0]) in Weltrichtung -Y.
// Stufen von oben (+Z) nach unten (-Z), jeweils Z-Bereich = Mitte ± Höhe/2:
//   Zeile 1: [10  , 11,  11]  Stufe über dem Kopf       Z   5,5 ...  16,5  (neu)
//   Zeile 2: [25  , 11,   0]  Kopf / Griffbund          Z  -5,5 ...   5,5  = größter Ø
//   Zeile 3: [12.1, 22, -14]  Schaft / Hals             Z -25,0 ...  -3,0  = schmalster Ø
//   Zeile 4: [20  , 22, -36]  unterer Bund / Kappe      Z -47,0 ... -25,0
// Unter Zeile 4 schließt zusätzlich eine Viertelkugel (_round_radius) den
// Stapel unten rund ab; sie sitzt tangential an der Ø20-Endfläche.
_tool_parts = [
    [10, 11, 11],       // Zeile 1: Stufe über dem Kopf
    [25, 11, 0],        // Zeile 2: Kopf / Griffbund
    [12.1, 22, -14],    // Zeile 3: Schaft / Hals
    [20, 22, -36],      // Zeile 4: unterer Bund / Kappe
];

// Rundung am unteren Ende (unter Zeile 4)
_round_radius = 10;     // Radius der Viertelkugel [mm]; 0 = keine Rundung
                        // 10 = halber Ø von Zeile 4 (tangentialer Übergang)

// --- Computed Values ----------------------------------------
_bin_height = height(_grid_z, 0, true);                                 // 28 mm
_top_z = _bin_height + stacking_lip_height();                           // 31,55 mm

// Füllung so tief wie möglich: größter Werkzeug-Radius bis auf die Basis-Oberkante
_tool_max_radius = max([for (p = _tool_parts) p[0] / 2]);               // 12,5 mm
_fill_height = _tool_max_radius + _min_floor;                           // 12,5 mm
// Schnitttiefe des Fachs - entspricht `depth` aus bin normal.scad
_depth = _bin_height - BASE_HEIGHT - STACKING_LIP_SUPPORT_HEIGHT
    - _fill_height;                                                     // 6,3 mm

_bin = new_bin(
    grid_size = [_grid_x, _grid_y],
    height_mm = _bin_height,
    fill_height = 0,          // automatisch: Füllung = gesamter Innenraum
    include_lip = true,
    hole_options = bundle_hole_options(refined_hole = false, magnet_hole = true)
);

echo(str("Fachebene z = ", BASE_HEIGHT + _fill_height,
    " mm, Oberkante z = ", _top_z,
    " mm (Abstand ", _top_z - BASE_HEIGHT - _fill_height, " mm)"));

// --- Werkzeug-Layout (dynamisch) -----------------------------
// Footprint aus der Zylinderliste: Breite in X und Ausdehnung in Y
_tool_width = max([for (p = _tool_parts) p[0]]);                        // 25 mm
_tool_stack_min = min([for (p = _tool_parts) p[2] - p[1] / 2]);         // -47 mm = Stapel ohne Rundung
_tool_z_max = max([for (p = _tool_parts) p[2] + p[1] / 2]);             // 16,5 mm
// Die Viertelkugel verlängert den Stapel am unteren Ende um ihren Radius
_tool_z_min = _tool_stack_min - (_round_radius > 0 ? _round_radius : 0); // -57 mm
// Nach rotate([90, 0, 0]) zeigt die lokale +Z-Achse nach -Y
_tool_y_min = -_tool_z_max;                                             // -16,5 mm
_tool_y_max = -_tool_z_min;                                             // 57 mm
// Mittig im Fach: die Y-Ausdehnung liegt symmetrisch um y = 0
_tool_y = -(_tool_y_min + _tool_y_max) / 2;                             // -20,25 mm

// Fachfläche ohne Wandüberlappung
_compartment = bin_get_infill_size_mm(_bin) - [d_div / 2, d_div / 2, 0];
_tool_count = floor((_compartment.x + _tool_gap) / (_tool_width + _tool_gap));
_tool_row_width = _tool_count * _tool_width + (_tool_count - 1) * _tool_gap;
_tool_first_x = -_tool_row_width / 2 + _tool_width / 2;
_tool_insert_x = _tool_first_x + _tool_insert_index * (_tool_width + _tool_gap);

assert(_tool_count > 0 && _tool_y_max - _tool_y_min <= _compartment.y,
    "Cricut-Tool passt nicht in das Fach!");
assert(_tool_insert_index >= 0 && _tool_insert_index < _tool_count,
    "Tool-Index liegt ausserhalb der Ausschnitte!");

echo(str("Cricut-Tools: ", _tool_count, " Stueck, Reihenbreite ",
    _tool_row_width, " mm (Fach ", _compartment.x, " x ", _compartment.y,
    " mm), Y-Lage ", _tool_y, " mm, Laenge ", _tool_y_max - _tool_y_min,
    " mm -> mittig von y ", _tool_y + _tool_y_min, " bis ",
    _tool_y + _tool_y_max, " mm"));

// --- Main Model ---------------------------------------------
bin_4x2x4(_bin);

// Eingelegtes Cricut-Tool (blau) - Passkontrolle
if (_show_insert)
    translate([0, 0, BASE_HEIGHT + _fill_height])
    translate([_tool_insert_x, _tool_y, 0])
    rotate([90, 0, 0])
    color("DodgerBlue")
    cricut_tool(_tool_clearance);

// --- Modules ------------------------------------------------
module bin_4x2x4(b) {
    bin_render(b) {
        bin_subdivide(b, [1, 1])
            cut_compartment_auto(cgs(height = _depth), 5, false, 0);

        // Werkzeugreihe: Ausschnitte liegen auf der Fachebene
        translate([0, 0, -_depth])
        for (i = [0 : _tool_count - 1])
            translate([_tool_first_x + i * (_tool_width + _tool_gap), _tool_y, 0])
            rotate([90, 0, 0])
            cricut_tool();
    }
}

// Cricut-Tool: Zylinder entlang der lokalen Z-Achse
module cricut_tool(clearance = 0) {
    for (p = _tool_parts)
        translate([0, 0, p[2]])
            cylinder(d = p[0] - clearance, h = p[1] - clearance, center = true);

    // Viertelkugel am unteren Ende: schliesst tangential an die Ø20-Endflaeche an
    // (Radius wird wie die Zylinder um das Spiel reduziert)
    if (_round_radius > 0)
        translate([0, 0, _tool_stack_min])
            quarter_sphere(_round_radius - clearance / 2);
}

// Viertelkugel: Kugel, beschnitten auf
//   - die Haelfte jenseits der Endebene (lokal -Z) und
//   - die untere Haelfte (lokal -Y = Welt -Z, nur dort ist Material)
module quarter_sphere(r) {
    intersection() {
        sphere(r = r);
        translate([-r, -r, -r]) cube([2 * r, r, r]);
    }
}
