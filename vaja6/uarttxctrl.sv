///////////////////////////////////////////////////////////////////////
// uarttxctrl
//
// Purpose: Control FSM of the UART transmitter (8N1, no parity).
//          IDLE waits for Start and loads the shift register. START,
//          DATA and STOP each last one bit period, measured by Tick
//          from baudgen. DATA repeats for DATA_BITS bits, shifting
//          the register after every bit except the last.
//          Tx is registered, so the serial line never glitches. It
//          resets to 1, the idle level of a UART line.
// Author:  Ratko Pilipovic
// Date:    16 November 2026
///////////////////////////////////////////////////////////////////////

module uarttxctrl #(parameter DATA_BITS = 8) (
  input  logic clk, reset,
  input  logic Start, Tick, SerialBit,
  output logic Load, Shift, BaudClear,
  output logic Busy, Done,
  output logic Tx);

  localparam CNT_WIDTH = $clog2(DATA_BITS);
  localparam logic [CNT_WIDTH-1:0] LAST_BIT = CNT_WIDTH'(DATA_BITS - 1);

  typedef enum logic [1:0] {IDLE, START, DATA, STOP} statetype;

  statetype             State, NextState;
  logic [CNT_WIDTH-1:0] BitCount;
  logic                 LastBit, TxNext;

  // state register
  always_ff @(posedge clk)
    if (reset) State <= IDLE;
    else       State <= NextState;

  // bit counter: cleared during START, advanced at the end of every data bit
  always_ff @(posedge clk)
    if (reset | (State == START))    BitCount <= '0;
    else if ((State == DATA) & Tick) BitCount <= BitCount + 1'b1;

  assign LastBit = (BitCount == LAST_BIT);

  // next state logic
  always_comb begin
    NextState = State;  // default: hold
    case (State)
      IDLE:    if (Start) NextState = START;
      START:   if (Tick) NextState = DATA;
      DATA:    if (Tick & LastBit) NextState = STOP;
      STOP:    if (Tick) NextState = IDLE;
      default: NextState = IDLE;
    endcase
  end

  // serial line level for each state
  always_comb
    case (State)
      START:   TxNext = 1'b0;
      DATA:    TxNext = SerialBit;
      default: TxNext = 1'b1;  // IDLE and STOP
    endcase

  // output register on the serial line
  always_ff @(posedge clk)
    if (reset) Tx <= 1'b1;
    else       Tx <= TxNext;

  // outputs
  assign Load      = (State == IDLE) & Start;
  assign Shift     = (State == DATA) & Tick & ~LastBit;
  assign BaudClear = (State == IDLE);
  assign Busy      = (State != IDLE);
  assign Done      = (State == STOP) & Tick;

endmodule
