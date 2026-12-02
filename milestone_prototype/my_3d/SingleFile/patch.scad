// basic geometry
//include <geom.scad>
//
// basic geometry and parameters
//
e = 0.1;
mm = 25.4;
$fn = 64;

tail_dia = 6.5;			/* diameter of grommet tail */
ghole_dia = 6.75;		/* hole diameter in grommet for optode */

center_dist = 12;		/* center-to-center distance */
ring_offset = (center_dist/3)*sqrt(3);  /* optode offset from center */

optode_height = 10;


// ---------- Settings for rendering ----------
big = 1;			/* overall scale */
plate = 0;			/* flag: individual parts for 3D print plate */
mesh = 0;			/* generate a mesh */
optode_assembly = 1;		/* generate the optodes */
spo = 0;			/* spread for optodes from nominal positions */
sources = 1;			/* generate source optodes */
show_hex = 1;			/* show hex mesh */
body_solid = 0;			/* solid optode for easier printing */

// the order of these may be important
//include <spring.scad>

mm = 25.4;

spring_dia = 0.094*mm;
spring_len = 0.5*mm;
wire_dia = 0.012*mm;

attach_wire_dia = 1.1;
attach_ring_dia = 4.3;

coil_len = spring_len - 2*spring_dia;

module hook() {
  rotate( [90, 0, 0]) {
    translate( [0, 0, -wire_dia/2]) {
      difference() {
	cylinder( h=wire_dia, d=spring_dia);
	translate( [0, 0, -e])
	  cylinder( h=wire_dia+2*e, d=spring_dia-2*wire_dia);
	// make it a hook
	rotate( [0, 0, -90])
	translate( [0, 0, -wire_dia-e])
	  cube( [spring_dia+wire_dia+e, spring_dia+wire_dia+e, wire_dia*2+2*e]);
      }
    }
  }
}

// define a module to create a ring to hook the spring onto
module spring_attach() {
  rotate( [90, 180, 0]) {
    translate( [0, 0, -attach_wire_dia/2]) {
      difference() {
	   union() {
	     echo("cyl h=",attach_wire_dia,"  d=",attach_ring_dia);
		cylinder( h=attach_wire_dia, d=attach_ring_dia);
		translate( [-attach_ring_dia/2, 0, 0])
		     cube( [attach_ring_dia, attach_ring_dia/2, attach_wire_dia]);
	   }
	translate( [0, 0, -e])
	  echo("hole h=",attach_wire_dia+2*e," d=",attach_ring_dia-2*attach_wire_dia)
	  cylinder( h=attach_wire_dia+2*e, d=attach_ring_dia-2*attach_wire_dia);
      }
    }
  }
}
  

// spring with hooks
module spring() {
  translate( [0, 0, spring_dia])
    cylinder( h=coil_len, d=spring_dia);
  // generate hooks
  translate( [0, 0, spring_dia/2])
        rotate( [0, -90, 180])
    hook();
  translate( [0, 0, spring_len-spring_dia/2])
    hook();
}

//include <optode_hollow.scad>
//
// draw a hollow optode body with up to 3 slots for flexis
//

e = 0.1;

slot_hgt = 5;

cap_thk = 2;
//cap_rim = 4.5;
cap_rim = 3;

body_dia = 10;
body_hgt = optode_height-cap_thk;

body_opening = 8;		/* cavity diameter for electronics */
body_floor = 3;			/* body floor thickness*/

tail_hgt = 6;

peg_dia = 3.5;
peg_hgt = 2.5;

// lg_hgt = 8.25;
lg_hgt = 9.25;
lg_dia = 3.5;			/* light pipe tail diameter */
lg_hol = 0;			/* light pipe hole (0 for none) */

lg_spc = 0;			/* zero for one light pipe */
// lg_spc = 3.2; // (for two light pipes)

module body_shape() {
      cylinder( h=body_hgt, d=body_dia);
}

module body( a1, w1, a2, w2, a3, w3) {
     difference() {
	  body_shape();
	  if( !body_solid) {
	    translate( [0, 0, body_floor])
	      cylinder( d=body_opening, h=body_hgt);
	    if( w1 > 0)
	      rotate([ 0, 0, a1])
		translate( [0, -w1/2, body_hgt-slot_hgt+e])
		cube( [body_dia+2, w1, slot_hgt]);
	    if( w2 > 0)
	      rotate([ 0, 0, a2])
		translate( [0, -w2/2, body_hgt-slot_hgt+e])
		cube( [body_dia+2, w2, slot_hgt]);
	    if( w3 > 0)
	      rotate([ 0, 0, a3])
		translate( [0, -w3/2, body_hgt-slot_hgt+e])
		cube( [body_dia+2, w3, slot_hgt]);
	  }
     }
}

module tail() {
  cylinder( h=tail_hgt, d=tail_dia);
}

module peg() {
  cylinder( h=peg_hgt, d=peg_dia);
}

module cap() {
     translate( [0, 0, body_hgt]) {
	  peg();
	  translate( [0, 0, -cap_thk+e])
	       cylinder( d=body_dia, h=cap_thk);
	  translate( [0, 0, -cap_thk-cap_rim+e])
	       cylinder( d=body_opening-0.1, h=cap_rim);
     }
}

module lg() {
     cylinder( h=lg_hgt, d=lg_dia);
}

module optode( a1, w1, a2, w2, a3, w3) {
     translate( [0, 0, -cap_thk])
     difference() {
	  union() {
	       body( a1, w1, a2, w2, a3, w3);
	       /// translate( [0, 0, body_hgt]) peg();
	       translate( [0, 0, -tail_hgt]) tail();
	       if( lg_spc) {
		    translate( [-lg_spc/2, 0, -lg_hgt])
			 lg();
		    translate( [lg_spc/2, 0, -lg_hgt])
			 lg();
	       } else {
		    translate( [0, 0, -lg_hgt])
			 lg();
	       }
	  }
	  if( lg_hol) translate( [0, 0, -lg_hgt-e]) cylinder( d=lg_hol, h=30);
     }
}


//include <springtop.scad>
//
// 2/22 - tweaked for strength
//

e = 0.1;
  
ring_dia = 7;
// ring_hole = 3.5;
ring_hole = 3.75;

hub_dia = 6.5;
hub_thk = 1.8;

thick = 1.5;

arm_wid = 5.0;

//for now, fudge these
arm_raise = 6;
arm_angle = 65;

module ring() {
  difference() {
    cylinder( d=ring_dia, h=thick);
//    translate( [0, 0, -e]) cylinder( d=ring_hole, h=thick+2*e);
  }
}

module rings() {
  // 3-way symmetry
  for( a=[0:120:240]) {
    rotate( [0, 0, a]) {
      // generate ring
      translate( [ring_offset, 0, 0]) ring();
      // generate arm, sloping upwards
      elen = sqrt(ring_offset*ring_offset+arm_raise*arm_raise);
      translate( [1, -arm_wid/2, 1.25+arm_raise])
	rotate( [0, arm_angle, 0])
      	cube( [elen-ring_hole/4-ring_hole/2+1, arm_wid, thick]);
    }
  }
}

// hub with spring attach
module hub() {
     cylinder( d=hub_dia, h=hub_thk);
     translate( [0, 0, -attach_ring_dia/3])
	  rotate( [0, 180, 0])
	  spring_attach();
}

module springtop_solid() {
  translate( [0, 0, arm_raise])  hub();
  rings();
}

module springtop() {
     difference() {
	  springtop_solid();
	  for( a=[0:120:240]) {
	       rotate( [0, 0, a]) {
		    // generate ring
		    translate( [ring_offset, 0, 0])
			 translate( [0, 0, -e]) cylinder( d=ring_hole, h=10);
	       }
	  }
	  
     }
}





// include <grommet.scad>
// one "grommet"
//
// 2025-05-29- add retaining clip

e = 0.1;

// gtop_dia1 = 12.72;
// gtop_dia2 = 12.53;
// gtop_hgt = 1.5;

gtop_dia1 = 11.75;
gtop_dia2 = 11.5;
gtop_hgt = 1.5;

g_shoulder = 2.5;		/* shoulder to support mesh */

//gwall_thk = 0.5;
gwall_thk = 1.0;

// ghole_dia from geom.scad
gbody_dia = ghole_dia+2*gwall_thk;

gheight = 5.0;

garm_wid = 10;

// center "rivet" peg
gpeg_len = 5;

// for McMaster clip 98410A111 (1/8)
groove_wid = 0.012*mm;
groove_dia = 0.117*mm;
// groove_dia = 0.1*mm;    /* make more visible for render */
groove_offset = 0.75;		/* offset from end of peg */
gpeg_dia = groove_dia + 0.012*mm;

echo("peg dia", gpeg_dia);

// // for McMaster clip 98410A110 (3/16)
// gpeg_dia = 4.5; // 0.177"
// groove_wid = 0.018*mm;
// groove_dia = 0.168*mm;
// groove_offset = 0.75;		/* offset from end of peg */


// hole for spring?
gcenter_hole = 1.67;

module gbody() {
  echo("gbody:");
  echo("d1=",gtop_dia1,"d2=",gtop_dia2,"h=",gtop_hgt);
  cylinder( d1=gtop_dia1, d2=gtop_dia2, h=gtop_hgt);
  echo("translate ", -gheight+gtop_hgt, "d=",gbody_dia, "h=",gheight);
  translate( [0, 0, -gheight+gtop_hgt])
    cylinder( d=gbody_dia, h=gheight);
}

module grommet() {
  difference() {
    translate( [0, 0, -gtop_hgt])
      gbody();
    translate( [0, 0, -gheight-e])
      cylinder( d=ghole_dia, h=gheight+2*e);
  }
}

module grommet3() {
  for( a=[0:120:240]) {
    rotate( [0, 0, a]) {
      // generate one grommet
      translate( [ring_offset, 0, 0]) grommet();
      // generate body
      // first a cylinder around the spring attach
      translate( [0, 0, -gtop_hgt]) cylinder( h=thick, d=6);
      // then some arbitrary parts to extend support out between the rings
      translate( [1.5, 0, -gtop_hgt])
	   rotate( [0, 0, 60])
	   cube( [5, 3, thick]);
    }
  }
  // fill in the center with a small plug
  translate( [0, 0, -gtop_hgt])
    cylinder( d=2, h=thick);
}

// generate a (positive) groove geometry for a McMaster clip
module clip_groove( dia, wid) {
  difference() {
    cylinder( h=wid, d=dia+3);
    translate( [0, 0, -e])
      cylinder( h=wid+2*e, d=dia);
  }
}

module clip() {
  rotate( [0, 90, 90])
//    import("98410A110_Ring.stl");
       import("98410A111_Ring.stl");       
}


module apeg( p_dia, p_len, g_offset, g_dia, g_wid)
{
     difference() {
	  cylinder( d=p_dia, h=p_len);
	  translate( [0, 0, g_offset])
	       clip_groove( g_dia, g_wid);
     }
     translate( [0, 0, p_len-g_shoulder])
     cylinder( d=p_dia+2.5, h=g_shoulder);
}

module grommets() {
     grommet3();
     translate( [0, 0, -gpeg_len-gtop_hgt+e]) {
	  apeg(gpeg_dia, gpeg_len, groove_offset, groove_dia, groove_wid);
     }
     // option: loop to hook on spring
     translate( [-0.3, -wire_dia/2, attach_ring_dia/2-attach_wire_dia])
	  spring_attach();
}


//include <cap.scad>
//
// section of simulated ninjaCap material
//

cap_hole_dia = gbody_dia;
cap_ring_wid = 1.6;
cap_thick = 1.0;

cap_mesh_wid = 0.7;

module test_triangle() {
  color("red") linear_extrude( height=cap_thk)
    polygon( points = [[6*sqrt(3)-3, 0], [-3, -6], [-3, 6]]);
}

// one ring for either source or detector
module cap_ring() {
  // optode ring
  difference() {
    cylinder( d=cap_hole_dia+2*cap_ring_wid, h=cap_thick);
    translate( [0, 0, -e])
      cylinder( d=cap_hole_dia, h=cap_thick+2*e);
  }
  cap_mesh();
}

// generate attachment tabs to merge into continuous mesh
module cap_mesh() {
     for( a=[0:60:300]) {
	  rotate( [0, 0, a])
	  translate( [-cap_mesh_wid/2, cap_hole_dia/2+cap_ring_wid-e, 0])
	       cube( [cap_mesh_wid, 1, cap_thick]);
     }
}

module cap_triad_with_center() {
     for( a=[0:120:240]) {
	  rotate( [0, 0, a-60]) {
	       translate( [ring_offset, 0, 0]) {
		 cap_ring();
	       }
	  }
     }
     // center attach ring
     cylinder( d=gpeg_dia+2*cap_ring_wid, h=cap_thick);
}

module cap_triad_rings() {
     difference() {
	  cap_triad_with_center();
	  for( a=[0:120:240]) {
	       rotate( [0, 0, a-60]) {
		    translate( [ring_offset, 0, -e]) {
			 cylinder( d=cap_hole_dia, h=cap_thick+2*e);
		    }
	       }
	  }
	  translate( [0, 0, -e])
	       cylinder( d=gpeg_dia, h=cap_thick+2*e);
     }
}

module cap_triad() {
     translate( [0, 0, -body_hgt-8.1]) {
	  cap_triad_rings();
	  if( sources) 
	   translate( [-6*sqrt(3)-3, 0, 0]) cap_ring();
     }
}



//include <newhex.scad>
//
// another try at hex lattice
//

hex_c2c = 12;			/* center-to-center distance */
hex_a = hex_c2c/3*sqrt(3);	/* edge length */
hex_h = hex_c2c/2;

hex_thk = 0.8;
hex_wid = 1.2;

// draw an attachment donut
module donut() {
  cylinder( h=hex_thk, d=5);
}

// draw a donut hole
module donut_hole() {
  translate( [0, 0, -e])
    cylinder( h=hex_thk+2*e, d=gpeg_dia);
}

// draw a "star" from a virtex
module star() {
  for( th = [0:120:240])
    rotate( [0, 0, th])
      translate( [0, -hex_wid/2, 0])
      cube( [hex_a, hex_wid, hex_thk]);
}

module hexl( rows, cols) {
  difference() {
    hexl_mesh( rows, cols);
    hexl_holes( rows, cols);
  }
}

module hexl_mesh( rows, cols) {
  // calculate approximate center and move there
  hex_off_x = -3*hex_a*(cols/2);
  hex_off_y = -2*hex_h*(rows/2);
  translate( [hex_off_x, hex_off_y, 0]) {
    // loop over columns
    for( k = [0:cols]) {
      translate( [3*hex_a*k, 0, 0]) {
	// loop over rows
	for( i = [0:rows]) {
	  translate( [0, 2*hex_h*i, 0]) {
	    star();
	    translate( [1.5*hex_a, hex_h, 0]) star();
	    translate( [hex_a, hex_c2c, 0]) {
		if( !(i%2) && !(k%2)) donut();
		if( i%2 && k%2) donut();
	    }
	  }
	}
      }
    }
  }
}

module hexl_holes( rows, cols) {
  // calculate approximate center and move there
  hex_off_x = -3*hex_a*(cols/2);
  hex_off_y = -2*hex_h*(rows/2);
  translate( [hex_off_x, hex_off_y, 0]) {
    // loop over columns
    for( k = [0:cols]) {
      translate( [3*hex_a*k, 0, 0]) {
	// loop over rows
	for( i = [0:rows]) {
	  translate( [0, 2*hex_h*i, 0]) {
	    translate( [hex_a, hex_c2c, 0]) {
		if( !(i%2) && !(k%2)) donut_hole();
		if( i%2 && k%2) donut_hole();
	    }
	  }
	}
      }
    }
  }
}



module optodes( spread, cap) {
  optode_down = -body_hgt-0.5;
  // 3-way symmetry
  color("gray")
  for( a=[0:120:240]) {
    rotate( [0, 0, a]) {
      translate( [spread*ring_offset, 0, optode_down]) {
	if( cap == 2 || cap == 3) {
	  if( a == 0) {
	    optode( 0, 4, 150, 2, 210, 2);
	  } else if( a == 120) {
	    optode( 210, 2, 0, 0, 0, 0);
	  } else {
	    optode( 150, 2, 0, 0, 0, 0);
	  }
	}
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
    color("white") springtop();
    optodes( 1, 3);
    color("blue") rotate([ 0, 0, 90]) translate([0, 0, arm_raise-spring_len-2.2]) spring();
    //   // flexi circuit
     //       rotate( [0, 0, 90]) translate( [-146.5, 73.8, -7])   color("green") import("hpk_5mm.stl",10);
  }
  // cap
  //  color("violet") cap_triad();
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
    // optode( 0, 4, 150, 2, 210, 2);  // two-opening
    // optode( 0, 0, 0, 0, 0, 0);       // no openings
    // optode( 210, 2, 0, 0, 0, 0);       // single opening
    // optodes( 2, 3);
    // springtop();
    // rotate( [0, 0, 90]) translate( [-146.5, 73.8, -8]) import("hpk_5mm.stl",10);
    grommets();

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



