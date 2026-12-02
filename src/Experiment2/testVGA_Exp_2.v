`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/24/2024 01:50:14 PM
// Design Name: 
// Module Name: testVGA
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////



module testVGA();
    reg rst,clk;
    wire pclk;
    wire hsync;
    wire vsync;

    
    VGAController callit(clk,rst,pclk,hsync,vsync);
    always begin
        #10 clk = ~clk; // trigger the clock every 20 ticks
    end
    
    initial begin
        rst = 1'b0; // reset the system
        clk = 1'b0; // set the initial value of the clock
        #15
        rst = 1'b1; // start the state machine
        #4000000000; // let it run for 400 million time ticks 
      end
    // when a rising edge is detected on clock, print the time and the
    // associated values of clk and gclk.
    always @(posedge clk) begin
        $display(pclk,hsync,vsync,$time);
    end
endmodule
