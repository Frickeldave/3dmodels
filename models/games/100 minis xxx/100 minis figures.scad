// ============================================================
// Numbered Miniatures
// Geometry of the miniature figures only, every size is a parameter of
// numbered_figure(). Drawn and positioned by the set script
// "100 minis.scad", which owns the design sizes, the grid and the tray.
// Designs:
//   "christmas_tree"  three stacked cones without a trunk, topped by
//                     a small ball, rests on a flat underside
//   "star"            five pointed star with a raised centre
// ============================================================

// --- Modules ------------------------------------------------
// One figure with its number engraved into the underside
module numbered_figure(kind, number,
                       base_diameter, total_height,
                       ball_diameter, ball_embed, edge_round,
                       tier1_apex, tier2_base, tier2_diameter, tier2_apex,
                       tier3_base, tier3_diameter,
                       star_diameter, star_inner_ratio, star_rim_height,
                       star_peak_height,
                       number_height, number_depth, number_font,
                       eps = 0.01, round_segments = 8) {
    difference() {
        figure(kind             = kind,
               base_diameter    = base_diameter,
               total_height     = total_height,
               ball_diameter    = ball_diameter,
               ball_embed       = ball_embed,
               edge_round       = edge_round,
               tier1_apex       = tier1_apex,
               tier2_base       = tier2_base,
               tier2_diameter   = tier2_diameter,
               tier2_apex       = tier2_apex,
               tier3_base       = tier3_base,
               tier3_diameter   = tier3_diameter,
               star_diameter    = star_diameter,
               star_inner_ratio = star_inner_ratio,
               star_rim_height  = star_rim_height,
               star_peak_height = star_peak_height,
               round_segments   = round_segments);
        number_engraving(number, number_height, number_depth, number_font, eps);
    }
}

// Engraved number in the flat underside, mirrored so it reads from below
module number_engraving(number, height, depth, font, eps = 0.01) {
    translate([0, 0, -eps])
        linear_extrude(height = depth + eps)
            mirror([1, 0, 0])
                text(str(number), size = height, font = font,
                     halign = "center", valign = "center");
}

// --- Designs ------------------------------------------------
// Every design is centred on the origin, rests on z = 0 and offers a flat
// underside large enough for the engraved number
module figure(kind, base_diameter, total_height, ball_diameter, ball_embed,
              edge_round, tier1_apex, tier2_base, tier2_diameter, tier2_apex,
              tier3_base, tier3_diameter, star_diameter, star_inner_ratio,
              star_rim_height, star_peak_height, round_segments = 8) {
    if (kind == "christmas_tree")
        christmas_tree(base_diameter, total_height, ball_diameter, ball_embed,
                       edge_round, tier1_apex, tier2_base, tier2_diameter,
                       tier2_apex, tier3_base, tier3_diameter, round_segments);
    else if (kind == "star")
        star(star_diameter, star_inner_ratio, star_rim_height, star_peak_height);
    else
        assert(false, str("Unknown design: ", kind));
}

// --- Christmas Tree -----------------------------------------
module christmas_tree(base_diameter, total_height, ball_diameter, ball_embed,
                      edge_round, tier1_apex, tier2_base, tier2_diameter,
                      tier2_apex, tier3_base, tier3_diameter,
                      round_segments = 8) {
    ball_center_z = total_height - ball_diameter / 2;  // ball touches the top
    tier3_apex    = ball_center_z - ball_embed + 1;    // cone tip inside the ball
    union() {
        cone_tier(base_diameter / 2, 0, tier1_apex, edge_round, round_segments);
        cone_tier(tier2_diameter / 2, tier2_base, tier2_apex, edge_round,
                  round_segments);
        cone_tier(tier3_diameter / 2, tier3_base, tier3_apex, edge_round,
                  round_segments);
        translate([0, 0, ball_center_z])
            sphere(d = ball_diameter);
    }
}

// Cone with a rounded bottom edge, standing on height base_z
module cone_tier(max_radius, base_z, apex_z, round_radius, round_segments = 8) {
    rotate_extrude()
        polygon(points = tier_profile(max_radius, base_z, apex_z, round_radius,
                                      round_segments));
}

// --- Star ---------------------------------------------------
// Flat bottom, raised towards the centre. The ridge between two top
// faces runs from the centre to every point tip and forms the notch
// valleys in between.
module star(diameter, inner_ratio, rim_height, peak_height) {
    linear_extrude(height = rim_height, convexity = 10)
        polygon(points = star_outline(diameter / 2, inner_ratio));
    translate([0, 0, rim_height])
        linear_extrude(height = peak_height - rim_height, scale = 0, convexity = 10)
            polygon(points = star_outline(diameter / 2, inner_ratio));
}

// --- Functions ----------------------------------------------
// Ten vertices of a five pointed star, first point facing up
function star_outline(outer_radius, inner_ratio) =
    [for (i = [0 : 9])
        let (a = 90 + i * 36)
        (i % 2 == 0 ? outer_radius : outer_radius * inner_ratio)
            * [cos(a), sin(a)]];

// Width and depth [mm] of the star outline, the raised centre adds the height
function star_extent(outer_radius, inner_ratio) =
    let (outline = star_outline(outer_radius, inner_ratio))
    [max([for (vertex = outline) vertex[0]]) - min([for (vertex = outline) vertex[0]]),
     max([for (vertex = outline) vertex[1]]) - min([for (vertex = outline) vertex[1]])];

// Closed cross section of one tier in the XZ plane, bottom edge rounded.
// The flank is the tangent from the apex to the rounding arc, so apex
// height and maximum diameter stay at the parameterised values and only
// the bottom edge is cut back.
function tier_profile(max_radius, base_z, apex_z, round_radius, round_segments = 8) =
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
        [for (i = [0 : round_segments])
            let (a = start + sweep * i / round_segments)
            [cx + round_radius * cos(a), cz + round_radius * sin(a)]],
        [[0, apex_z]]
    );
