module Drone_FSM_tb;

    reg clk;
    reg rst;
    reg [6:0] hc_data;

    wire onoff;
    wire [7:0] propeller_power;
    wire [2:0] active_action;
    wire [2:0] display_case;

    drone_fsm uut (
        .clk(clk), 
        .rst(rst), 
        .hc_data(hc_data), 
        .onoff(onoff), 
        .propeller_power(propeller_power), 
        .active_action(active_action), 
        .display_case(display_case)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst = 1;
        hc_data = 7'b000_0000; 

        #20;
        rst = 0;
        
        #20;
        
        hc_data[2] = 1; 
        #10;

        #20;
        hc_data[6:4] = 3'd1; 
        #10;
        
        #20; 
        
        hc_data[6:4] = 3'd0; 
        #10;

        #20;
        hc_data[6:4] = 3'd7; 
        #10; 
        
        hc_data[6:4] = 3'd0; 
        
        #10; 
        
        #10; 
        
        #10; 
        
        #10;

        #20;
        hc_data[6:4] = 3'd1; 
        #10;
        
        hc_data[2] = 0; 
        #10;

        #50;
        $finish;
    end
      
endmodule