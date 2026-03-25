`timescale 1ns / 1ps

module hc_74_xor(
    input [6:0] data,
    output reg [6:0] hc_data
);
    reg [2:0] pos;
    integer i;
    
    always @(data) begin
        pos = 3'b000;
        hc_data = data;
        
        for (i = 0; i < 7; i = i + 1) begin
            if (data[i] == 1) begin
                pos = pos ^ (i + 1);
            end
        end
        
        if (pos != 0) begin
            hc_data[pos - 1] = ~data[pos - 1];
            $display("Error detected at position %d, input data: %b", pos, data);
        end
    end
endmodule
