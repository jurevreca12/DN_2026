///////////////////////////////////////////////////////////////////////
// hellotxctrl
//
// Purpose: Message sender FSM. A pulse on Send walks Addr through the
//          MSG_LEN characters of msgrom. For every character it pulses
//          TxStart for one cycle, then waits for TxDone from the UART
//          transmitter before moving to the next one. Send is ignored
//          while a message is being sent.
// Author:  Ratko Pilipovic
// Date:    16 November 2026
///////////////////////////////////////////////////////////////////////

module hellotxctrl #(parameter MSG_LEN = 14) (
  input  logic       clk, reset,
  input  logic       Send, TxDone,
  output logic [3:0] Addr,
  output logic       TxStart, Busy);

  localparam logic [3:0] LAST_ADDR = 4'(MSG_LEN - 1);

  typedef enum logic [1:0] {IDLE, START, WAIT} statetype;

  statetype State, NextState;
  logic     LastChar;

  // state register
  always_ff @(posedge clk)
    if (reset) State <= IDLE;
    else       State <= NextState;

  // character address: reset on a new message, advanced after each character
  always_ff @(posedge clk)
    if (reset | ((State == IDLE) & Send)) Addr <= '0;
    else if ((State == WAIT) & TxDone)    Addr <= Addr + 1'b1;

  assign LastChar = (Addr == LAST_ADDR);

  // next state logic
  always_comb begin
    NextState = State;  // default: hold
    case (State)
      IDLE:    if (Send) NextState = START;
      START:   NextState = WAIT;
      WAIT:    if (TxDone & LastChar) NextState = IDLE;
               else if (TxDone)       NextState = START;
      default: NextState = IDLE;
    endcase
  end

  // outputs
  assign TxStart = (State == START);
  assign Busy    = (State != IDLE);

endmodule
