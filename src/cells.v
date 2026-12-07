/*
This file provides the mapping from the Wokwi modules to Verilog HDL.

It's only needed for Wokwi designs.
*/

`define default_netname none

(* keep_hierarchy *)
module buffer_cell (
    input wire in,
    output wire out
    );
    assign out = in;
endmodule
module tt_um_example #(
    parameter integer CLK_HZ = 10000
) (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe
);

    // --------------------------------
    // 1. INPUT SWITCHES
    // --------------------------------

    wire sw1 = ui_in[0];
    wire sw2 = ui_in[1];
    wire dp  = ui_in[7];

    // Only one selection switch may be ON
    wire valid = sw1 ^ sw2;

    // --------------------------------
    // 2. CLOCK DIVIDER
    // --------------------------------

    localparam integer HALF_PERIOD = CLK_HZ / 2;

    reg [23:0] divider;
    reg state;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            divider <= 24'd0;
            state   <= 1'b0;
        end
        else if (divider >= HALF_PERIOD - 1) begin
            divider <= 24'd0;
            state   <= ~state;
        end
        else begin
            divider <= divider + 1'b1;
        end
    end

    // --------------------------------
    // 3. DIGIT SELECTION
    // --------------------------------

    // Switch 1: 1, 2, 1, 2
    // Switch 2: 2, 1, 2, 1

    wire is_two = state ^ sw2;

    // --------------------------------
    // 4. SEVEN-SEGMENT LOGIC
    // Common cathode: HIGH = ON
    // --------------------------------

    wire seg_a = valid & is_two;
    wire seg_b = valid;
    wire seg_c = valid & ~is_two;
    wire seg_d = valid & is_two;
    wire seg_e = valid & is_two;
    wire seg_f = 1'b0;
    wire seg_g = valid & is_two;

    // --------------------------------
    // 5. OUTPUT CONNECTIONS
    // --------------------------------

    assign uo_out[0] = seg_a;
    assign uo_out[1] = seg_b;
    assign uo_out[2] = seg_c;
    assign uo_out[3] = seg_d;
    assign uo_out[4] = seg_e;
    assign uo_out[5] = seg_f;
    assign uo_out[6] = seg_g;

    // Decimal point independent of digit
    assign uo_out[7] = dp;

    // Unused bidirectional pins
    assign uio_out = 8'b00000000;
    assign uio_oe  = 8'b00000000;

endmodule
(* keep_hierarchy *)
module and_cell (
    input wire a,
    input wire b,
    output wire out
    );

    assign out = a & b;
endmodule

(* keep_hierarchy *)
module or_cell (
    input wire a,
    input wire b,
    output wire out
    );

    assign out = a | b;
endmodule

(* keep_hierarchy *)
module xor_cell (
    input wire a,
    input wire b,
    output wire out
    );

    assign out = a ^ b;
endmodule

(* keep_hierarchy *)
module nand_cell (
    input wire a,
    input wire b,
    output wire out
    );

    assign out = !(a&b);
endmodule

(* keep_hierarchy *)
module nor_cell (
    input wire a,
    input wire b,
    output wire out
    );

    assign out = !(a | b);
endmodule

(* keep_hierarchy *)
module xnor_cell (
    input wire a,
    input wire b,
    output wire out
    );

    assign out = !(a ^ b);
endmodule

(* keep_hierarchy *)
module not_cell (
    input wire in,
    output wire out
    );

    assign out = !in;
endmodule

(* keep_hierarchy *)
module mux_cell (
    input wire a,
    input wire b,
    input wire sel,
    output wire out
    );

    assign out = sel ? b : a;
endmodule

(* keep_hierarchy *)
module dff_cell (
    input wire clk,
    input wire d,
    output reg q,
    output wire notq
    );

    assign notq = !q;
    always @(posedge clk)
        q <= d;

endmodule

(* keep_hierarchy *)
module dffr_cell (
    input wire clk,
    input wire d,
    input wire r,
    output reg q,
    output wire notq
    );

    assign notq = !q;

    always @(posedge clk or posedge r) begin
        if (r)
            q <= 0;
        else
            q <= d;
    end
endmodule

(* keep_hierarchy *)
module dffsr_cell (
    input wire clk,
    input wire d,
    input wire s,
    input wire r,
    output reg q,
    output wire notq
    );

    assign notq = !q;

    always @(posedge clk or posedge s or posedge r) begin
        if (r)
            q <= 0;
        else if (s)
            q <= 1;
        else
            q <= d;
    end
endmodule
