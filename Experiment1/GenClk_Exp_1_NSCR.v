`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/24/2024 01:44:34 PM
// Design Name: 
// Module Name: GenClk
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


module GenClk(input clk, input rst, output gclk);           //Pins clk = W5 ( due to having this 100Mhz integration 
                                                          // rst = L2 gclk = J1) these are the pin assignments on the PMOD JA section. 
    reg [13:0] ctr; // declare 14-bit register
    wire gclk;      // declare output signal
                    // continuously toggle the clock
    assign gclk = (ctr < 14'd7500) ? 1'b1 : 1'b0; // uses if/else
        // if the counter is less than 7500, set gclk to high 1, else if condition not met set to 0 as we're resetting the ctr 
        
    // trigger at the positive edge of the clock or active low reset
    always @(posedge clk or negedge rst) begin      
        if (~rst) begin // if rst==0
            ctr <= 14'd0; // set the flip flops all equal to zero
            // if reset is triggered, and the ctr is less or equal to zero, set ctr to zero.
        end else begin
            if (ctr < 14'd10000) begin
                ctr <= ctr + 14'd1;
                // if the reset was not enabled and our clock is at 1, reset the COUTNER to zero 
            end else begin
                ctr <= 14'd0; //set counter equal to zero. "<=" is equal to the assignment, non-blocking assignment
            end
        end
    end
endmodule
// Use the original file, so disable the test bench 
