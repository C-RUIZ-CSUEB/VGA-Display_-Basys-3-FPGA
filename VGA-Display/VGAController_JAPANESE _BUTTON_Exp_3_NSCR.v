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
                 
   module VGAController(input clk, input rst, input A, input B, output pclk, output hsync, output vsync, output [3:0] red, output [3:0] green, output [3:0] blue);
    reg [13:0] ctrP; // declare 14-bit clk
    reg [13:0] ctrH; // declare 14-bit clk
    reg [18:0] ctrV; // declare 14-bit clk
    
    
    parameter circleR = 10'd100; //radius of center circle
    parameter circleX = 10'd462; //x for center of cirlce
    parameter circleY = 10'd272;//y for center of circle 
    reg signed[9:0] dx,dy;
    reg [21:0] Dsquared; // to store the square of our distace.
    reg [21:0] Rsquared =(circleR * circleR); //
    
    
    wire [3:0] red; // declare 4 bit red
    wire [3:0] green; // declare 4-bit green
    wire [3:0] blue; // declare 4 bit blue
    


    
    wire pclk;      //local variable for Pclk
    wire hsync;     // hsync output signal
    wire vsync;     //vsync output signal
     

    assign pclk = (ctrP < 14'd2) ? 1'b1 : 1'b0; // uses if/else
        // if the counter is less than 2, set gclk to high 1, else if condition not met set to 0 as we're resetting the ctr       
        // trigger at the positive edge of the clock or active low reset
        
    assign hsync = (ctrH < 14'd96) ? 1'b0 : 1'b1; // this will be for the pulse width, so we will start with being OFF then on after
                                                  // This is based off the clock of clk
                                                  
    assign vsync = (ctrV < 19'd2) ? 1'b0 : 1'b1; // this will be for the pulse width, first we're being OFF then ON, were using 
                                                // the Lines of our display
                            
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
 
                                                        
    //FOR THE Hsync SPEED!! we will use this p-clock speed for  Hsync
    always @(posedge pclk or negedge rst) begin      
        if (~rst) begin // if rst==0
            ctrH <= 14'd0; // set the register outputs equal to zero when the rst isnt triggered.
            ctrV <= 19'd0; 
            // if reset is triggered, and the ctr is less or equal to zero, set ctr to zero.
        end else begin
            if (ctrH < 14'd799) begin   
                ctrH <= ctrH + 14'd1;
                //we need a frequency of 31.25kHz, so its period will be 32000/ 40 ns = 800 counts!
                // this is the last time we need to create a clock speed. next it's LINES!
                
            end else begin 
                ctrH <= 14'd0; //set counter equal to zero. "<=" is equal to the assignment, non-blocking clk
                
                if (ctrV >= 19'd520)begin //we're resetting we're exceeding our Lines 
                    ctrV <= 19'd0;
                end else begin
                    ctrV <= ctrV +19'd1;
                    // if we're not exceeding our line limit, Vertical counter goes up( or down technically )
                     // by 1.
                end
            end
        end
    end    
    
    
    
    always @(posedge pclk) begin      
        dx= ctrH - circleX;
        dy = ctrV- circleY;
        Dsquared = (dx*dx) + (dy*dy);
    end 

     assign red = ({A,B} == 2'b01) ? 
     (ctrH >=14'd144 && ctrH<=14'd784 && ctrV >=14'd31 && ctrV <= 14'd511) ? 4'b1111: 4'b0000: // red will be on forver!
     
     ({A,B} == 2'b10) ? 
     ((ctrH >= 14'd357 & ctrH <=14'd784)) ? 4'b1111: 4'b0000 :
     (ctrH >= 14'd144 & ctrH <=14'd784)&((ctrV >= 14'd31 & ctrV <=14'd191)||(ctrV >= 14'd351 & ctrV <=14'd511)) ? 4'b1111: 4'b0000 ;
     
     assign green = ({A,B} == 2'b01) ? 
        (ctrH >=14'd144 && ctrH<=14'd784 && ctrV >=14'd31 && ctrV <= 14'd511 && Dsquared >=Rsquared ) ? 4'b1111: 4'b0000:
        
       ({A,B} == 2'b10)?
       ((ctrH >= 14'd357 & ctrH <=14'd570)) ? 4'b1111: 4'b0000 :
       (ctrH >= 14'd144 & ctrH <=14'd784)&(ctrV >= 14'd31 & ctrV <=14'd191) ? 4'b1111: 4'b0000;
        
        
     assign blue = ({A,B} == 2'b01) ? 
        (ctrH >=14'd144 && ctrH<=14'd784 && ctrV >=14'd31 && ctrV <= 14'd511 && Dsquared >=Rsquared ) ? 4'b1111: 4'b0000:// 
        
        ({A,B} == 2'b10) ? 
        ((ctrH >= 14'd144 & ctrH <=14'd570)) ? 4'b1111: 4'b0000 :
         (ctrH >= 14'd144 & ctrH <=14'd784)&(ctrV >= 14'd31 & ctrV <=14'd351) ? 4'b1111: 4'b0000 ; 
         
         
         // french flag
//        assign blue = ((ctrH >= 14'd144 & ctrH <=14'd570)) ? 4'b1111: 4'b0000 ;
//        assign red = ((ctrH >= 14'd357 & ctrH <=14'd784)) ? 4'b1111: 4'b0000 ;
//        assign green =((ctrH >= 14'd357 & ctrH <=14'd570)) ? 4'b1111: 4'b0000 ;


         
///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////       
         
//     assign red = ({A,B} == 2'b10) ? 
//     ((ctrH >= 14'd144 & ctrH <=14'd784)&((ctrV >= 14'd31 & ctrV <=14'd191)||(ctrV >= 14'd351 & ctrV <=14'd511) )) ? 4'b1111: 4'b0000: // 
     
//     (ctrH >= 14'd144 & ctrH <=14'd784)&((ctrV >= 14'd31 & ctrV <=14'd191)||(ctrV >= 14'd351 & ctrV <=14'd511)) ? 4'b1111: 4'b0000 ;
     
//     assign green = ({A,B} == 2'b10) ? 
//        ((ctrH >= 14'd144 & ctrH <=14'd784)&(ctrV >= 14'd31 & ctrV <=14'd191)) ? 4'b1111: 4'b0000: // 
//        (ctrH >= 14'd144 & ctrH <=14'd784)&(ctrV >= 14'd31 & ctrV <=14'd191) ? 4'b1111: 4'b0000 ;
        
        
//     assign blue = ({A,B} == 2'b10) ? 
//        ((ctrH >= 14'd144 & ctrH <=14'd784)&(ctrV >= 14'd31 & ctrV <=14'd351)) ? 4'b1111: 4'b0000:// 
//         (ctrH >= 14'd144 & ctrH <=14'd784)&(ctrV >= 14'd31 & ctrV <=14'd351) ? 4'b1111: 4'b0000; 
      
         
         
         //russian flag
//        assign red = ((ctrH >= 14'd144 & ctrH <=14'd784)&((ctrV >= 14'd31 & ctrV <=14'd191)||(ctrV >= 14'd351 & ctrV <=14'd511) )) ? 4'b1111: 4'b0000 ;
//        assign green =((ctrH >= 14'd144 & ctrH <=14'd784)&(ctrV >= 14'd31 & ctrV <=14'd191)) ? 4'b1111: 4'b0000 ;
//        assign blue = ((ctrH >= 14'd144 & ctrH <=14'd784)&(ctrV >= 14'd31 & ctrV <=14'd351)) ? 4'b1111: 4'b0000 ;   

endmodule

                                            
//    assign red = ((ctrH >= 14'd144 & ctrH <=14'd784)) ? 4'b1111: 4'b0000 ; // red will be on forver!
//    assign green = ((ctrH >= 14'd144 & ctrH <=14'd784)&& ((ctrV >= 14'd31 && ctrV <= 14'd191) ||ctrV >= 14'd351 && ctrV <= 14'd511))? 4'b1111: 4'b0000 ; // red will be on forver!
//    assign blue = ((ctrH >= 14'd144 & ctrH <=14'd784)&& ((ctrV >= 14'd31 && ctrV <= 14'd191) ||ctrV >= 14'd351 && ctrV <= 14'd511))? 4'b1111: 4'b0000 ; // red will be on forver!

//    assign green =(((ctrH >= 14'd144 && ctrH <=Lower)||(ctrH >= Upper && ctrH <=14'd784)) && (ctrV >= 14'd31 & ctrV <=14'd225)) ? 4'b1111: 4'b0000 ;
 //  assign blue = ((ctrH >= 14'd144 & ctrH <=Lower)&&(ctrV >= 14'd31 & ctrV <=14'd351)) ? 4'b1111: 4'b0000 ;
                                                





//        if(ctrH >=14'd144 && ctrH<=14'd784 && ctrV >=14'd31 && ctrV <= 14'd511)begin
//            if(Dsquared <=Rsquared)begin
//            //we're currently in the circle, change color to red 
//                assign red = 4'b1111;
//                green =4'b0000;
//                blue = 4'b0000;
//            end else begin
//            //else set everything to white 
//                red = 4'b1111;
//                green =4'b1111;
//                blue = 4'b1111;
//                end
//           end
//       end


