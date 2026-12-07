// ============================================================
// Simplified Mini Christmas Tree
// Three stacked cones without a trunk, topped by a small ball.
// Largest diameter 13 mm, overall height 20 mm.
// Each tier starts below the apex of the cone beneath it, so the
// tiers fuse into one solid and every base ring steps outward.
// The bottom edge of every cone is rounded off.
// _number_count trees are placed in a grid, each one carrying its
// own number engraved into the underside.
// ============================================================

// --- Render Settings ----------------------------------------
$fn = 60;             // Segments of the revolved solids
_round_segments = 8;  // Segments of one rounded bottom edge [count]

// --- Parameters ---------------------------------------------
_total_height   = 20.0;  // Overall height including the top ball [mm]
_base_diameter  = 13.0;  // Largest diameter, base of the bottom cone [mm]
_ball_diameter  = 2.0;   // Diameter of the ball on top [mm]
_ball_embed     = 0.5;   // Depth the top cone tip sinks into the ball [mm]
_edge_round     = 0.4;   // Radius of the rounded cone bottom edges [mm]

_tier1_apex     = 13.0;  // Apex height of the bottom cone [mm]
_tier2_base     = 6.0;   // Base height of the middle cone [mm]
_tier2_diameter = 10.0;  // Base diameter of the middle cone [mm]
_tier2_apex     = 16.0;  // Apex height of the middle cone [mm]
_tier3_base     = 12.0;  // Base height of the top cone [mm]
_tier3_diameter = 6.0;   // Base diameter of the top cone [mm]

// --- Grid and numbering -------------------------------------
_number_count   = 100;   // Trees to draw, numbered 1..count [count]
_grid_columns   = 10;    // Trees per row, rows follow from the count [count]
_tree_gap       = 1.0;   // Free space between neighbouring trees [mm]
_number_height  = 4.0;   // Digit height of the engraved number [mm]
_number_depth   = 0.5;   // Engraving depth in the underside [mm]
_number_font    = "Liberation Sans:style=Bold";  // Font of the digits

// --- Computed Values ----------------------------------------
_ball_center_z = _total_height - _ball_diameter / 2;      // Ball touches the top [mm]
_tier3_apex    = _ball_center_z - _ball_embed +1;         // Cone tip inside the ball [mm]

_row_count     = ceil(_number_count / _grid_columns);     // Rows of the tree grid [count]
_columns_used  = min(_grid_columns, _number_count);       // Columns actually occupied [count]
_pitch         = _base_diameter + _tree_gap;              // Centre distance of the trees [mm]
_eps           = 0.01;                                    // Boolean tolerance [mm]

// --- Main Model ---------------------------------------------
tree_grid();

// --- Modules ------------------------------------------------
// Grid of numbered trees, row by row, centred on the origin
module tree_grid() {
    for (i = [0 : _number_count - 1])
        let (col = i % _grid_columns, row = floor(i / _grid_columns))
        translate([(col - (_columns_used - 1) / 2) * _pitch,
                   ((_row_count - 1) / 2 - row) * _pitch,
                   0])
            numbered_tree(i + 1);
}

// One tree with its number engraved into the underside
module numbered_tree(number) {
    difference() {
        christmas_tree();
        number_engraving(number);
    }
}

// Three digit numbers fit the flat underside of the bottom cone
module number_engraving(number) {
    translate([0, 0, -_eps])
        linear_extrude(height = _number_depth + _eps)
            mirror([1, 0, 0])  // readable when looking at the underside
                text(str(number),
                     size = _number_height,
                     font = _number_font,
                     halign = "center",
                     valign = "center");
}

module christmas_tree() {
    union() {
        cone_tier(_base_diameter / 2, 0, _tier1_apex, _edge_round);
        cone_tier(_tier2_diameter / 2, _tier2_base, _tier2_apex, _edge_round);
        cone_tier(_tier3_diameter / 2, _tier3_base, _tier3_apex, _edge_round);
        top_ball(_ball_diameter, _ball_center_z);
    }
}

// Cone with a rounded bottom edge, standing on height base_z
module cone_tier(max_radius, base_z, apex_z, round_radius) {
    rotate_extrude()
        polygon(points = tier_profile(max_radius, base_z, apex_z, round_radius));
}

module top_ball(diameter, center_z) {
    translate([0, 0, center_z])
        sphere(d = diameter);
}

// --- Functions ----------------------------------------------
// Closed cross section of one tier in the XZ plane, bottom edge rounded.
// The flank is the tangent from the apex to the rounding arc, so apex
// height and maximum diameter stay at the parameterised values and only
// the bottom edge is cut back.
function tier_profile(max_radius, base_z, apex_z, round_radius) =
    let (cx    = max_radius - round_radius)                  // arc centre, radial [mm]
    let (cz    = base_z + round_radius)                      // arc centre, height [mm]
    let (dist  = sqrt(cx * cx + pow(apex_z - cz, 2)))        // arc centre to apex [mm]
    let (beta  = asin(round_radius / dist))                  // tangent offset [deg]
    let (ux    = cx / dist, uz = (cz - apex_z) / dist)       // apex to arc centre, unit
    let (tlen  = sqrt(dist * dist - pow(round_radius, 2)))   // tangent length [mm]
    let (tx    = tlen * (ux * cos(beta) - uz * sin(beta)))   // tangent point, radial [mm]
    let (tz    = apex_z + tlen * (ux * sin(beta) + uz * cos(beta)))
    let (start = -90)                                        // arc starts on the underside [deg]
    let (sweep = atan2(tz - cz, tx - cx) - start)            // arc sweep [deg]
    concat(
        [[0, base_z]],
        [for (i = [0 : _round_segments])
            let (a = start + sweep * i / _round_segments)
            [cx + round_radius * cos(a), cz + round_radius * sin(a)]],
        [[0, apex_z]]
    );