///////////////////////////////////////////////////////////////////////
// shiftreg
//
// Purpose: Parallel-in, serial-out shift register. Load captures D,
//          Shift moves the contents one place towards bit 0. The bit
//          on SerialOut is always Q[0], so the LSB goes out first, as
//          the UART frame requires. Built structurally from the
//          generic mux2 and flopenr cells.
// Author:  Ratko Pilipovic
// Date:    16 November 2026
///////////////////////////////////////////////////////////////////////

module shiftreg #(parameter WIDTH = 8) (
  input  logic             clk, reset,
  input  logic             Load, Shift,
  input  logic [WIDTH-1:0] D,
  output logic             SerialOut);

  logic [WIDTH-1:0] Q, ShiftedQ, NextQ;
  logic             En;

  // Q shifted right by one, a 0 enters at the top
  assign ShiftedQ = {1'b0, Q[WIDTH-1:1]};

  // Load has priority over Shift
  mux2 #(WIDTH)    loadmux(.D0(ShiftedQ), .D1(D), .S(Load), .Y(NextQ));

  // the register updates only when loading or shifting
  assign En = Load | Shift;
  flopenr #(WIDTH) datareg(.clk(clk), .reset(reset), .en(En), .D(NextQ), .Q(Q));

  assign SerialOut = Q[0];

endmodule
