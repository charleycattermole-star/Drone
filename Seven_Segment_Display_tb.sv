module Seven_Segment_Display_tb();
    reg [2:0] OUTPUT_DISPLAY_CASE;
    wire [6:0] OUTPUT_DISPLAY;
    
   Seven_Segment_Display UUT(
  .Output_Display_Case(OUTPUT_DISPLAY_CASE), . Output_Display(OUTPUT_DISPLAY));
    
    initial begin
       OUTPUT_DISPLAY_CASE = 3'b000; #10;
        OUTPUT_DISPLAY_CASE = 3'b001; #10;
        OUTPUT_DISPLAY_CASE = 3'b010; #10;
        OUTPUT_DISPLAY_CASE = 3'b011; #10;
        OUTPUT_DISPLAY_CASE = 3'b100; #10;
       OUTPUT_DISPLAY_CASE = 3'b101; #10;
        OUTPUT_DISPLAY_CASE = 3'b110; #10;
        OUTPUT_DISPLAY_CASE = 3'b111; #10;
        $stop;
    end
    
endmodule