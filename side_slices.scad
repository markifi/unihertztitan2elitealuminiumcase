use <metal version.scad>   // same line as Untitled.scad: match your file name

W = 75.2;      // must match the model
H = 118;       // must match the model
depth = 0.8;   // slice depth into each side wall (past the 0.65 insertion groove)

module case_parts() { body(); cap(); }

// flat slice at X = x0, drawn with Y across and Z (screen side) up
module side(x0)
    rotate([0, 0, -90]) projection(cut = true)
        rotate([0, -90, 0]) translate([-x0, 0, 0]) case_parts();

// RIGHT side (as seen from the screen): phone bottom on the left
side(W + depth);

// LEFT side: phone bottom on the right
translate([H, 30]) mirror([1, 0]) side(-depth);

// marks for the phone's bottom end (Y = 0)
translate([-0.15, -9])    square([0.3, 4]);
translate([H - 0.15, 21]) square([0.3, 4]);

// print check: this bar must measure exactly 100 mm
translate([0, -14]) square([100, 1]);
