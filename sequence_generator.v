// ===================================================================================
// Sequence  Generator Module - Digital Design Using Verilog
// ============================================================================
// Description: This module generates a specific sequence (1011) using a 
//              state machine approach. It demonstrates fundamental digital 
//              design concepts including state machines, sequential logic,
//              and combinational logic in Verilog.
//
// Features:
//   - Generates sequence: 1, 0, 1, 1, repeat
//   - Uses finite state machine (FSM) design
//   - Includes reset and enable controls
//   - Synchronous design with clock
// ==================================================================================

module sequence_generator (
    input wire clk,           // Clock input
    input wire reset,         // Active-high reset
    input wire enable,        // Enable signal
    output reg sequence_out   // Sequence output
);

    // State definitions for the FSM
    parameter [2:0] STATE_1 = 3'b000;  // Output 1
    parameter [2:0] STATE_0 = 3'b001;  // Output 0
    parameter [2:0] STATE_1_2 = 3'b010; // Output 1 (second 1)
    parameter [2:0] STATE_1_3 = 3'b011; // Output 1 (third 1)

    // FSM state register
    reg [2:0] current_state, next_state;

    // ========================================================================
    // Sequential Logic: State Register Updated on Clock Edge
    // ========================================================================
    always @(posedge clk or posedge reset) begin
        if (reset)
            current_state <= STATE_1;
        else if (enable)
            current_state <= next_state;
        else
            current_state <= current_state;
    end

    // ========================================================================
    // Combinational Logic: Next State Calculation
    // ========================================================================
    always @(*) begin
        case (current_state)
            STATE_1: next_state = STATE_0;      // 1 -> 0
            STATE_0: next_state = STATE_1_2;    // 0 -> 1 (second 1)
            STATE_1_2: next_state = STATE_1_3;  // 1 -> 1 (third 1)
            STATE_1_3: next_state = STATE_1;    // 1 -> 1 (back to start)
            default: next_state = STATE_1;
        endcase
    end

    // ========================================================================
    // Output Decoder: Generate Output Based on Current State
    // ========================================================================
    always @(*) begin
        case (current_state)
            STATE_1: sequence_out = 1'b1;      // Output 1
            STATE_0: sequence_out = 1'b0;      // Output 0
            STATE_1_2: sequence_out = 1'b1;    // Output 1
            STATE_1_3: sequence_out = 1'b1;    // Output 1
            default: sequence_out = 1'b0;
        endcase
    end

endmodule

// ============================================================================
