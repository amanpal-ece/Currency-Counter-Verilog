module currency_counter ( 
    input wire clk, 
    input wire rst, 
    input wire pulse_in, 
    output reg [15:0] count 
); 

    // 2-Stage Synchronizer
    reg sync1, sync2; 
    always @(posedge clk or posedge rst) begin 
        if (rst) begin
            sync1 <= 1'b0;
            sync2 <= 1'b0;
        end else begin
            sync1 <= pulse_in; 
            sync2 <= sync1; 
        end
    end 

    // Edge Detector
    reg prev; 
    wire rising_edge; 
    always @(posedge clk or posedge rst) begin 
        if (rst)
            prev <= 1'b0;
        else
            prev <= sync2; 
    end 
assign rising_edge = sync2 & ~prev; 

    // FSM State Encoding
    parameter IDLE         = 2'b00, 
              DETECT       = 2'b01, 
              COUNT        = 2'b10, 
              WAIT_RELEASE = 2'b11;

    reg [1:0] state, next_state; 

    // State Register
    always @(posedge clk or posedge rst) begin 
        if (rst) 
            state <= IDLE; 
        else 
            state <= next_state; 
    end 
// Next State Combinational Logic 
    always @(*) begin 
        case (state) 
            IDLE: 
                next_state = (rising_edge) ? DETECT : IDLE; 
            DETECT: 
                next_state = COUNT; 
            COUNT: 
                next_state = WAIT_RELEASE; 
            WAIT_RELEASE: 
                next_state = (sync2 == 1'b0) ? IDLE : WAIT_RELEASE; 
            default: 
                next_state = IDLE; 
        endcase 
    end 

    // Output Counter Logic
    always @(posedge clk or posedge rst) begin 
        if (rst) 
            count <= 16'd0; 
        else if (state == COUNT) 
            count <= count + 1'b1;  // Increments count by 1 per valid pulse
    end 

endmodule
`timescale 1ns/1ps
