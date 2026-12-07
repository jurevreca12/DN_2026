///////////////////////////////////////////////////////////////////////
// uarttx
//
// Purpose: UART transmitter, 8N1 (8 data bits, no parity, 1 stop
//          bit). A one-cycle pulse on Start sends the byte on Data.
//          Busy is high while a frame is on the line. Done pulses for
//          one cycle at the end of the stop bit. Structural: baud rate
//          generator, shift register and control FSM.
// Author:  Ratko Pilipovic
// Date:    16 November 2026
///////////////////////////////////////////////////////////////////////

module uarttx #(parameter CLK_FREQ = 100_000_000, BAUD_RATE = 115_200) (
  input  logic       clk, reset,
  input  logic       Start,
  input  logic [7:0] Data,
  output logic       Tx,
  output logic       Busy, Done);

  // clock cycles per bit, 868 for 100 MHz and 115200 baud
  localparam LIMIT = CLK_FREQ / BAUD_RATE;

  logic Tick, BaudClear;
  logic Load, Shift, SerialBit;

  // one Tick per bit period
  baudgen #(LIMIT) baud(.clk(clk), .reset(reset), .Clear(BaudClear), .Tick(Tick));

  // holds the byte and presents it LSB first
  shiftreg #(8)    datareg(.clk(clk), .reset(reset), .Load(Load), .Shift(Shift),
                           .D(Data), .SerialOut(SerialBit));

  // frame sequencing
  uarttxctrl #(8)  ctrl(.clk(clk), .reset(reset), .Start(Start), .Tick(Tick),
                        .SerialBit(SerialBit), .Load(Load), .Shift(Shift),
                        .BaudClear(BaudClear), .Busy(Busy), .Done(Done), .Tx(Tx));

endmodule
