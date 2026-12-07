///////////////////////////////////////////////////////////////////////
// baudgen
//
// Purpose: Baud rate generator. Counts clock cycles from 0 to LIMIT-1
//          and raises Tick for one cycle at LIMIT-1, so Tick fires
//          once per bit period. Clear holds the counter at 0, which
//          lets the transmitter start every frame with a full bit.
// Author:  Ratko Pilipovic
// Date:    16 November 2026
///////////////////////////////////////////////////////////////////////

module baudgen #(parameter LIMIT = 868) (
  input  logic clk, reset,
  input  logic Clear,
  output logic Tick);

  localparam WIDTH = $clog2(LIMIT);
  localparam logic [WIDTH-1:0] LAST_COUNT = WIDTH'(LIMIT - 1);

  logic [WIDTH-1:0] Count;

  always_ff @(posedge clk)
    if (reset | Clear | Tick) Count <= '0;
    else                      Count <= Count + 1'b1;

  assign Tick = (Count == LAST_COUNT);

endmodule
