// =====================================================================
//  Unihertz Titan 2 Elite - skeletonised slide-in case, aluminium print
//  "Jukebox Recorder" style: rounded brick, fat corner bumpers,
//  topology-style rear web with a round D-pad hub.
//
//  Two printed parts:  BODY (phone slides in from the top)
//                      CAP  (closes the top, snap-fit to the body tongues, no screws)
//
//  Axes (looking at the SCREEN):  X = left -> right,  Y = bottom -> top,
//  Z = back -> front.  Z = 0 is the phone's rear face. Units: mm.
// =====================================================================

/* [Output] */
part       = "assembly";   // [assembly, body, cap, print]
show_phone = false;        // translucent phone mock-up (preview only)

/* [Phone / cavity] */
W        = 75.2;    // inner width
H        = 118.0;   // inner length
R        = 8;       // inner corner radius
T_body   = 10.7;
T_screen = 10.9;
T_kb     = 11.8;
T_bump   = 13.5;    // overall thickness at the camera bump

// false: side lips sit at keyboard height for their whole length, so the
//        keyboard can pass them. The cap lip clamps the screen at 10.9.
// true:  only if your keys stop >= lip_overlap inside both phone edges;
//        side lips then drop to 10.9 above the keyboard.
keyboard_clears_lips = false;
kb_length            = 40;   // keyboard zone, from the bottom (ESTIMATE)

/* [Camera bump - measured looking at the REAR] */
bump_w        = 60.85;
bump_h        = 23.6;
bump_from_left= 6.95;
bump_from_top = 7;
bump_gap      = 0.2;   // sliding clearance each side of the bump
bump_r        = 1.0;   // slot corner radius; keep <= the bump's own radius
// optics [from rear-left, from top, diameter]
cam1   = [19,        20,   10];
cam2   = [33,        20,   10];
lamp   = [W - 14.5,  19.5, 6];
sensor = [W - 14.5,  28,   1.5];

/* [Buttons - "left/right" as seen from the screen] */
right_buttons = [[41.7, 9], [61, 12]];   // [centre from bottom, length]
left_buttons  = [[77.8, 20]];
btn_w     = 4;
btn_proud = 0.5;
btn_z     = T_body/2;  // ASSUMED centred in thickness - measure this!

/* [Ports] */
usb_size     = [12.5, 6.5];   // room for a cable overmould
speaker_x    = 21;            // centre, from the left
speaker_size = [13, 3];
speaker_face = "top";         // [bottom, top]
ir_size      = [8, 4];

/* [Lanyard tunnels - side rails, just below the cap] */
lanyard_side = "left";     // [both, left, right, none]  as seen from the screen
lanyard_y    = 99;       // tunnel centre, from the bottom
lanyard_d    = 2.2;        // tunnel diameter
lanyard_skin = 1.7;        // outer sidewall that keeps the cord in
lan_z        = [0.4, 10.3];  // swell extent through the thickness

/* [Snap fit - PA12, replaces the M2 screws] */
// One-time, permanent snap. A hook on each body tongue clicks into a
// window in the cap. Ramp on the entry side, square catch on the back,
// so it will not come apart again. No insert, no thread.
snap_hook   = 1.0;    // hook height standing out of the tongue
snap_w      = 5;      // hook width along X
snap_len    = 2.4;    // hook length along Y, ramp plus catch
snap_clear  = 0.2;    // window clearance around the hook (tight, no wiggle)
snap_from   = 3.5;    // hook centre above rail_top (on the flat, thin part of the tongue)

/* [Shell] */
wall        = 2;
lip_overlap = 1.2;    // front lip reach over the phone face
lip_t       = 1.5;    // side lip thickness
edge_r      = 1.9;    // outer edge rounding
bumper_d    = 8;
bumper_proud= 1.5;
mid_bumpers = false;  // they would interrupt the side truss
right_mid_y = 49.25;  // true middle (59) collides with the 54..66 button
left_mid_y  = 59;
glass_guard = 0.7;    // guard crest height above the camera glass

$fn = 36;

// ---------------- derived ----------------
eps       = 0.01;
z_back    = -wall;
z_front   = T_kb + lip_t;                  // flat outer front plane
zb0       = z_back  - bumper_proud;        // bumper faces
zb1       = z_front + bumper_proud;
rail_top  = H - R;                         // end of straight sides
glass_z   = -(T_bump - T_body);            // -2.8
crest     = -glass_z + glass_guard;        // 3.5 behind the phone back
slot_x0   = W - bump_from_left - bump_w - bump_gap;   // front view = mirrored
slot_x1   = W - bump_from_left + bump_gap;
slot_y0   = H - bump_from_top - bump_h - bump_gap;
slot_ytop = H - bump_from_top + bump_gap;
br        = bumper_d/2;

// ---------------- 2D helpers ----------------
module rrect(x0, y0, x1, y1, r) {
    translate([x0 + r, y0 + r]) offset(r = r)
        square([x1 - x0 - 2*r, y1 - y0 - 2*r]);
}
module cavity2d()  { rrect(0, 0, W, H, R); }
module outline2d() { rrect(-wall, -wall, W + wall, H + wall, R + wall); }
module slot2d(ytop = H + 20) { rrect(slot_x0, slot_y0, slot_x1, ytop, bump_r); }

module prism(z0, z1) { translate([0,0,z0]) linear_extrude(z1 - z0) children(); }

// ---------------- rounded solids ----------------
// outline swept through Z with rounded front and back edges
module outer_solid() {
    n = 5;
    hull() for (i = [0:n]) {
        a     = 90*i/n;
        inset = edge_r*(1 - sin(a));
        dz    = edge_r*(1 - cos(a));
        prism(z_back + dz, z_back + dz + eps)  offset(r = -inset) outline2d();
        prism(z_front - dz - eps, z_front - dz) offset(r = -inset) outline2d();
    }
}

// vertical rod with rounded ends (bumpers, fairings, guard crest)
module rod(p, r, z0, z1, f) {
    ff = min(f, r - 0.05, (z1 - z0)/2 - 0.05);
    translate([p[0], p[1], 0]) rotate_extrude()
        intersection() {
            translate([-r, 0]) offset(r = ff) offset(delta = -ff)
                translate([0, z0]) square([2*r, z1 - z0]);
            translate([0, z0]) square([r, z1 - z0]);
        }
}

// ---------------- bumpers ----------------
dg = (R + wall + bumper_proud - br) / sqrt(2);   // corner: proud on diagonal
c_bl = [R - dg,     R - dg];
c_br = [W - R + dg, R - dg];
c_tl = [R - dg,     H - R + dg];
c_tr = [W - R + dg, H - R + dg];
m_l  = [-wall - bumper_proud + br,    left_mid_y];
m_r  = [W + wall + bumper_proud - br, right_mid_y];

module bumper(p) { rod(p, br, zb0, zb1, 2.6); }

// swept transition from a bumper into the wall ("organic" root)
module fairing(p, a, b) {
    for (q = [a, b]) hull() {
        rod(p, 3.0, z_back, z_front, 1.6);
        rod(q, 0.9, z_back + 0.5, z_front - 0.5, 0.8);
    }
}
xl = -wall + 0.95;  xr = W + wall - 0.95;
yb = -wall + 0.95;  yt = H + wall - 0.95;

module bottom_and_mid_bumpers() {
    bumper(c_bl);  fairing(c_bl, [xl, 15], [15, yb]);
    bumper(c_br);  fairing(c_br, [xr, 15], [W - 15, yb]);
    if (mid_bumpers) {
    bumper(m_l);   fairing(m_l, [xl, left_mid_y - 9],  [xl, left_mid_y + 9]);
    bumper(m_r);   fairing(m_r, [xr, right_mid_y - 8], [xr, right_mid_y + 8]);
    }
}
module top_bumpers() { bumper(c_tl); bumper(c_tr); }

// ---------------- lanyard tunnels ----------------
// A channel along the side rail, under a swell that fades into the wall.
// The cord enters and leaves where the swell tapers away.
lan_x = -wall - 0.3 - lanyard_d/2;   // tunnel centreline (left side)

module lan_sides() {
    if (lanyard_side == "both" || lanyard_side == "left") children();
    if (lanyard_side == "both" || lanyard_side == "right")
        translate([W, 0, 0]) mirror([1,0,0]) children();
}
module lan_plan() {
    hull() {
        for (s = [-1,1]) {
            translate([lan_x, lanyard_y + s*4.5])
                circle(r = lanyard_d/2 + lanyard_skin, $fn = 48);
            translate([-wall + 0.93, lanyard_y + s*11.5]) circle(r = 0.9);
        }
    }
}
// extruded in thin steps to round the front and back edges
module lanyard_swell() {
    f = 2.4;  n = 14;
    lan_sides() for (i = [0:n]) {
        a  = 90*i/n;
        dz = f*(1 - cos(a));
        prism(lan_z[0] + dz, lan_z[1] - dz) offset(r = -f*(1 - sin(a))) lan_plan();
    }
}
module lan_ball(x, y) { translate([x, y, btn_z]) sphere(d = lanyard_d, $fn = 28); }
module lanyard_hole() {
    lan_sides() for (s = [-1,1]) {
        hull() { lan_ball(lan_x, lanyard_y); lan_ball(lan_x, lanyard_y + s*5.5); }
        // run-outs angle away from the rail
        hull() { lan_ball(lan_x, lanyard_y + s*5.5);
                 lan_ball(lan_x - 3.5, lanyard_y + s*14); }
    }
}
// pin holes through the lanyard swell, along X, for tapping later
lan_pin_y = 4;      // holes sit at lanyard_y +/- this, so 8 mm apart
lan_pin_d = 1.9;

module lanyard_pin_holes() {
    lan_sides() for (s = [-1, 1])
        translate([-10, lanyard_y + s*lan_pin_y, btn_z])
            rotate([0, 90, 0]) cylinder(d = lan_pin_d, h = 11, $fn = 32);
}
// ---------------- rear topology web ----------------
function bez(a, c, b, t) = a*(1-t)*(1-t) + c*2*t*(1-t) + b*t*t;

// curved strut: start, control, end, width at start / middle / end
module strut(a, c, b, w0, wm, w1, n = 10) {
    for (i = [0:n-1]) hull() for (k = [i, i+1]) {
        t = k/n;
        translate(bez(a, c, b, t))
            circle(d = bez(w0,4*wm - (w0+w1)/2, w1, t), $fn = 20);
    }
}

hub = [W/2, 43];

module web2d() {
    // round D-pad hub
    difference() { translate(hub) circle(r = 13); translate(hub) circle(r = 8); }
/*    translate(hub) circle(r = 3.6);
    for (a = [45:90:315]) strut(hub, hub + 5*[cos(a), sin(a)],
    hub + 10*[cos(a), sin(a)], 2.4, 2, 2.4, 4);*/
    // main load paths: hub -> six bumpers and the guard roots
    strut(hub + [-8,-8], [16,27], [3,3],      5.5, 3.2, 7);
    strut(hub + [ 8,-8], [59,27], [W-3,3],    5.5, 3.2, 7);
    strut(hub + [-11,3], [15,52], [1,left_mid_y],   4.5, 2.8, 6);
    strut(hub + [ 11,1], [60,44], [W-1,right_mid_y],4.5, 2.8, 6);
    strut(hub + [-7,10], [22,66], [slot_x0, slot_y0 - 2], 4.5, 3.0, 6);
    strut(hub + [ 7,10], [53,66], [slot_x1, slot_y0 - 2], 4.5, 3.0, 6);
    strut(hub + [0,12],  [W/2,68],[W/2, slot_y0 - 1],     3.2, 2.4, 6);
    // secondary forks: each starts ON a main strut and ends in the frame
    strut([17.5,24.6], [23,14],  [27,0],   3.4, 2.2, 4.0);
    strut([57.7,24.6], [52,14],  [48,0],   3.4, 2.2, 4.0);
    strut([17.5,24.6], [10,30],  [0,30],   3.0, 2.0, 3.8);
    strut([57.7,24.6], [65,30],  [W,28],   3.0, 2.0, 3.8);
    strut([14.4,52.2], [8,70],   [0,74],   3.0, 2.0, 3.8);
    strut([60.7,45.3], [66,58],  [W,70],   3.0, 2.0, 3.8);
    // cross tie carrying three "F-keys", a nod to the Recorder's front panel
    strut([20.5,68], [W/2,71.5], [54.5,68], 2.6, 2.2, 2.6);
//    for (dx = [-11, 0, 11]) fkey(W/2 + dx, 69.6, 8.4, 5.4);
}
module fkey(x, y, w, h) {
    translate([x, y]) difference() {
        hull() for (s = [-1,1]) translate([s*(w-h)/2, 0]) circle(d = h);
        hull() for (s = [-1,1]) translate([s*(w-h)/2, 0]) circle(d = h - 3.4);
    }
}

// openings in the back plate; the closing operation fillets every junction
module holes2d(f = 1.8) {
    // tiny eyes inside the F-keys (too small for the fillet pass)
    //for (dx = [-11, 0, 11]) translate([W/2 + dx, 69.6])
    //    hull() for (s = [-1.5,1.5]) translate([s,0]) circle(d = 2.0);
    offset(r = f) offset(r = -f) difference() {
        intersection() {
            offset(r = -2.6) cavity2d();
            translate([-5,-5]) square([W + 10, slot_y0 - 3.4 + 5]);
        }
        web2d();
    }
}


// cut: exact at the inner face, flaring softly toward the outside
module back_openings() {
    prism(-0.85, 0.5) holes2d();
    for (i = [1:4])
        prism(-0.85 - i*0.22, -0.85 - (i-1)*0.22 + eps)
            offset(r = i*0.17) holes2d();
    prism(z_back - 3, -0.85 - 4*0.22 + eps) offset(r = 0.68) holes2d();
}

// ---------------- camera guard (U-shaped crest) ----------------
// [x, y, height behind phone back]; dips near lenses, sensor and lamp
gx0 = slot_x0 - 1.6;  gx1 = slot_x1 + 1.6;  gy = slot_y0 - 1.6;
function fx(rear_x) = W - rear_x;     // rear-view x -> model x
low  = -glass_z + 0.15;                // barely above the glass
mid  = -glass_z + 0.4;
guard_pts = [
    [gx0, rail_top,            mid],
    [gx0, H - lamp[1],         mid - 0.1],     // beside the lamp
    [gx0 + 0.3, gy + 4,        crest],
    [gx0 + 3, gy + 0.3,        mid],
    [fx(sensor[0]),   gy,      low],           // sensor saddle
    [fx(sensor[0])+6, gy,      mid],
    [(fx(sensor[0]) + fx(cam2[0]))/2, gy, crest],
    [fx(cam2[0]),     gy,      mid],
    [(fx(cam2[0]) + fx(cam1[0]))/2, gy,  crest],
    [fx(cam1[0]),     gy,      mid],
    [gx1 - 3,  gy + 0.3,       crest],
    [gx1 - 0.3, gy + 4,        crest],
    [gx1, H - cam1[1],         mid],           // beside camera 1
    [gx1, rail_top,            crest]
];
module guard() {
    for (i = [0:len(guard_pts)-2]) hull() for (k = [i, i+1]) {
        p = guard_pts[k];
        rod([p[0], p[1]], 1.6, -p[2], -0.3, 0.9);
    }
}
// exact slot, with the inner edge of the guard bevelled above the glass
module bump_slot(ytop) {
    prism(glass_z, 0.02) slot2d(ytop);
    hull() {
        prism(glass_z, glass_z + eps)         slot2d(ytop);
        prism(glass_z - 1.2, glass_z - 1.2 + eps) offset(r = 1.2) slot2d(ytop);
    }
    prism(z_back - 6, glass_z - 1.2 + eps) offset(r = 1.2) slot2d(ytop);
}

// ---------------- cap joint ----------------
screw_pos = [[3.9, rail_top + 3.3], [W - 3.9, rail_top + 3.3]];   // kept for the hook x
snap_pos  = [for (s = screw_pos) [s[0], rail_top + snap_from]];
module tongues2d(grow = 0) {
    offset(delta = grow) intersection() {
        union() {
            translate([1.2, rail_top - 1])        square([slot_x0 - 1.4, 6.8]);
            translate([slot_x1 + 0.2, rail_top - 1]) square([W - slot_x1 - 1.4, 6.8]);
        }
        offset(r = -0.8) outline2d();
    }
}

// Reinforced joint.  Screw tabs are thick at the root and thin at the tip,
// so the cap still slides straight on.
root_t = 2.7;   tab_t = 1.9;      // tab thickness: at root / at the screw
deep   = -crest;                  // deepest point allowed: the camera guard
module along_x() { translate([-10, 0, 0]) rotate([90,0,90]) linear_extrude(W + 20) children(); }
module tongues(c = 0) {           // c = clearance for the pockets in the cap
    intersection() {
        prism(-root_t - 1, c > 0 ? 0.01 : 0) tongues2d(c);
        along_x() offset(delta = c) polygon([
            [rail_top - 3, 1], [rail_top - 3, -root_t], [rail_top, -root_t],
            [rail_top + 2, -tab_t], [rail_top + 20, -tab_t], [rail_top + 20, 1]]);
    }
}

// snap hook: ramp on the entry side, fully square catch on the retaining
// side (no lead-out ramp), so the joint locks for good.
// Sits on the REAR face of the tongue (z = -tab_t) and points further back.
module snap_hook_shape() {
    // profile in Y/Z, extruded along X
    translate([-snap_w/2, 0, 0]) rotate([90,0,90]) linear_extrude(snap_w)
        polygon([[-snap_len/2, 0], [snap_len/2 - 0.3, -snap_hook],
                 [snap_len/2, -snap_hook], [snap_len/2, 0]]);
}
module snap_hooks() {
    for (s = snap_pos) translate([s[0], s[1], -tab_t]) snap_hook_shape();
}
// windows go right through the back of the cap: no thin skin left
// behind the pocket (JLC wants >= 0.8 mm everywhere)
module snap_windows() {
    for (s = snap_pos) translate([s[0], s[1], -10])
        translate([-(snap_w + 2*snap_clear)/2, -(snap_len + 2*snap_clear)/2, 0])
            cube([snap_w + 2*snap_clear, snap_len + 2*snap_clear, 10 - tab_t + 0.05]);
}
// slab from z = deep to 0 with a stepped, rounded rear edge
module rear_slab(r = 1.2, n = 8) {
    for (i = [0:n]) {
        a = 90*i/n;
        prism(deep + r*(1 - cos(a)), 0) offset(r = -r*(1 - sin(a))) children();
    }
}
// rail ends: ramp from the normal back thickness up to full depth
module rail_bosses() {
    intersection() {
        rear_slab() difference() {
            intersection() {
                offset(r = -0.23) outline2d();
                translate([-5, rail_top - 18]) square([W + 10, 24]);
            }
            translate([slot_x0, 0]) square([slot_x1 - slot_x0, H + 20]);
        }
        along_x() polygon([
            [rail_top - 16, 0], [rail_top - 16, z_back + 0.03], [rail_top - 8, deep],
            [rail_top + 8, deep], [rail_top + 8, 0]]);
    }
}
// cap: one full-depth plate tying both screw ears to the top wall
module cap_plate() {
    intersection() {
        rear_slab() offset(r = -0.23) outline2d();
        translate([-5, rail_top, -10]) cube([W + 10, 30, 20]);
    }
}

// ---------------- front / cavity ----------------
screen_from = keyboard_clears_lips ? kb_length + 3 : H + 50;

module body_cavity() {
    // phone space
    prism(0, keyboard_clears_lips ? T_screen : T_kb) cavity2d();
    if (keyboard_clears_lips) intersection() {
        prism(0, T_kb) cavity2d();
        translate([-1, -1, -1]) cube([W + 2, screen_from + 1, 30]);
    }
    // front window + soft outer chamfer on the lip
    prism(0.5, 30) offset(r = -lip_overlap) cavity2d();
    hull() {
        prism(z_front - 0.6, z_front - 0.6 + eps) offset(r = -lip_overlap) cavity2d();
        prism(z_front, z_front + eps) offset(r = -lip_overlap + 0.6) cavity2d();
    }
    prism(z_front, zb1 + 1) offset(r = -lip_overlap + 0.6) cavity2d();
}

// ---------------- buttons ----------------
// side: -1 = left wall, +1 = right wall
module button_cut(side, yc, len) {
    xi = side < 0 ? 0 : W;
    gd = btn_proud + 0.15;        // insertion groove depth
    gw = btn_w + 0.4;
    // groove from the open top down to the button
    translate([side < 0 ? -gd : W - 0.02, yc, btn_z - gw/2])
        cube([gd + 0.02, rail_top + 1 - yc, gw]);
    // window, dished toward the outside for a fingertip
    hull() {
        side_slot(xi - side*0.05, yc, len + 0.5, gw, 0.7);
        side_slot(xi + side*(wall - 0.35), yc, len + 1.8, 6.0, 2.4);
    }
    hull() {
        side_slot(xi + side*(wall - 0.35), yc, len + 1.8, 6.0, 2.4);
        side_slot(xi + side*(wall + 4), yc, len + 3.5, 8.0, 3.2);
    }
}
module side_slot(x, yc, len, h, r) {
    translate([x, yc, btn_z]) rotate([90,0,90]) linear_extrude(eps)
        rrect(-len/2, -h/2, len/2, h/2, min(r, h/2 - 0.05));
}

// ---------------- continuous Warren truss ----------------
// Each diagonal is [centre, run]; they alternate / \ / \ along the face.
// Positions are chosen by hand so buttons and ports fall between them.
truss_z0 = 1.0;   truss_z1 = 9.7;   strut_w = 1.8;
mic_x    = undef;   // mic hole on the BOTTOM face, mm from the left: MEASURE

left_diags   = [[22,7], [32,7], [42,7], [52,7], [63,7]];
right_diags  = [[22,7], [32.6,7], [50.6,5], [71.2,7], [80.5,7], [89,7], [98,7]];
bottom_diags = [[17,7], [26,6], [49.2,6], [58,7]];
top_diags    = [[30.55,3], [46.5,7], [56.5,7]];

module truss2d(a, b, diags) {
    offset(r = 1.2) offset(r = -1.2) difference() {
        rrect(a, truss_z0, b, truss_z1, 3);
        for (i = [0:len(diags)-1]) {
            c = diags[i][0];
            k = (i % 2 == 0 ? 1 : -1) * diags[i][1]/2;
            hull() {
                translate([c - k, truss_z0 - 1]) circle(d = strut_w);
                translate([c + k, truss_z1 + 1]) circle(d = strut_w);
            }
        }
    }
}
module side_truss(side, a, b, diags) {
    translate([side < 0 ? -7 : W - 1, 0, 0]) rotate([90,0,90])
        linear_extrude(8) truss2d(a, b, diags);
}
// y_hi = the larger Y end of the cut
module end_truss(y_hi, a, b, diags) {
    translate([0, y_hi, 0]) rotate([90,0,0])
        linear_extrude(8) truss2d(a, b, diags);
}

// ---------------- end-face ports ----------------
module end_slot(x, y, w, h, r) {
    translate([x, y, btn_z]) rotate([90,0,0])
        linear_extrude(eps, center = true) rrect(-w/2, -h/2, w/2, h/2, r);
}
// y_in = inner wall face, dir = outward
module port(x, y_in, dir, w, h) {
    r = min(w, h)/2 - 0.05;
    hull() {
        end_slot(x, y_in - dir*1.0, w, h, r);
        end_slot(x, y_in + dir*0.6, w, h, r);
    }
    hull() {
        end_slot(x, y_in + dir*0.6,        w,     h,     r);
        end_slot(x, y_in + dir*(wall+0.8), w + 2.6, h + 2.6, r + 1.3);
    }
}

// =====================================================================
//  BODY
// =====================================================================
module body() {
    difference() {
        intersection() {
            union() {
                difference() {
                    union() { outer_solid(); bottom_and_mid_bumpers(); lanyard_swell(); }
                    back_openings();
                }
                guard();
                rail_bosses();
                cap_ramp();
            }
            translate([-20, -20, -20]) cube([W + 40, rail_top + 20, 60]);
        }
        body_cavity();
        bump_slot(H + 20);
        lanyard_hole();

        for (b = right_buttons) button_cut( 1, b[0], b[1]);
        for (b = left_buttons)  button_cut(-1, b[0], b[1]);

        side_truss(-1, 14, 89, left_diags);     // stops at the lanyard swell
        side_truss( 1, 14, 106, right_diags);
        end_truss(1, 12, W - 12,                // bottom face
            [for (d = bottom_diags) if (is_undef(mic_x) || abs(d[0] - mic_x) > 4) d]);

        port(W/2, 0, -1, usb_size[0], usb_size[1]);
        if (speaker_face == "bottom")
            port(speaker_x, 0, -1, speaker_size[0], speaker_size[1]);
            lanyard_hole();
            lanyard_pin_holes();
    }
    // cap tongues (lie flat against the phone's back)
    tongues();
    snap_hooks();
}
// blends the body rails into the thicker cap
module cap_ramp(L = 8, rise = 0.9) {
    k = rise / L;
    // shear: 0 at rail_top - L, full rise at rail_top
    multmatrix([[1,  0, 0, 0],
                [0,  1, 0, 0],
                [0, -k, 1, k*(rail_top - L)]])
        rear_slab() difference() {
            intersection() {
                offset(r = -0.23) outline2d();
                // overruns both ends so rear_slab's rounding doesn't leave a groove
                translate([-5, rail_top - L - 2]) square([W + 10, L + 6]);
            }
            translate([slot_x0, 0]) square([slot_x1 - slot_x0, H + 20]);
        }
}
// =====================================================================
//  CAP
// =====================================================================
// ---------------- cap weight relief ----------------
// Pocket opened from the phone side; the outside contour is unchanged.
relief_skin = 2;     // material left at the back and at the top end
relief_side = 9.2;   // solid at each side, around the joint
module cap_relief()
    prism(deep - 0.9 + relief_skin, 0.02)
        rrect(relief_side, slot_ytop - 2,
              W - relief_side, H + wall - 0.23 - relief_skin, 1.5);

module cap() {
    difference() {
        union() {
            intersection() {
                union() {
                    outer_solid();
                    top_bumpers();
                    fairing(c_tl, [xl, H - 8.5], [16, yt]);
                    fairing(c_tr, [xr, H - 8.5], [W - 16, yt]);
                }
                translate([-20, rail_top, -20]) cube([W + 40, 60, 60]);
            }
            cap_plate();
            translate([0, 0, -0.9]) cap_plate();
            // rear bridge: closes the camera guard above the bump
            hull() for (x = [slot_x0 + 1, slot_x1 - 1])
                rod([x, H - 4.8], 2.0, -mid, -0.3, 0.9);
            hull() for (x = [slot_x0, slot_x1])
                rod([x, H - 3], 2.2, -3.0, -0.3, 1.0);
        }
        // phone space, lip at exact screen height
        prism(0, T_screen) cavity2d();
        prism(T_screen - 1, 30) offset(r = -lip_overlap) cavity2d();
        cap_relief();
        // clear the bump
        bump_slot(slot_ytop - 1.2);
        prism(z_back - 6, 0.02) slot2d(slot_ytop);
        // tongue pockets and snap windows for the body hooks
        tongues(0.1);
        snap_windows();
        end_truss(H + 7, 10, W - 10, top_diags);
        port(W/2, H, 1, ir_size[0], ir_size[1]);             // IR blaster
        if (speaker_face == "top")
            port(speaker_x, H, 1, speaker_size[0], speaker_size[1]);
    }
}

// =====================================================================
//  Phone mock-up (also used for the fit check)
// =====================================================================
module phone(s = 0) {
    prism(s, T_body - s) offset(r = -s) cavity2d();
    intersection() {                                   // screen
        prism(T_body - 1, T_screen - s) offset(r = -s) cavity2d();
        translate([0, kb_length, 0]) cube([W, H, 30]);
    }
    intersection() {                                   // keyboard
        prism(T_body - 1, T_kb - s) offset(r = -s) cavity2d();
        translate([0, 0, 0]) cube([W, kb_length, 30]);
    }
    prism(glass_z + s, 1) rrect(slot_x0 + bump_gap + s, slot_y0 + bump_gap + s,
        slot_x1 - bump_gap - s, slot_ytop - bump_gap - s, 4);
    for (b = right_buttons)
        translate([W - 0.1, b[0] - b[1]/2, btn_z - btn_w/2])
            cube([btn_proud + 0.1 - s, b[1], btn_w]);
    for (b = left_buttons)
        translate([-btn_proud + s, b[0] - b[1]/2, btn_z - btn_w/2])
            cube([btn_proud + 0.1, b[1], btn_w]);
}
module optics() {
    for (o = [cam1, cam2, lamp, sensor])
        translate([fx(o[0]), H - o[1], glass_z - 0.05]) cylinder(d = o[2], h = 0.05);
}

// ---------------- output ----------------
if (part == "body") body();
else if (part == "cap") cap();
else if (part == "print") {
    translate([0, 0, -zb0]) body();
    translate([0, 22, -zb0]) cap();
}
else {
    color("silver")    body();
    color("steelblue") cap();
    if (show_phone) { %phone(0.02); %optics(); }
}
