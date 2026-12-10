// ============================================================
// 100 Mini Set
// Controls and draws the complete set in one render: the 100 numbered
// miniatures, the box that stores them and the matching lid. Figures,
// box and lid rest on z = 0 in print orientation and line up along X.
// Every part has its own switch, so figures, box and lid can be exported
// one by one. The lid top carries engraved lettering, see the lettering
// block. Every compartment is _fit_clearance wider, deeper and higher
// than the figure it holds. The mapping block decides how the box is drawn
// for the selected design:
//   "christmas_tree"  round holes, diameter from the largest footprint
//   "star"            rectangular compartments, width and depth from
//                     the star outline, the raised centre sets the height
// The geometry libraries hold no sizes of their own:
//   "100 minis figures.scad"  figure geometry
//   "100 minis box.scad"      tray and lid
// ============================================================

// --- Render Settings ----------------------------------------
$fn = 60;

// --- Sources ------------------------------------------------
use <./100 minis figures.scad>
use <./100 minis box.scad>

// --- Design Selection ---------------------------------------

// Available design options: 
// - christmas_tree
// - star
_design = "christmas_tree"; // Figure design, see the two size blocks below [string]

_figures_enabled   = true;  // Draw the figures [bool]
_box_enabled       = true;  // Draw the box (tray) [bool]
_lid_enabled       = true;  // Draw the matching lid, works without the box [bool]

// --- Christmas Tree -----------------------------------------
_tree_base_diameter  = 13.0;  // Largest diameter, base of the bottom cone [mm]
_tree_total_height   = 20.0;  // Overall height including the top ball [mm]
_tree_ball_diameter  = 3.0;   // Diameter of the ball on top [mm]
_tree_ball_embed     = 0.1;   // Depth the top cone tip sinks into the ball [mm]
_tree_edge_round     = 0.4;   // Radius of the rounded cone bottom edges [mm]
_tree_tier1_apex     = 13.0;  // Apex height of the bottom cone [mm]
_tree_tier2_base     = 6.0;   // Base height of the middle cone [mm]
_tree_tier2_diameter = 10.0;  // Base diameter of the middle cone [mm]
_tree_tier2_apex     = 16.0;  // Apex height of the middle cone [mm]
_tree_tier3_base     = 12.0;  // Base height of the top cone [mm]
_tree_tier3_diameter = 6.0;   // Base diameter of the top cone [mm]

// --- Star ---------------------------------------------------
_star_diameter    = 20.0;   // Diameter of the circle through the points [mm]
_star_inner_ratio = 0.382;  // Inner to outer radius, 0.382 = pentagram [ratio]
_star_rim_height  = 1.0;    // Flat body height along the outline [mm]
_star_peak_height = 4.0;    // Height at the raised centre [mm]

// --- Figure Grid and Numbering ------------------------------
_number_count  = 100;   // Parts to draw, numbered 1..count [count]
_grid_columns  = 10;    // Parts per row, rows follow from the count [count]
_grid_gap      = 1.0;   // Free space between neighbouring parts [mm]
_number_height = 5.0;   // Digit height, three digits must fit [mm]
_number_depth  = 0.5;   // Engraving depth in the underside [mm]
_number_font   = "Liberation Sans:style=Bold";  // Font of the digits

// --- Fit ----------------------------------------------------
_fit_clearance = 1.0;  // Compartment oversize over the figure, each axis [mm]

// --- Box ----------------------------------------------------
_wall_inner           = 1;    // Wall between compartments [mm]
_wall_outer           = 2.5;  // Wall around the outside of the tray [mm]
_floor_thickness      = 1.5;  // Tray floor [mm]
_tray_rotation        = 90;   // Rotation around Z, keeps cells aligned to the figures [deg]
_grip_lift            = 0;    // Scoop axis from the tray top, negative narrows the notch [mm]
_grip_overhang        = 2;    // Scoop overhang past the outer walls [mm]
_side_groove_depth    = 2;    // Triangular side groove depth [mm]
_side_groove_height   = 2;    // Triangular side groove height [mm]
_side_groove_bottom   = 2;    // Groove bottom offset from the underside [mm]
_side_groove_back_gap = 5;    // Groove end offset from the rear face [mm]

// --- Magnets and Lid ----------------------------------------
_magnet_diameter  = 7.2;   // Pocket diameter, magnet + clearance [mm]
_magnet_thickness = 2.2;   // Magnet thickness = pocket depth [mm]
_magnet_cell      = 2;     // Compartment carrying a magnet (mirrored) [index]
_lid_clearance    = 0.2;   // Play between box and lid walls [mm]
_lid_thickness    = 1.5;   // Lid material thickness, walls and top [mm]
_lid_rib_clear    = 0.2;   // Play between rib and side groove [mm]

// --- Lid Lettering ------------------------------------------
// Layout on a page frame centred on the lid top: X to the right of the
// drawing, Y towards the rear, so the offsets read like the render.
_lid_lettering     = true;  // Engrave the lettering into the lid top [bool]
_lid_label_lines   = ["100 Minis", "Christmas trees"];  // Lines of the title [string list]
_lid_label_sizes   = [13, 7.5];  // Cap height per line, last value repeats [mm]
_lid_label_gap     = 29;    // Distance between the title line centres [mm]
_lid_label_offset  = [0, 32];  // Centre of the first title line [mm]
_lid_label_font    = "Liberation Sans:style=Bold";  // Font of all lettering
_lid_logo_file     = "Logo_Flat-Black.svg";  // Vector logo next to the model, empty hides it
_lid_logo_height   = 16;    // Logo height [mm]
_lid_logo_aspect   = 1.134; // Logo width over height, places the brand text [ratio]
_lid_logo_offset   = [-61.6, -64.8];  // Centre of the logo [mm]
_lid_brand_text    = "frickeldave.de/handmade";  // Line right of the logo
_lid_brand_size    = 6;     // Cap height of that line [mm]
_lid_brand_gap     = 8;     // Free space between logo and brand text [mm]
_lid_lettering_depth = 0.8; // Engraving depth in the lid top [mm]

// --- Numbers and Layout -------------------------------------
_numbers_enabled   = true;  // Engrave compartment numbers [bool]
_cell_number_depth = 1;     // Engraving depth in the compartment floor [mm]
_cell_number_scale = 0.45;  // Digit height as a fraction of the smaller cell side [ratio]
_set_gap           = 5;     // Free space between the printed parts [mm]

// --- Mapping: design -> footprint and compartment -----------
// One row per design, a new design needs an entry in both expressions.
// Round holes use the largest footprint axis as diameter, cells use the
// footprint width and depth, the height always comes from the figure.
_figure            = _design == "christmas_tree"
                   ? [_tree_base_diameter, _tree_base_diameter, _tree_total_height]
                   : _design == "star"
                   ? let (extent = star_extent(_star_diameter / 2, _star_inner_ratio))
                         [extent[0], extent[1], _star_peak_height]
                   : assert(false, str("Unknown design: ", _design)) [0, 0, 0];  // [w, d, h]
_figure_slot       = _design == "christmas_tree" ? _tree_base_diameter : _star_diameter;
_compartment_round = _design == "christmas_tree" ? true     // round holes
                   : _design == "star"           ? false    // rectangular cells
                   : assert(false, str("No compartment mapping for design: ", _design));
_cell_dia          = max(_figure[0], _figure[1]) + _fit_clearance;  // Hole diameter [mm]
_cell_x            = _compartment_round ? _cell_dia : _figure[0] + _fit_clearance;
_cell_y            = _compartment_round ? _cell_dia : _figure[1] + _fit_clearance;
_cell_depth        = _figure[2] + _fit_clearance;      // Compartment height [mm]

// --- Computed Values ----------------------------------------
// The tray grid mirrors the figure grid, so cell numbers match part numbers
_grid_x = _grid_columns;
_grid_y = ceil(_number_count / _grid_columns);

_row_count    = ceil(_number_count / _grid_columns);   // Rows of the figure sheet [count]
_columns_used = min(_grid_columns, _number_count);     // Columns occupied by figures [count]
_figure_pitch = _figure_slot + _grid_gap;              // Centre distance of the parts [mm]

// Grip scoop: one scoop per column cuts a notch into the row walls so the
// part can be pinched out. The radius is as generous as the tray allows,
// capped at half a cell so the wall between two columns stays intact, and
// the cut itself starts at the top of the side groove so the lid rib still
// has its groove all the way along the wall.
_tray_height      = _floor_thickness + _cell_depth;               // Overall tray height [mm]
_groove_top       = _side_groove_bottom + _side_groove_height;    // Upper edge of the side groove [mm]
_grip_radius      = min(_cell_x / 2, _tray_height);
_grip_z_from      = _groove_top;                                  // Lowest point of the notch [mm]
_cell_number_size = min(_cell_x, _cell_y) * _cell_number_scale;  // Digit height [mm]
_magnet_z         = tray_magnet_z(_floor_thickness, _cell_depth);
// A pocket needs a wall as tall as the magnet, flatter trays drop them
_magnets_enabled  = _cell_depth >= _magnet_diameter;

// Footprints and positions, the shown parts line up along X centred on the origin
_tray_xy     = tray_outer(_grid_x, _grid_y, _cell_x, _cell_y, _wall_inner, _wall_outer);
_front_extra = tray_front_extra(_magnets_enabled, _magnet_thickness, _wall_outer);
_tray_turned = (_tray_rotation % 180) != 0;            // Rotation swaps width and depth
_box_w       = _tray_turned ? _tray_xy[1] : _tray_xy[0] + _front_extra;
_figures_w   = (_columns_used - 1) * _figure_pitch + _figure_slot;  // Width of the sheet [mm]
_lid_w       = _box_w + 2 * (_lid_clearance + _lid_thickness);  // Lid wraps the outside
// Only the drawn parts get a slot in the row, the gaps sit between slots
_gap_after_figures = (_figures_enabled && (_box_enabled || _lid_enabled)) ? _set_gap : 0;
_gap_after_box     = (_box_enabled && _lid_enabled) ? _set_gap : 0;
_row_width   = (_figures_enabled ? _figures_w : 0)
               + (_box_enabled ? _box_w : 0)
               + (_lid_enabled ? _lid_w : 0)
               + _gap_after_figures + _gap_after_box;
_start_x     = -_row_width / 2;
_figures_cx  = _start_x + (_figures_enabled ? _figures_w / 2 : 0);
_box_cx      = _start_x + (_figures_enabled ? _figures_w + _gap_after_figures : 0)
               + (_box_enabled ? _box_w / 2 : 0);
_lid_cx      = _start_x + (_figures_enabled ? _figures_w + _gap_after_figures : 0)
               + (_box_enabled ? _box_w + _gap_after_box : 0)
               + _lid_w / 2;

// --- Main Model ---------------------------------------------
if (_figures_enabled)
    translate([_figures_cx, 0, 0])
        figures();

if (_box_enabled)
    translate([_box_cx, 0, 0])
        rotate([0, 0, _tray_rotation])
            tray();

if (_lid_enabled)
    translate([_lid_cx, 0, 0])
        rotate([0, 0, _tray_rotation])
            tray_lid();

// --- Modules ------------------------------------------------
// The 100 figures, row by row, centred on the origin
module figures() {
    for (i = [0 : _number_count - 1])
        let (col = i % _grid_columns, row = floor(i / _grid_columns))
            translate([(col - (_columns_used - 1) / 2) * _figure_pitch,
                       ((_row_count - 1) / 2 - row) * _figure_pitch,
                       0])
                numbered_figure(kind             = _design,
                                number           = i + 1,
                                base_diameter    = _tree_base_diameter,
                                total_height     = _tree_total_height,
                                ball_diameter    = _tree_ball_diameter,
                                ball_embed       = _tree_ball_embed,
                                edge_round       = _tree_edge_round,
                                tier1_apex       = _tree_tier1_apex,
                                tier2_base       = _tree_tier2_base,
                                tier2_diameter   = _tree_tier2_diameter,
                                tier2_apex       = _tree_tier2_apex,
                                tier3_base       = _tree_tier3_base,
                                tier3_diameter   = _tree_tier3_diameter,
                                star_diameter    = _star_diameter,
                                star_inner_ratio = _star_inner_ratio,
                                star_rim_height  = _star_rim_height,
                                star_peak_height = _star_peak_height,
                                number_height    = _number_height,
                                number_depth     = _number_depth,
                                number_font      = _number_font);
}

// Tray with one compartment per figure, sized by the mapping above
module tray() {
    assert(_grid_x * _grid_y == _number_count,
           str("Tray grid covers ", _grid_x * _grid_y, " parts, but ",
               _number_count, " figures are drawn"));
    assert(_groove_top < _tray_height,
           str("Side groove ends at ", _groove_top, " mm, the tray is ",
               _tray_height, " mm high, the grip scoop needs room above it"));

    box(grid_x           = _grid_x,
        grid_y           = _grid_y,
        cell_x           = _cell_x,
        cell_y           = _cell_y,
        cell_depth       = _cell_depth,
        cell_round       = _compartment_round,
        cell_diameter    = _cell_dia,
        wall_inner       = _wall_inner,
        wall_outer       = _wall_outer,
        floor_thickness  = _floor_thickness,
        grip_radius      = _grip_radius,
        grip_lift        = _grip_lift,
        grip_overhang    = _grip_overhang,
        grip_z_from      = _grip_z_from,
        groove_depth     = _side_groove_depth,
        groove_height    = _side_groove_height,
        groove_bottom    = _side_groove_bottom,
        groove_back_gap  = _side_groove_back_gap,
        magnets          = _magnets_enabled,
        magnet_diameter  = _magnet_diameter,
        magnet_thickness = _magnet_thickness,
        magnet_cell      = _magnet_cell,
        magnet_z         = _magnet_z,
        numbers          = _numbers_enabled,
        number_size      = _cell_number_size,
        number_depth     = _cell_number_depth,
        number_angle     = _tray_rotation);
}

// Lid belonging to the tray, laid out next to it
module tray_lid() {
    lid(grid_x           = _grid_x,
        grid_y           = _grid_y,
        cell_x           = _cell_x,
        cell_y           = _cell_y,
        cell_depth       = _cell_depth,
        cell_round       = _compartment_round,
        cell_diameter    = _cell_dia,
        wall_inner       = _wall_inner,
        wall_outer       = _wall_outer,
        floor_thickness  = _floor_thickness,
        groove_depth     = _side_groove_depth,
        groove_height    = _side_groove_height,
        groove_bottom    = _side_groove_bottom,
        groove_back_gap  = _side_groove_back_gap,
        magnets          = _magnets_enabled,
        magnet_diameter  = _magnet_diameter,
        magnet_thickness = _magnet_thickness,
        magnet_cell      = _magnet_cell,
        magnet_z         = _magnet_z,
        clearance        = _lid_clearance,
        thickness        = _lid_thickness,
        rib_clearance    = _lid_rib_clear,
        lettering        = _lid_lettering,
        lettering_depth  = _lid_lettering_depth,
        lettering_angle  = _tray_rotation,
        label_lines      = _lid_label_lines,
        label_sizes      = _lid_label_sizes,
        label_gap        = _lid_label_gap,
        label_offset     = _lid_label_offset,
        label_font       = _lid_label_font,
        logo_file        = _lid_logo_file,
        logo_height      = _lid_logo_height,
        logo_aspect      = _lid_logo_aspect,
        logo_offset      = _lid_logo_offset,
        brand_text       = _lid_brand_text,
        brand_size       = _lid_brand_size,
        brand_gap        = _lid_brand_gap);
}
