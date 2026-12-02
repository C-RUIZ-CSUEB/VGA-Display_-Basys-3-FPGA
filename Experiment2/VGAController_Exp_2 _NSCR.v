`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/24/2024 01:49:06 PM
// Design Name: 
// Module Name: VGAController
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
                                                           //Pins clk = W5 ( due to having this 100Mhz integration 
                                                          //pclk = J1 ( due to having this 100Mhz integration 
                                                          //these are the pin assignments on the PMOD JA section. 
                                                          // rst = L2 
                                                          //hsync = H1 on the PMOD JA section 
                                                          //vsync = K2 on the PMOD JA section. 
                                                          
   module VGAController(input clk, input rst, output pclk, output hsync, output vsync);
    reg [13:0] ctrP; // declare 14-bit clk
    reg [13:0] ctrH; // declare 14-bit clk
    reg [18:0] ctrV; // declare 14-bit clk
    
    wire pclk;      //local variable for Pclk
    wire hsync;     // hsync output signal
    wire vsync;     //vsync output signal
  

    assign pclk = (ctrP < 14'd2) ? 1'b1 : 1'b0; // uses if/else
        // if the counter is less than 2, set gclk to high 1, else if condition not met set to 0 as we're resetting the ctr       
        // trigger at the positive edge of the clock or active low reset
    //FOR THE PCLK SPEED!! we will use this clock speed for the rest of the differnet Hsync and Vsync
    always @(posedge clk or negedge rst) begin      
        if (~rst) begin // if rst==0
            ctrP <= 14'd0; // set the register output equal to zero. 
            // if reset is triggered, and the ctr is less or equal to zero, set ctr to zero.
        end else begin
            if (ctrP < 14'd3) begin
                ctrP <= ctrP + 14'd1;
                // since we need 4 total oscilations from the CLK we will need only 0-3 which is 4 oscillations.  
            end else begin 
                ctrP <= 14'd0; //set counter equal to zero. "<=" is equal to the assignment, non-blocking assignment
            end
        end
    end
    //END FOR PCLK; it has worked before confirmed by Christopher Ruiz-Guerra
    
    /////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    ///Now im creating a counter based on the Pixel clock for a 31.25 kHz frequency which means we need to 
    ///have a counter within the 32us its there for. 
    
        assign hsync = (ctrH < 14'd96) ? 1'b0 : 1'b1; // since we want a 3.84us pulse width, we need to be off for 96 counts!


    //FOR THE Hsync SPEED!! we will use this clock speed for  Hsync
    always @(posedge pclk or negedge rst) begin      
        if (~rst) begin // if rst==0
            ctrH <= 14'd0; // set the register output equal to zero. 
            // if reset is triggered, and the ctr is less or equal to zero, set ctr to zero.
        end else begin
            if (ctrH < 14'd799) begin
                ctrH <= ctrH + 14'd1;
                //we need a frequency of 31.25kHz, so its period will be 32000ns/ 40 ns = 800 counts!
            end else begin 
                ctrH <= 14'd0; //set counter equal to zero. "<=" is equal to the assignment, non-blocking assignment
            end
        end
    end
    //END FOR hsync; it has worked before confirmed by Christopher Ruiz-Guerra 
    
    
    
            ///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    //Now im creating a counter based on the Pixel clock for a 59.98hZ frequency which means we need to 
    //have a counter within the 16672.2241us its there for. 
    
    assign vsync = (ctrV < 19'd1600) ? 1'b0 : 1'b1; // since we want it off for 64us, we do 64000ns/40ns = 1600 counts
                                                    // I will work backwards and have it be off for the time needed  
                                                    // Then I will be on until it ends/ restarts. 
      always @(posedge pclk or negedge rst) begin      
        if (~rst) begin // if rst==0
            ctrV <= 19'd0; // set the register output equal to zero. 
            // if reset is triggered, and the ctr is less or equal to zero, set ctr to zero.
        end else begin
            if (ctrV < 19'd416799) begin
                ctrV <= ctrV + 19'd1;
                // 416800clks from the bassys 3 board manual
            end else begin 
                ctrV <= 19'd0; //set     counter equal to zero.
            end
        end
    end
    
    // we have a very specific Hsync condition
    //if the reset is triggered, reset both the counters
    
//      always @(posedge pclk or negedge rst) begin      
//        if (~rst) begin // if rst==0
//            ctrV <= 19'd0; // set the register output equal to zero.
//            ctrH <= 14'd0;
//            // if reset is triggered, and the ctr is less or equal to zero, set ctr to zero.
            
//        end else begin
//            if (~(ctrH < 14'd799)) begin
//                if(~(ctrV < 19'd416799))
//                    ctrV <= 19'd0;
//                    ctrH <= 14'd0;
//                end else
//                    ctrV <= ctrV +19'd1;
//            end
//       end
       
       //else, if the H-counter is equal to 799, we will move our V counter over by 1, 
       // THIS MEANS THAT, WE'RE MOVING OUR VERTICAL POSITION OVER BY 1 PIXEL UNTIL WE REACHED THE END OF THE SCREEN!


// THIS ONE WORKS!!!
    endmodule
