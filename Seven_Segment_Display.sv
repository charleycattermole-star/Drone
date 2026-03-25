module Seven_Segment_Display(
    input [2:0] Output_Display_Case,
    output reg [6:0] Output_Display
    );
    
    reg A, B, C;
    
    always @ (Output_Display_Case)
        begin
        A = Output_Display_Case[2];
        B = Output_Display_Case[1];
        C = Output_Display_Case[0];
        
        Output_Display[6] = ~A | C | B;
        Output_Display[5] = (~A & ~C) | (B & C);
       Output_Display[4] = (~A & ~C) | (~A & B) | (B & ~C);
        Output_Display[3] = (~B & ~C) | (~A & B & C) | (A & ~B) | (A & ~C);
        Output_Display[2] = ~A | ~B | C;
        Output_Display[1] = 1'b1;
        Output_Display[0] = (~A & C) | B;
        end
endmodule
