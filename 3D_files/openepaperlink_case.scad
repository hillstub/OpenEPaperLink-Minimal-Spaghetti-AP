include <BOSL2/std.scad>

$fn=50;

// Dimensions
wall = 2;
pin_spacing = 2.54;
pcb_x_size = 25.4; 
gap_between_boards = 3;
side_padding = 4.54;
x_size = side_padding + pcb_x_size + gap_between_boards + pcb_x_size + side_padding; 
y_size = 76.2;
z_size = 32;

header_holder_width = 2.5;
header_holder_slid = 0.6;

//ESP32-C6
pcb_support_y_size = 4;

module header_holder(length, height=18, close_end_one=false, close_end_two=false){
    if(close_end_one){
         translate([0,-2,0]) cube([header_holder_width, 2, height]);
    }
    
    difference(){
        cube([header_holder_width, length, height]);
        // Slot for the PCB
        translate([(header_holder_width-header_holder_slid)/2, 0, height-7.5]) cube([header_holder_slid, length+0.001, 7.5+0.001]);
    }
    
    if(close_end_two){
            translate([0, length, 0]) cube([header_holder_width, 2, height]);
    }
}

module cylinders(d=3, h=3, xs, ys){
    for(x=[0,1]){
      for(y=[0,0.5,1]){
        translate([x*xs, y*ys, 0]) cylinder(d=d, h=h);
      }   
    }
}

module base(){
    difference(){
        cuboid([x_size + 2*wall, y_size + 2*wall, z_size], rounding=4, edges = "Z", anchor=BOTTOM+FRONT+LEFT);
        
        // USB-C ports
        translate([wall + side_padding + pcb_x_size + gap_between_boards - 1 + (header_holder_width-header_holder_slid)/2, y_size+wall, wall+21.9]) 
            cuboid([10, wall+0.2, 4], rounding=1, edges="Y", anchor=BOTTOM+FRONT+LEFT);
        
        // USB-C indent for plug
        translate([wall + side_padding + pcb_x_size + gap_between_boards - 1 + (header_holder_width-header_holder_slid)/2 - 1.5, y_size+wall+1, wall+19.9]) 
            cuboid([13, 1, 8], rounding=4, edges="Y", anchor=BOTTOM+FRONT+LEFT);

        // Core hollow
        translate([wall, wall, wall]) cuboid([x_size, y_size, z_size], rounding=3, edges = "Z", anchor=BOTTOM+FRONT+LEFT);
    }
    
    // Extra support for the ESP32-C6
    translate([wall + side_padding + pcb_x_size + gap_between_boards, y_size+wall-pcb_support_y_size, 2]) 
        cube([pcb_x_size, pcb_support_y_size, 18 + 2.5]);
    
    // Screw holes
    difference(){
        translate([2*wall, 2*wall, 0]) cylinders(d=3.5, h=z_size-wall, xs=x_size-2*wall, ys=y_size-2*wall);
        translate([2*wall, 2*wall, z_size-wall-4]) cylinders(d=2, h=4, xs=x_size-2*wall, ys=y_size-2*wall);
    }

    translate([wall + side_padding, wall+2, wall]) board_raisers();
}



module board_raisers(){
    // ESP32-S3
    translate([0,7.15,0]){
        // 11.85 can probably be 4.5*pin_spacing, but didn't test that.
        // left header support
        translate([0, 11.85, 0]) header_holder(length=17.5*pin_spacing, close_end_two=true);

         // right header support
        translate([pcb_x_size - header_holder_width, 11.85+pin_spacing, 0]) header_holder(length=16.5*pin_spacing, close_end_two=true);
        translate([pcb_x_size - header_holder_width, 0, 0]) header_holder(length=4.5*pin_spacing, close_end_one=true);
    }

    // ESP32-C6
    translate([pcb_x_size + gap_between_boards, 22, 0])
    {
        // left header support
        translate([0, 0, 0]) header_holder(length=pin_spacing*9.5, close_end_one=true);
        translate([0, pin_spacing*10.5, 0]) header_holder(length=pin_spacing*5.5, close_end_two=true);

        // right header support
        translate([pcb_x_size - header_holder_width, 0, 0]) header_holder(length=pin_spacing*10.5, close_end_one=true);
    }
}

module lid(){
    z_translate = 10;
    translate([wall, wall, z_size+z_translate]){
        difference(){
            cuboid([x_size, y_size, wall], rounding=3, edges = "Z", anchor=BOTTOM+FRONT+LEFT);
            translate([wall, wall, 0]) cylinders(d=2, h=4, xs=x_size-2*wall, ys=y_size-2*wall);
        }
    }
}



base();

lid();

