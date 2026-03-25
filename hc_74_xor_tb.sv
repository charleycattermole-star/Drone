`timescale 1ns / 1ps

module hc_74_xor_tb();
    reg [6:0] DATA;
    wire [6:0] HC_DATA;

 
    hc_74_xor uut (
        .data(DATA),
        .hc_data(HC_DATA)
    );

    integer i, j;

    initial begin
        $display("=== no errors ===");
        DATA = 7'b0000000; #10;
        DATA = 7'b1010101; #10;
        DATA = 7'b1111000; #10;
        DATA = 7'b0101010; #10;

        $display("\n=== one bit ===");
        for (i = 0; i < 7; i = i + 1) begin
            DATA = 7'b1101101;  
            DATA[i] = ~DATA[i]; 
            #10;
        end

        $display("\n=== Two bit) ===");
        DATA = 7'b1011011;
        for (i = 0; i < 7; i = i + 1) begin
            for (j = i+1; j < 7; j = j + 1) begin
                DATA = 7'b1011011;
                DATA[i] = ~DATA[i];
                DATA[j] = ~DATA[j]; 
                #10;
            end
        end

        $display("\n=== done ===");
        $finish;
    end

endmodule
