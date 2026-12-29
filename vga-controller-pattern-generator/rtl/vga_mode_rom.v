`timescale 1ns/1ps
// =============================================================================
// Timing of the seven built-in modes, in the order of a Linux "modeline":
//   active, sync start, sync end, total   (first horizontal, then vertical)
// Each number is a position counted from the start of the active picture, so
// the timing generator needs comparators only and no adders.
// =============================================================================
module vga_mode_rom (
    input  wire [2:0]  mode,
    output reg  [97:0] timing      // {hact,hss,hse,htot, vact,vss,vse,vtot, hpol,vpol}, pol 1 = positive
);
    always @* case (mode)
        //                active    sync start sync end total    active   sync start sync end  total    pol       pixel clock
        3'd0: timing = {12'd640,  12'd656,  12'd752,  12'd800,  12'd480,  12'd490,  12'd492,  12'd525,  2'b00}; //  25.175 MHz
        3'd1: timing = {12'd800,  12'd840,  12'd968,  12'd1056, 12'd600,  12'd601,  12'd605,  12'd628,  2'b11}; //  40.000 MHz
        3'd2: timing = {12'd1024, 12'd1048, 12'd1184, 12'd1344, 12'd768,  12'd771,  12'd777,  12'd806,  2'b00}; //  65.000 MHz
        3'd3: timing = {12'd1280, 12'd1390, 12'd1430, 12'd1650, 12'd720,  12'd725,  12'd730,  12'd750,  2'b11}; //  74.250 MHz
        3'd4: timing = {12'd1280, 12'd1328, 12'd1440, 12'd1688, 12'd1024, 12'd1025, 12'd1028, 12'd1066, 2'b11}; // 108.000 MHz
        3'd5: timing = {12'd1440, 12'd1520, 12'd1672, 12'd1904, 12'd900,  12'd903,  12'd909,  12'd934,  2'b01}; // 106.500 MHz
        3'd6: timing = {12'd1920, 12'd2008, 12'd2052, 12'd2200, 12'd1080, 12'd1084, 12'd1089, 12'd1125, 2'b11}; // 148.500 MHz
        default: timing = 98'd0; // 7 = custom
    endcase
endmodule
