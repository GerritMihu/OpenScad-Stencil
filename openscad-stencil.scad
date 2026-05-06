//////////////////////////////////////////////////////////////
// Parametrische SMD-Stencil mit vollständigem PCB-Cutout
// PCB-Kontur definiert den Innenbereich der Schablone
//////////////////////////////////////////////////////////////

// =====================
// PARAMETER
// =====================

// Projektname
pcb_name = "SMD-NE555";

// Dateinamen automatisch
paste_svg = str(pcb_name, "-F_Paste.svg");
edge_svg  = str(pcb_name, "-Edge_Cuts.svg");

// Stencil
stencil_thickness = 0.12;

// PCB
pcb_clearance = 0.10;   // Spiel für Einlegen
pcb_thickness = 1.6; // Leiterplattendicke

// Gesamtgröße (muss größer als PCB sein!)
stencil_size_x = 120;
stencil_size_y = 100;

// Verhalten
mirror_y = true;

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
            import(paste_svg, center=true);
    else
        import(paste_svg, center=true);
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

module edge_layer() {
    if (mirror_y)
        scale([1,-1,1])
            import(edge_svg, center=true);
    else
        import(edge_svg, center=true);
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
    

