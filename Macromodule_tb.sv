`timescale 1ns / 1ps

module Macromodule_tb();
    reg CLK;
    reg [6:0] DATA;
    
    wire [7:0] PROPELLOR_POWER;
    wire [2:0] ACTIVE_ACTION;
    wire ONOFF;
    wire [6:0] OUTPUT_DISPLAY;
    
    wire [6:0] MHC_DATA;
    wire [2:0] MOUTPUT_DISPLAY_CASE;
    
    // Clock generation
    initial
        begin
        CLK = 0;
        forever #1 CLK = ~CLK;
    end
    
    // Macromodule instantiation
    Macromodule dut(.mclk(CLK), .mdata(DATA),
    .mOnOff(ONOFF), .mActive_Action(ACTIVE_ACTION), .mPropellor_Power(PROPELLOR_POWER),
    .mOutput_Display(OUTPUT_DISPLAY),
    .mhc_data(MHC_DATA), .mOutput_Display_Case(MOUTPUT_DISPLAY_CASE)
    );
    
    initial
    begin
    // Test all states of the drone, do test with 1-bit error inputs as well
    #10     DATA = 7'b0000111;
    #10     DATA = 7'b0000000;
    #10     DATA = 7'b0011110;
    #10     DATA = 7'b0011110;
    #10     DATA = 7'b0011010;
    #10     DATA = 7'b0101101;
    #10     DATA = 7'b0000111;
    #10     DATA = 7'b1100010;
    #10     DATA = 7'b0110100;
    #10     DATA = 7'b1010101;
    #10     DATA = 7'b1001100;
    #10     DATA = 7'b1001100;
    #10     DATA = 7'b1001000;
    #10     DATA = 7'b1111111;
    #10     DATA = 7'b0011110;
    #10     DATA = 7'b0101001;
    #10     DATA = 7'b0101101;
    #10     DATA = 7'b0000111;
    #10     DATA = 7'b0000000;
    #10     $finish;
    end
    
endmodule