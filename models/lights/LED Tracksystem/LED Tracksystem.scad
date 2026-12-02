// ============================================================
// LED Tracksystem – Kabelkanal
// ============================================================
// Querschnitt nach "LED Track Skizze.png":
//   - Diffusor (oben aufklickbar)
//   - Kanal (fest 30 mm breit x 20 mm hoch)
//   - Klammer (eingesetzt, hält den LED-Streifen mittig fest)
//   - LED-Streifen (mittig, Breite/Höhe konfigurierbar)
//
// Alle Teile werden als extrudierte Querschnittsprofile erzeugt.
// Länge des Kanals konfigurierbar (Default 240 mm).
// ============================================================

// --- Render Settings ----------------------------------------
$fn = 60;

// --- Parameters ---------------------------------------------

// Kanal (fest)
_channel_width   = 30;   // Außenbreite [mm]
_channel_height  = 20;   // Außenhöhe [mm]
_channel_wall    = 1.5;  // Seitenwandstärke [mm]
_channel_bottom  = 1.5;  // Bodenstärke [mm]
_chamfer         = 2;    // 45°-Fase an den unteren Außenecken [mm]

// Hals / Diffusor-Aufnahme
_neck_height     = 4;    // Höhe des eingezogenen Halses [mm]

// Diffusor
_diffuser_top     = 1.5;  // Stärke der Deckplatte [mm]
_diffuser_leg     = 1.2;  // Stärke der Schenkel [mm]
_diffuser_chamfer = 2;    // 45°-Fase an den oberen Außenecken [mm]
_snap_depth       = 0.35; // Rasttiefe (Wulst/Nut) [mm]
_snap_height      = 0.8;  // Rasthöhe [mm]

// Klammer
_clamp_t          = 1.2;  // Materialstärke [mm]
_clamp_slot       = 3;    // Schlitzbreite im Andrucksteg [mm]

// LED-Streifen
_led_width        = 8;    // Breite [mm]
_led_height       = 2;    // Höhe [mm]

// Allgemein
_length           = 240;  // Länge des Kanals [mm]
_clearance        = 0.2;  // Spiel für Einschub/Drucktoleranz [mm]
_layout           = "assembled"; // "assembled" | "print"
_show_channel     = true;  // Kanal rendern
_show_diffuser    = true;  // Diffusor rendern
_show_clamp       = true;  // Klammer rendern
_show_led         = true;  // LED-Streifen rendern

// --- Computed Values ----------------------------------------
_eps        = 0.01;  // Überstand für saubere Differenz-Schnitte
_W          = _channel_width;
_H          = _channel_height;
_floor      = _channel_bottom;                  // Kanalboden innen [mm]
_neck_inset = _diffuser_leg;                    // Einzug Hals = Schenkelstärke (bündig)
_neck_z     = _H - _neck_height;                // Unterkante Hals [mm]
_strip_top  = _floor + _led_height;             // Oberkante LED-Streifen [mm]
_clamp_x_bot = _channel_wall + _clearance;                    // Klammer außen unten (Körperbereich)
_clamp_x_top = _neck_inset + _channel_wall + _clearance;      // Klammer außen oben (Halsbereich)

// --- Main Model ---------------------------------------------
if (_layout == "assembled") {
    if (_show_channel)  color("red")    channel();
    if (_show_led)      color("silver") led_strip();
    if (_show_clamp)    color("green")  clamp();
    if (_show_diffuser) color("blue")   diffuser();
} else { // "print": Teile getrennt auf der Druckfläche
    _px = _channel_width + 15;  // Abstand zwischen den Teilen
    if (_show_channel)  color("red")    translate([0,     0, 0])          channel();
    if (_show_clamp)    color("green")  translate([_px,   0, -_strip_top]) clamp();
    if (_show_diffuser) color("blue")   translate([2*_px, 0, -_neck_z])    diffuser();
    if (_show_led)      color("silver") translate([3*_px, 0, -_floor])     led_strip();
}

// --- Modules ------------------------------------------------

// Kanal: U-Profil mit Hals, Rastwulst und 45°-Fasen unten
module channel() {
    rotate([90, 0, 0])
        linear_extrude(height = _length)
            difference() {
                polygon(points = channel_solid_profile());
                polygon(points = channel_cavity_profile());
            }
}

// Außenkontur des Kanals (massiver Block, Hohlraum wird subtrahiert)
function channel_solid_profile() = [
    // unten, im Uhrzeigersinn
    [0, _chamfer],
    [_chamfer, 0],
    [_W - _chamfer, 0],
    [_W, _chamfer],
    // rechte Wand hoch bis zum Hals
    [_W, _neck_z],
    // Schulter (Ablage für den Diffusor) nach innen bis zur Rastwulst
    [_W - _neck_inset + _snap_depth, _neck_z],
    // Rastwulst rechts außen hoch
    [_W - _neck_inset + _snap_depth, _neck_z + _snap_height],
    // Rastwulst oben nach innen zur Hals-Außenfläche
    [_W - _neck_inset, _neck_z + _snap_height],
    // Hals-Außenfläche hoch bis Kanaloberkante
    [_W - _neck_inset, _H],
    // Oberkante (durchgehend, da massiver Block)
    [_neck_inset, _H],
    // linke Hals-Außenfläche runter bis Rastwulst
    [_neck_inset, _neck_z + _snap_height],
    // Rastwulst links oben nach außen
    [_neck_inset - _snap_depth, _neck_z + _snap_height],
    // Rastwulst links außen runter
    [_neck_inset - _snap_depth, _neck_z],
    // Schulter nach außen zur Körper-Außenfläche
    [0, _neck_z]
];

// Innenhohlraum des Kanals (unten breit, oben am Hals schmaler)
function channel_cavity_profile() = [
    [_channel_wall, _floor],
    [_W - _channel_wall, _floor],
    [_W - _channel_wall, _neck_z],
    [_W - _neck_inset - _channel_wall, _neck_z],
    [_W - _neck_inset - _channel_wall, _H],
    [_neck_inset + _channel_wall, _H],
    [_neck_inset + _channel_wall, _neck_z],
    [_channel_wall, _neck_z]
];

// Diffusor: Deckplatte mit Fasen + zwei Schenkel mit Rastnut
module diffuser() {
    rotate([90, 0, 0])
        linear_extrude(height = _length)
            polygon(points = diffuser_profile());
}

function diffuser_profile() = [
    // obere Fase links
    [_diffuser_chamfer, _H + _diffuser_top],
    // obere Fase rechts
    [_W - _diffuser_chamfer, _H + _diffuser_top],
    // rechte Außenecke
    [_W, _H + _diffuser_top - _diffuser_chamfer],
    // rechter Schenkel außen runter
    [_W, _neck_z],
    // Schenkelboden nach innen
    [_W - _diffuser_leg, _neck_z],
    // Rastnut unten (nach innen)
    [_W - _diffuser_leg + _snap_depth, _neck_z],
    // Rastnut innen hoch
    [_W - _diffuser_leg + _snap_depth, _neck_z + _snap_height],
    // Rastnut oben nach außen
    [_W - _diffuser_leg, _neck_z + _snap_height],
    // Schenkel innen hoch bis Deckplatte
    [_W - _diffuser_leg, _H],
    // Deckplatten-Unterseite nach links
    [_diffuser_leg, _H],
    // linker Schenkel innen runter bis Rastnut
    [_diffuser_leg, _neck_z + _snap_height],
    // Rastnut oben nach außen
    [_diffuser_leg - _snap_depth, _neck_z + _snap_height],
    // Rastnut außen runter
    [_diffuser_leg - _snap_depth, _neck_z],
    // Rastnut unten nach innen
    [_diffuser_leg, _neck_z],
    // Schenkelboden nach außen
    [0, _neck_z],
    // linker Schenkel außen hoch
    [0, _H],
    // untere Fase links
    [0, _H + _diffuser_top - _diffuser_chamfer]
];

// Klammer: Rahmen (Deckplatte + abgestufte Seitenwände + Andrucksteg mit Schlitz)
// Die Seitenwände folgen der Kanalinnenkontur (oben am Hals schmaler, unten breiter).
module clamp() {
    rotate([90, 0, 0])
        linear_extrude(height = _length)
            difference() {
                polygon(points = clamp_outer_profile());
                polygon(points = clamp_cavity_profile());
                // Schlitz im Andrucksteg (federt, drückt auf den Streifen)
                translate([_W / 2 - _clamp_slot / 2, _strip_top - _eps])
                    square([_clamp_slot, _clamp_t + 2 * _eps]);
            }
}

// Außenkontur der Klammer (massiver Rahmen, Hohlraum wird subtrahiert)
function clamp_outer_profile() = [
    [_clamp_x_bot, _strip_top],
    [_W - _clamp_x_bot, _strip_top],
    [_W - _clamp_x_bot, _neck_z],
    [_W - _clamp_x_top, _neck_z],
    [_W - _clamp_x_top, _H],
    [_clamp_x_top, _H],
    [_clamp_x_top, _neck_z],
    [_clamp_x_bot, _neck_z]
];

// Innenhohlraum der Klammer (dort sitzt der LED-Streifen)
function clamp_cavity_profile() = [
    [_clamp_x_bot + _clamp_t, _strip_top + _clamp_t],
    [_W - _clamp_x_bot - _clamp_t, _strip_top + _clamp_t],
    [_W - _clamp_x_bot - _clamp_t, _neck_z],
    [_W - _clamp_x_top - _clamp_t, _neck_z],
    [_W - _clamp_x_top - _clamp_t, _H - _clamp_t],
    [_clamp_x_top + _clamp_t, _H - _clamp_t],
    [_clamp_x_top + _clamp_t, _neck_z],
    [_clamp_x_bot + _clamp_t, _neck_z]
];

// LED-Streifen: einfacher Quader, mittig auf dem Kanalboden
module led_strip() {
    translate([_W / 2 - _led_width / 2, 0, _floor])
        cube([_led_width, _length, _led_height]);
}
