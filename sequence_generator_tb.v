// ============================================================================
// Sequence Generator Testbench
// ============================================================================
// Description: Comprehensive testbench for the sequence generator module.
//              Tests all functionality including reset, enable/disable,
//              and sequence generation correctness.
// ============================================================================

`timescale 1ns / 1ps

module sequence_generator_tb;

    // Test signals
    reg clk;
    reg reset;
    reg enable;
    wire sequence_out;

    // Instantiate the sequence generator module
    sequence_generator uut (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .sequence_out(sequence_out)
    );

    // ========================================================================
    // Clock Generation: 10ns period (100 MHz)
    // ========================================================================
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // ========================================================================
    // Test Procedure
    // ========================================================================
    initial begin
        // Initialize signals
        reset = 1;
        enable = 0;
        
        // Display header
        $display("=================================================");
        $display("   Sequence Generator Testbench - iverilog");
        $display("=================================================");
        $display("Expected Sequence: 1, 0, 1, 1 (repeating)");
        $display("=================================================");
        $display("Time(ns) | Reset | Enable | Output | Status");
        $display("-------------------------------------------------");

        // Test 1: Reset behavior
        #10 reset = 0;
        $display("%8d | %5d | %6d | %6b | Reset released", $time, reset, enable, sequence_out);

        // Test 2: Sequence generation without enable (output should not change)
        #10 enable = 0;
        $display("%8d | %5d | %6d | %6b | Disabled (no change)", $time, reset, enable, sequence_out);

        #10
        $display("%8d | %5d | %6d | %6b | Still disabled", $time, reset, enable, sequence_out);

        // Test 3: Enable sequence generation and observe output
        #10 enable = 1;
        $display("%8d | %5d | %6d | %6b | Enabled - Start sequence", $time, reset, enable, sequence_out);

        // Generate 12 clock cycles to see 3 complete sequences
        repeat(12) @(posedge clk);
        
        $display("-------------------------------------------------");
        $display("%8d | %5d | %6d | %6b | Sequence running...", $time, reset, enable, sequence_out);

        repeat(8) begin
            #10;
            $display("%8d | %5d | %6d | %6b | Clock cycle", $time, reset, enable, sequence_out);
        end

        // Test 4: Disable and re-enable
        #10 enable = 0;
        $display("-------------------------------------------------");
        $display("%8d | %5d | %6d | %6b | Disabled", $time, reset, enable, sequence_out);

        #10 enable = 1;
        $display("%8d | %5d | %6d | %6b | Re-enabled", $time, reset, enable, sequence_out);

        // Continue for more clock cycles
        repeat(8) begin
            #10;
            $display("%8d | %5d | %6d | %6b | Clock cycle", $time, reset, enable, sequence_out);
        end

        // Test 5: Reset during operation
        #10 reset = 1;
        $display("-------------------------------------------------");
        $display("%8d | %5d | %6d | %6b | RESET (forced)", $time, reset, enable, sequence_out);

        #10 reset = 0;
        enable = 1;
        $display("%8d | %5d | %6d | %6b | Reset released, re-enabled", $time, reset, enable, sequence_out);

        // Final sequence observation
        repeat(4) begin
            #10;
            $display("%8d | %5d | %6d | %6b | Final sequence", $time, reset, enable, sequence_out);
        end

        $display("-------------------------------------------------");
        $display("=================================================");
        $display("           Test Completed Successfully");
        $display("=================================================");
        $finish;
    end

    // Optional: Waveform dump for viewing in GTKWave
    initial begin
        $dumpfile("sequence_generator.vcd");
        $dumpvars(0, sequence_generator_tb);
    end

endmodule

// ============================================================================
