//////////////////////////////////////////////////////////////
// SMD Stencil Template (zentriert)
// Grundlage: KiCad F.Paste → SVG
// Verwendung: direkt lauffähig
//////////////////////////////////////////////////////////////

// =====================
// PARAMETER
// =====================

stencil_thickness = 0.12;   // mm
stencil_size_x    = 120;    // mm
stencil_size_y    = 100;    // mm

svg_file = "SMD-NE555-F_Paste.svg";

// optional spiegeln (KiCad je nach Export)
mirror_y = true;

// Rahmen
frame_enable = true;
frame_width  = 10;

// Löcher
holes_enable = true;
hole_diameter = 3;
hole_offset   = 5;

// =====================
// MODULE
// =====================

// SVG sauber zentriert importieren
module paste_layer() {
    if (mirror_y)
        scale([1,-1,1])
            import(svg_file, center=true);
    else
        import(svg_file, center=true);
}

// Grundplatte
module base_plate() {
    cube([stencil_size_x, stencil_size_y, stencil_thickness]);
}

// Paste-Ausschnitt (zentriert!)
module paste_cutout() {
    translate([stencil_size_x/2, stencil_size_y/2, 0])
        linear_extrude(height = stencil_thickness + 0.1)
            paste_layer();
}

// Rahmenausschnitt
module frame_cutout() {
    if (frame_enable)
        translate([frame_width, frame_width, -0.1])
            cube([
                stencil_size_x - 2*frame_width,
                stencil_size_y - 2*frame_width,
                stencil_thickness + 0.2
            ]);
}

// Ausrichtungslöcher
module alignment_holes() {
    if (holes_enable)
        for (x = [hole_offset, stencil_size_x - hole_offset])
            for (y = [hole_offset, stencil_size_y - hole_offset])
                translate([x, y, 0])
                    cylinder(h = stencil_thickness + 1,
                             d = hole_diameter,
                             $fn = 40);
}

// =====================
// HAUPTMODELL
// =====================


difference() {
    base_plate();

    // zentrale Paste-Geometrie
    paste_cutout();

    // optionaler Rahmen
    frame_cutout();

    // Fixierlöcher
    alignment_holes();
}
