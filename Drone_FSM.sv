module Drone_FSM (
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