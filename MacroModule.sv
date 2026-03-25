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

module drone_fsm (
    input wire clk,
    input wire rst,
    input wire [6:0] hc_data,
    
    output reg onoff,
    output reg [7:0] propeller_power,
    output reg [2:0] active_action,
    output reg [2:0] display_case
);

    localparam OFF      = 4'd0;
    localparam IDLE     = 4'd1;
    localparam FORWARD  = 4'd2;
    localparam RIGHT    = 4'd3;
    localparam BACKWARD = 4'd4;
    localparam LEFT     = 4'd5;
    localparam CAPTURE  = 4'd6;
    localparam SEED_0   = 4'd7;
    localparam SEED_1   = 4'd8;
    localparam SEED_2   = 4'd9;
    localparam PEST_0   = 4'd10;
    localparam PEST_1   = 4'd11;
    localparam PEST_2   = 4'd12;

    reg [3:0] current_state, next_state;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            current_state <= OFF;
        end else begin
            current_state <= next_state;
        end
    end

    always @(*) begin
        next_state = current_state; 

        if (hc_data[2] == 1'b0) begin
            next_state = OFF;
        end 
        else begin
            case (current_state)
                OFF: begin
                    next_state = IDLE;
                end

                IDLE: begin
                    case (hc_data[6:4])
                        3'd0: next_state = IDLE;
                        3'd1: next_state = FORWARD;
                        3'd2: next_state = RIGHT;
                        3'd3: next_state = BACKWARD;
                        3'd4: next_state = LEFT;
                        3'd5: next_state = CAPTURE;
                        3'd6: next_state = SEED_0;
                        3'd7: next_state = PEST_0;
                        default: next_state = IDLE;
                    endcase
                end

                FORWARD:  next_state = (hc_data[6:4] == 3'd1) ? FORWARD  : IDLE;
                RIGHT:    next_state = (hc_data[6:4] == 3'd2) ? RIGHT    : IDLE;
                BACKWARD: next_state = (hc_data[6:4] == 3'd3) ? BACKWARD : IDLE;
                LEFT:     next_state = (hc_data[6:4] == 3'd4) ? LEFT     : IDLE;

                CAPTURE:  next_state = IDLE;

                SEED_0:   next_state = SEED_1;
                SEED_1:   next_state = SEED_2;
                SEED_2:   next_state = IDLE;

                PEST_0:   next_state = PEST_1;
                PEST_1:   next_state = PEST_2;
                PEST_2:   next_state = IDLE;

                default:  next_state = IDLE;
            endcase
        end
    end

    always @(*) begin
        onoff = 1'b1;
        propeller_power = 8'h55;
        active_action = 3'd0;
        display_case = 3'd0;

        case (current_state)
            OFF: begin
                onoff = 1'b0;
                propeller_power = 8'h00;
                active_action = 3'd0; 
                display_case = 3'd0; 
            end
            
            IDLE: begin
            end

            FORWARD: begin
                propeller_power = 8'h7D;
                display_case = 3'd1;
            end
            RIGHT: begin
                propeller_power = 8'h5F;
                display_case = 3'd2;
            end
            BACKWARD: begin
                propeller_power = 8'hD7;
                display_case = 3'd3;
            end
            LEFT: begin
                propeller_power = 8'hF5;
                display_case = 3'd4;
            end

            CAPTURE: begin
                active_action = 3'd1;
                display_case = 3'd5;
            end

            SEED_0, SEED_1, SEED_2: begin
                active_action = 3'd2;
                display_case = 3'd7;
            end

            PEST_0: begin
                active_action = 3'd4;
                display_case = 3'd6;
            end
            PEST_1: begin
                active_action = 3'd0; 
                display_case = 3'd6;
            end
            PEST_2: begin
                active_action = 3'd4;
                display_case = 3'd6;
            end
        endcase
    end

endmodule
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

macromodule Macromodule(
    input [6:0] mdata,
    input mclk,
    output [7:0] mPropellor_Power,
    output [2:0] mActive_Action,
    output mOnOff,
    output [6:0] mOutput_Display,
    output [6:0] mhc_data,
    output [2:0] mOutput_Display_Case
);
    
    wire [6:0] mhc_data_wire;
    wire [7:0] mPropellor_Power_wire;
    wire mOnOff_wire;
    wire [2:0] mActive_Action_wire;
    wire [2:0] mOutput_Display_Case_wire;
    wire [6:0] mOutput_Display_wire;

    // 1. Error Correction Instance
    hc_74_xor hc_inst(.data(mdata), .hc_data(mhc_data_wire));
    
    // 2. FSM Instance (CORRECTED CONNECTIONS)
    drone_fsm FSM_inst(
        .clk(mclk), 
        .rst(1'b0), // Tied to 0 because Macromodule has no reset input
        .hc_data(mhc_data_wire),
        
        // Mapping wire names (left) to FSM port names (right)
        .display_case(mOutput_Display_Case_wire), 
        .onoff(mOnOff_wire), 
        .active_action(mActive_Action_wire),
        .propeller_power(mPropellor_Power_wire)
    );
    
    // 3. Display Instance
    Seven_Segment_Display disp_inst(
        .Output_Display_Case(mOutput_Display_Case_wire),
        .Output_Display(mOutput_Display_wire)
    );
    
    // Output Assignments
    assign mOnOff = mOnOff_wire;
    assign mActive_Action = mActive_Action_wire;
    assign mOutput_Display = mOutput_Display_wire;
    assign mPropellor_Power = mPropellor_Power_wire;
    assign mhc_data = mhc_data_wire;
    assign mOutput_Display_Case = mOutput_Display_Case_wire;

endmodule