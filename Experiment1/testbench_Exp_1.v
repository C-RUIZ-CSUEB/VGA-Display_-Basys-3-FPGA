`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/24/2024 01:45:32 PM
// Design Name: 
// Module Name: testbench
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

module testbench();
    reg rst,clk;
    wire gclk;
    GenClk gc0(clk,rst,gclk);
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
        $display("clk=%b gclk=%b time=%d",clk,gclk,$time);
    end
endmodule
