// ============================================================
// 100 Mini Box
// Tray with exactly 100 compartments (10 x 10 grid) for storing
// miniatures. Compartments are either rectangular cells
// (21 x 14 x 14 mm) or round holes with a configurable diameter,
// separated by 1 mm walls, 3 mm outer walls. The outer tray size
// follows the active compartment size.
// All outer walls share one height, no rim and no lid groove.
// A cylindrical scoop runs across every row so stored items can
// be gripped and lifted out of the compartments. Below the scoop
// exits a triangular groove runs along both side walls, cut through
// the front face so the lid slides on from there, and stops short of
// the rear face. The front wall carries two magnet
// pockets and is one millimetre thicker than the magnets. Every
// compartment is numbered in its floor, 1 top left to 100 bottom
// right of the rotated view. The matching lid wraps left, right,
// front and top, is flush with the rear face and carries ribs that
// snap into the side grooves plus counter magnet pockets. The lid top
// carries engraved lettering: the title on two lines and the maker mark
// with logo and web address, see the lettering block.
// _part selects the output: "box", "lid" or "both".
// The modules and layout functions are reused by "100 minis.scad", which
// derives the compartment size from the miniatures it stores.
// ============================================================

// --- Render Settings ----------------------------------------
$fn = 60;

// --- Parameters ---------------------------------------------
_grid_x            = 10;   // Compartments along X [count]
_grid_y            = 10;   // Compartments along Y [count]
_compartment_round = true; // Round holes instead of rectangular cells [bool]
_compartment_dia   = 14;   // Round compartment diameter [mm]
_compartment_x     = 21;   // Rectangular compartment footprint X [mm]
_compartment_y     = 14;   // Rectangular compartment footprint Y [mm]
_compartment_depth = 21;   // Compartment inner height [mm]
_wall_inner        = 1;    // Wall between compartments [mm]
_wall_outer        = 1.5;    // Wall around the outside (tray) [mm]
_floor_thickness   = 1.5;    // Floor thickness [mm]
_rotation_z        = 90;   // Rotation of the whole tray around Z [deg]
_grip_lift         = 0;    // Scoop axis above the tray top [mm]
_grip_overhang     = 2;    // Scoop overhang past the outer walls [mm]
_side_groove_depth    = 2;  // Triangular side groove depth [mm]
_side_groove_height   = 2;  // Triangular side groove height at the face [mm]
_side_groove_bottom   = 2;  // Groove bottom offset from the underside [mm]
_side_groove_back_gap = 5;  // Groove end offset from the rear face [mm]

_magnets_enabled    = true; // Add magnet pockets to the front wall
_magnet_diameter    = 7.2;   // Pocket diameter, magnet + clearance [mm]
_magnet_thickness   = 2.2;   // Magnet thickness = pocket depth [mm]
_magnet_cell        = 2;   // Compartment carrying a magnet (mirrored) [index]

_numbers_enabled   = true; // Engrave compartment numbers [bool]
_number_depth      = 1;    // Engraving depth [mm]

// --- Lid ----------------------------------------------------
_part              = "both"; // Output: "box", "lid" or "both" [string]
_lid_clearance     = 0.2;  // Play between box and lid walls [mm]
_lid_thickness     = 1.5;    // Lid material thickness, walls and top [mm]
_lid_rib_clear     = 0.2;  // Play between rib and side groove [mm]

// --- Lid Lettering ------------------------------------------
// Laid out on a page frame centred on the lid top: X to the right of the
// drawing, Y towards the rear, so the offsets can be read off the render.
_lid_lettering     = true; // Engrave the lettering into the lid top [bool]
_lid_label_lines   = ["100 Minis", "Christmas trees"];  // Lines of the title [string list]
_lid_label_sizes   = [13, 10];  // Cap height per line, last value repeats [mm]
_lid_label_gap     = 19;   // Distance between the title line centres [mm]
_lid_label_offset  = [0, 32];  // Centre of the first title line [mm]
_lid_label_font    = "Liberation Sans:style=Bold";  // Font of all lettering
_lid_logo_file     = "Logo_Flat-Black.svg";  // Vector logo, empty hides it
_lid_logo_height   = 16;   // Logo height [mm]
_lid_logo_aspect   = 1.134;  // Logo width over height, places the brand text [ratio]
_lid_logo_offset   = [-61.6, -64.8];  // Centre of the logo [mm]
_lid_brand_text    = "frickeldave.de/handmade";  // Line right of the logo
_lid_brand_size    = 6;    // Cap height of that line [mm]
_lid_brand_gap     = 6;    // Free space between logo and brand text [mm]
_lid_lettering_depth = 0.8;  // Engraving depth in the lid top [mm]

// --- Computed Values ----------------------------------------
_eps         = 0.01;                                     // Boolean tolerance [mm]
_cell_w      = _compartment_round ? _compartment_dia : _compartment_x;  // Active cell width [mm]
_cell_h      = _compartment_round ? _compartment_dia : _compartment_y;  // Active cell height [mm]
_grip_radius = min(_compartment_depth - 4, _cell_w / 2); // Scoop radius, fits one row [mm]
_grip_z_from = _side_groove_bottom + _side_groove_height; // Scoop starts at the groove top [mm]
_number_size = min(_cell_w, _cell_h) * 0.45;             // Engraved digit height [mm]
_magnet_z    = tray_magnet_z(_floor_thickness, _compartment_depth);  // Pocket height [mm]

// --- Main Model ---------------------------------------------
if (_part == "box" || _part == "both")
    rotate([0, 0, _rotation_z])
        box(grid_x          = _grid_x,
            grid_y          = _grid_y,
            cell_x          = _compartment_x,
            cell_y          = _compartment_y,
            cell_depth      = _compartment_depth,
            cell_round      = _compartment_round,
            cell_diameter   = _compartment_dia,
            wall_inner      = _wall_inner,
            wall_outer      = _wall_outer,
            floor_thickness = _floor_thickness,
            grip_radius     = _grip_radius,
            grip_lift       = _grip_lift,
            grip_overhang   = _grip_overhang,
            grip_z_from     = _grip_z_from,
            groove_depth    = _side_groove_depth,
            groove_height   = _side_groove_height,
            groove_bottom   = _side_groove_bottom,
            groove_back_gap = _side_groove_back_gap,
            magnets         = _magnets_enabled,
            magnet_diameter = _magnet_diameter,
            magnet_thickness = _magnet_thickness,
            magnet_cell     = _magnet_cell,
            magnet_z        = _magnet_z,
            numbers         = _numbers_enabled,
            number_size     = _number_size,
            number_depth    = _number_depth,
            number_angle    = _rotation_z,
            eps             = _eps);

// In "both" mode the lid is shown lifted off the box
if (_part == "lid" || _part == "both")
    rotate([0, 0, _rotation_z])
        translate([0, 0, _part == "both" ? _floor_thickness + _compartment_depth + 20 : 0])
            lid(grid_x          = _grid_x,
                grid_y          = _grid_y,
                cell_x          = _compartment_x,
                cell_y          = _compartment_y,
                cell_depth      = _compartment_depth,
                cell_round      = _compartment_round,
                cell_diameter   = _compartment_dia,
                wall_inner      = _wall_inner,
                wall_outer      = _wall_outer,
                floor_thickness = _floor_thickness,
                groove_depth    = _side_groove_depth,
                groove_height   = _side_groove_height,
                groove_bottom   = _side_groove_bottom,
                groove_back_gap = _side_groove_back_gap,
                magnets         = _magnets_enabled,
                magnet_diameter = _magnet_diameter,
                magnet_thickness = _magnet_thickness,
                magnet_cell     = _magnet_cell,
                magnet_z        = _magnet_z,
                clearance       = _lid_clearance,
                thickness       = _lid_thickness,
                rib_clearance   = _lid_rib_clear,
                lettering       = _lid_lettering,
                lettering_depth = _lid_lettering_depth,
                lettering_angle = _rotation_z,
                label_lines     = _lid_label_lines,
                label_sizes     = _lid_label_sizes,
                label_gap       = _lid_label_gap,
                label_offset    = _lid_label_offset,
                label_font      = _lid_label_font,
                logo_file       = _lid_logo_file,
                logo_height     = _lid_logo_height,
                logo_aspect     = _lid_logo_aspect,
                logo_offset     = _lid_logo_offset,
                brand_text      = _lid_brand_text,
                brand_size      = _lid_brand_size,
                brand_gap       = _lid_brand_gap,
                eps             = _eps);

// --- Modules ------------------------------------------------
module box(grid_x, grid_y, cell_x, cell_y, cell_depth,
           cell_round, cell_diameter,
           wall_inner, wall_outer, floor_thickness,
           grip_radius, grip_lift, grip_overhang, grip_z_from,
           groove_depth, groove_height, groove_bottom, groove_back_gap,
           magnets, magnet_diameter, magnet_thickness, magnet_cell, magnet_z,
           numbers, number_size, number_depth, number_angle,
           eps = 0.01) {
    assert(grid_x * grid_y == 100, "Grid must contain exactly 100 compartments");

    cell         = cell_size(cell_round, cell_x, cell_y, cell_diameter);
    cell_w       = cell[0];
    cell_h       = cell[1];
    pitch_x      = cell_w + wall_inner;
    pitch_y      = cell_h + wall_inner;
    outer        = tray_outer(grid_x, grid_y, cell_w, cell_h, wall_inner, wall_outer);
    outer_x      = outer[0];
    outer_y      = outer[1];
    total_height = floor_thickness + cell_depth;

    echo(str("Tray size: ", outer_x, " x ", outer_y, " x ", total_height, " mm"));

    groove_z_top = groove_bottom + groove_height;
    front_extra  = tray_front_extra(magnets, magnet_thickness, wall_outer);

    assert(!magnets || (magnet_diameter < cell_h && 2 * magnet_cell < grid_y),
           "Magnet pockets must fit into two separate compartments");

    // Drawn as one solid: the hundred compartments plus the scoops overrun the
    // CSG normalisation of the preview, which then stays empty or shows gaps.
    translate([-(outer_x - front_extra) / 2, -outer_y / 2, 0])
        render()
            difference() {
                outer_body(outer_x, outer_y, total_height, front_extra);
                translate([0, 0, floor_thickness])
                    compartments(grid_x, grid_y, cell_w, cell_h, cell_depth,
                                 cell_round, cell_diameter,
                                 wall_outer, pitch_x, pitch_y, eps);
                grip_scoops(grid_x, cell_w, wall_outer, pitch_x, outer_y,
                            grip_radius, total_height + grip_lift, grip_overhang,
                            grip_z_from);
                side_grooves(outer_x, outer_y, groove_depth, groove_height,
                             groove_z_top, groove_back_gap, front_extra, eps);
                if (magnets)
                    magnet_pockets(-front_extra, wall_outer, pitch_y, cell_h,
                                   magnet_cell, grid_y, magnet_diameter,
                                   magnet_thickness, magnet_z, 1, eps);
                if (numbers)
                    compartment_numbers(grid_x, grid_y, cell_w, cell_h, wall_outer,
                                        pitch_x, pitch_y, number_size, number_depth,
                                        floor_thickness, number_angle, eps);
            }
}

// Outer shell, front wall (-X side) grown outwards by front_extra
module outer_body(w, h, height, front_extra) {
    translate([-front_extra, 0, 0])
        cube([w + front_extra, h, height]);
}

// All inner cavities, open towards the top, rectangular or round
module compartments(grid_x, grid_y, cell_x, cell_y, cell_depth,
                    cell_round, cell_diameter,
                    wall_outer, pitch_x, pitch_y, eps = 0.01) {
    for (ix = [0 : grid_x - 1])
        for (iy = [0 : grid_y - 1])
            translate([wall_outer + ix * pitch_x + cell_x / 2,
                       wall_outer + iy * pitch_y + cell_y / 2,
                       -eps])
                if (cell_round)
                    cylinder(d = cell_diameter, h = cell_depth + 2 * eps);
                else
                    translate([-cell_x / 2, -cell_y / 2])
                        cube([cell_x, cell_y, cell_depth + 2 * eps]);
}

// Cylindrical scoops, one per row, running over the full tray width. The cut
// starts at z_from so the side groove below it stays intact.
module grip_scoops(grid_x, cell_x, wall_outer, pitch_x, length,
                   radius, z_axis, overhang, z_from = 0) {
    cut_length = length + overhang;
    for (ix = [0 : grid_x - 1])
        translate([wall_outer + ix * pitch_x + cell_x / 2, length / 2, z_axis])
            intersection() {
                rotate([90, 0, 0])
                    cylinder(r = radius, h = cut_length, center = true);
                translate([-radius - 1, -cut_length / 2, z_from - z_axis])
                    cube([2 * radius + 2, cut_length, radius + z_axis - z_from + 1]);
            }
}

// Triangular grooves on both side walls, running through the front face so
// the lid ribs can slide in, and stopping groove_back_gap short of the rear
module side_grooves(w, h, depth, height, z_top, back_gap, front_extra = 0,
                    eps = 0.01) {
    length   = w + front_extra - back_gap + eps;
    center_x = (w - back_gap - front_extra - eps) / 2;
    translate([center_x, -eps, 0])
        groove_prism(length, depth, height, z_top, eps);
    translate([center_x, h + eps, 0])
        rotate([0, 0, 180])
            groove_prism(length, depth, height, z_top, eps);
}

// Triangular prism, apex pointing into the wall (+Y), running along X
module groove_prism(length, depth, height, z_top, eps = 0.01) {
    z_low = z_top - height;
    z_mid = z_top - height / 2;
    rotate([0, 0, 90])
        rotate([90, 0, 0])
            linear_extrude(height = length, center = true)
                polygon([[0, z_low], [0, z_top], [depth + eps, z_mid]]);
}

// Two blind magnet pockets in the front wall, centred in a compartment
// so no divider wall crosses the opening. direction = +1 drills towards
// +X (from outside), -1 towards -X (from inside).
module magnet_pockets(x_face, wall, pitch_y, cell_y, cell_index, count_y,
                      diameter, depth, z, direction, eps = 0.01) {
    for (index = [cell_index, count_y - 1 - cell_index])
        translate([x_face - direction * eps,
                   wall + index * pitch_y + cell_y / 2, z])
            rotate([0, direction * 90, 0])
                cylinder(d = diameter, h = depth);
}

// Lid wrapping left, right, front and top. Open at the rear and flush
// with the rear face of the box. Triangular ribs snap into the side
// grooves, magnet pockets in the front wall face the box magnets.
module lid(grid_x, grid_y, cell_x, cell_y, cell_depth,
           cell_round, cell_diameter,
           wall_inner, wall_outer, floor_thickness,
           groove_depth, groove_height, groove_bottom, groove_back_gap,
           magnets, magnet_diameter, magnet_thickness, magnet_cell, magnet_z,
           clearance, thickness, rib_clearance,
           lettering = false, lettering_depth = 0.8, lettering_angle = 0,
           label_lines = [], label_sizes = 10, label_gap = 10,
           label_offset = [0, 0], label_font = "Liberation Sans:style=Bold",
           logo_file = "", logo_height = 10, logo_aspect = 1.134,
           logo_offset = [0, 0],
           brand_text = "", brand_size = 5, brand_gap = 5,
           eps = 0.01) {
    // same layout as the box so both parts match
    cell         = cell_size(cell_round, cell_x, cell_y, cell_diameter);
    cell_w       = cell[0];
    cell_h       = cell[1];
    outer        = tray_outer(grid_x, grid_y, cell_w, cell_h, wall_inner, wall_outer);
    outer_x      = outer[0];
    outer_y      = outer[1];
    total_height = floor_thickness + cell_depth;
    pitch_y      = cell_h + wall_inner;
    front_extra  = tray_front_extra(magnets, magnet_thickness, wall_outer);

    wall_front = magnets ? max(thickness, magnet_thickness + 1) : thickness;
    face_x     = -(front_extra + clearance);
    rib_depth  = groove_depth - rib_clearance;
    rib_x0     = face_x - eps;
    rib_x1     = outer_x - groove_back_gap - rib_clearance;
    // The lettering is laid out around the middle of the closed lid top
    top_z        = total_height + clearance + thickness;
    decor_center = [(-front_extra - clearance - wall_front + outer_x) / 2, outer_y / 2];

    translate([-(outer_x - front_extra) / 2, -outer_y / 2, 0])
        difference() {
            union() {
                difference() {
                    block([face_x - wall_front, -(clearance + thickness), 0],
                          [outer_x, outer_y + clearance + thickness,
                           total_height + clearance + thickness]);
                    block([face_x, -clearance, -thickness],
                          [outer_x + 1, outer_y + clearance,
                           total_height + clearance]);
                }
                translate([(rib_x0 + rib_x1) / 2, -clearance, 0])
                    groove_prism(rib_x1 - rib_x0, rib_depth, groove_height,
                                 groove_bottom + groove_height, eps);
                translate([(rib_x0 + rib_x1) / 2, outer_y + clearance, 0])
                    rotate([0, 0, 180])
                        groove_prism(rib_x1 - rib_x0, rib_depth, groove_height,
                                     groove_bottom + groove_height, eps);
            }
            if (magnets)
                magnet_pockets(face_x, wall_outer, pitch_y, cell_h,
                               magnet_cell, grid_y, magnet_diameter,
                               magnet_thickness, magnet_z, -1, eps);
            if (lettering)
                lid_lettering(center      = decor_center,
                              z_top       = top_z,
                              angle       = lettering_angle,
                              depth       = lettering_depth,
                              lines       = label_lines,
                              sizes       = label_sizes,
                              line_gap    = label_gap,
                              font        = label_font,
                              offset      = label_offset,
                              logo        = logo_file,
                              logo_height = logo_height,
                              logo_aspect = logo_aspect,
                              logo_offset = logo_offset,
                              brand       = brand_text,
                              brand_size  = brand_size,
                              brand_gap   = brand_gap,
                              eps         = eps);
        }
}

// Engraved lid top: the title lines centred on offset and the maker mark with
// logo and web address next to it, cut into the closed lid. sizes holds one cap
// height per line, the last entry repeats. The whole block is turned by -angle,
// so it reads upright once the lid is rotated into the drawing like the
// numbers.
module lid_lettering(center, z_top, angle, depth,
                     lines, sizes, line_gap, font, offset,
                     logo, logo_height, logo_aspect, logo_offset,
                     brand, brand_size, brand_gap, eps = 0.01) {
    logo_w = logo_height * logo_aspect;
    translate([center[0], center[1], z_top - depth])
        rotate([0, 0, -angle]) {
            for (i = [0 : len(lines) - 1])
                let (line_size = is_list(sizes) ? sizes[min(i, len(sizes) - 1)]
                                                : sizes)
                    translate([offset[0], offset[1] - i * line_gap, 0])
                        linear_extrude(height = depth + eps)
                            text(lines[i], size = line_size, font = font,
                                 halign = "center", valign = "center");
            if (logo != "")
                translate([logo_offset[0], logo_offset[1], 0])
                    linear_extrude(height = depth + eps)
                        resize([0, logo_height], auto = true)
                            import(logo, center = true);
            if (brand != "")
                translate([logo_offset[0] + logo_w / 2 + brand_gap,
                           logo_offset[1], 0])
                    linear_extrude(height = depth + eps)
                        text(brand, size = brand_size, font = font,
                             halign = "left", valign = "center");
        }
}

// Axis aligned block between two opposite corners
module block(p0, p1) {
    translate([min(p0[0], p1[0]), min(p0[1], p1[1]), min(p0[2], p1[2])])
        cube([abs(p1[0] - p0[0]), abs(p1[1] - p0[1]), abs(p1[2] - p0[2])]);
}

// Engraved compartment numbers in the floor, 1 at the top left of the
// rotated view, increasing left to right and row by row up to 100.
// The glyphs are counter-rotated so they read upright in that view.
module compartment_numbers(grid_x, grid_y, cell_w, cell_h, wall_outer,
                           pitch_x, pitch_y, size, depth, z_floor, angle,
                           eps = 0.01) {
    for (ix = [0 : grid_x - 1])
        for (iy = [0 : grid_y - 1])
            translate([wall_outer + ix * pitch_x + cell_w / 2,
                       wall_outer + iy * pitch_y + cell_h / 2,
                       z_floor - depth])
                rotate([0, 0, -angle])
                    linear_extrude(height = depth + eps)
                        text(str((grid_x - 1 - ix) * grid_y + (grid_y - iy)),
                             size = size, halign = "center", valign = "center");
}

// --- Functions ----------------------------------------------
// Footprint [x, y] of one compartment, round holes use the diameter twice
function cell_size(cell_round, cell_x, cell_y, cell_diameter) =
    cell_round ? [cell_diameter, cell_diameter] : [cell_x, cell_y];

// Outer tray footprint [x, y] without the front wall grown by a magnet pocket
function tray_outer(grid_x, grid_y, cell_w, cell_h, wall_inner, wall_outer) =
    [2 * wall_outer + grid_x * cell_w + (grid_x - 1) * wall_inner,
     2 * wall_outer + grid_y * cell_h + (grid_y - 1) * wall_inner];

// Extra front wall thickness needed to house a magnet pocket
function tray_front_extra(magnets, magnet_thickness, wall_outer) =
    magnets ? max(0, magnet_thickness + 1 - wall_outer) : 0;

// Middle height of a compartment wall, where the magnet pockets sit
function tray_magnet_z(floor_thickness, cell_depth) =
    floor_thickness + cell_depth / 2;
