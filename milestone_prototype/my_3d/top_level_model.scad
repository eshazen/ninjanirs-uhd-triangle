// basic geometry
include <geom.scad>

// Variables for customizer

// Show multiple triads
mesh = 0; // [0:No, 1:Yes]
// Show source optodes
sources = 0; // [0:No, 1:Yes]
// Show flexible cap mesh
show_hex = 0; // [0:No, 1:Yes]
// Show spring top
show_springtop = 1; // [0:No, 1:Yes]
// Show flexi circuit
show_flexi = 1; // [0:No, 1:Yes]
// Optode display option
optode_option = 3; // [0:None, 2:Body, 1:Cap, 3:Both]

module __Customizer_Limit__ () {} /* hide variables below from customizer */

spo = 0;			/* spread for optodes from nominal positions */
plate = 0;			/* flag: individual parts for 3D print plate */
big = 1;			/* overall scale */
optode_assembly = 1;		/* generate the optodes */
body_solid = 0;			/* solid optode for easier printing */

// the order of these may be important
include <spring.scad>
// include <optode.scad>
include <optode_hollow.scad>
include <springtop.scad>

include <grommet.scad>
include <cap.scad>
include <newhex.scad>

module optodes( spread, cap) {
  optode_down = -body_hgt-0.5;
  // 3-way symmetry
  for( a=[0:120:240]) {
    rotate( [0, 0, a]) {
      translate( [spread*ring_offset, 0, optode_down]) {
	color("gray")
	if( cap == 2 || cap == 3) {
	  if( a == 0) {
	    optode( 0, 4, 150, 2, 210, 2);
	  } else if( a == 120) {
	    optode( 210, 2, 0, 0, 0, 0);
	  } else {
	    optode( 150, 2, 0, 0, 0, 0);
	  }
	}
	color("lightblue")
	if( cap == 1 || cap == 3) {
	  if( body_solid) {
	    translate( [0, 0, -e])
	      cap();
	  } else {
	    cap();
	  }
	}
      }
    }
  }
  if( sources) {
    translate( [-6*sqrt(3)-3, 0, optode_down]) {
      color("#c00000") {
	optode( 0, 0, 0, 0, 0, 0);
	cap();
      }
    }
  }
    
}

module triplet() {
  if( optode_assembly) {
    color("#909050") translate( [0, 0, -11]) grommets();
//    color("red") translate( [0, 0, groove_offset+groove_wid/2-gpeg_len-gtop_hgt+e-11]) clip();
    if( show_springtop) color("white") springtop();
    optodes( 1, optode_option);
    color("blue") rotate([ 0, 0, 90]) translate([0, 0, arm_raise-spring_len-2.2]) spring();
    if( show_flexi)
       // flexi circuit
           rotate( [0, 0, 90]) translate( [-146.5, 73.8, -7])   color("green") import("hpk_5mm.stl",10);
  }
}

// coords for 7 patches
pat_coords = [ [center_dist*sqrt(3)+spo, center_dist+spo, 0],
	       [center_dist*sqrt(3)+spo, -center_dist-spo, 0],
	       [-center_dist*sqrt(3)-spo, center_dist+spo, 0],
	       [-center_dist*sqrt(3)-spo, -center_dist-spo, 0],
	       [0, -2*center_dist-2*spo, 0],
	       [0, 2*center_dist+2*spo, 0] ];

scale( [big, big, big]) {
     
  if( plate == 1) { // ---------- for printing individual parts ----------
    optode( 0, 4, 150, 2, 210, 2);  // two-opening
    // optode( 0, 0, 0, 0, 0, 0);       // no openings
    // optode( 210, 2, 0, 0, 0, 0);       // single opening
    // optodes( 2, 3);
    springtop();
    // rotate( [0, 0, 90]) translate( [-146.5, 73.8, -8]) import("hpk_5mm.stl",10);
    // grommets();

    // caps for printing
    // optodes( 1.5, 1);

  } else {  // ---------- for viewing ----------

    triplet();
    if( mesh) {
      for( c  = pat_coords)
	translate( [c[0], c[1], 0]) triplet();
    }
  }
}

if( show_hex) translate ([-hex_a, 0, -body_hgt-8.1]) hexl( 6, 4);
