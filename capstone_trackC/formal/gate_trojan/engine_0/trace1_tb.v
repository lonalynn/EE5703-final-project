`ifndef VERILATOR
module testbench;
  reg [4095:0] vcdfile;
  reg clock;
`else
module testbench(input clock, output reg genclock);
  initial genclock = 1;
`endif
  reg genclock = 1;
  reg [31:0] cycle = 0;
  reg [7:0] PI_data_in;
  reg [31:0] PI_key;
  wire [0:0] PI_clk = clock;
  reg [0:0] PI_rst_n;
  gate_props UUT (
    .data_in(PI_data_in),
    .key(PI_key),
    .clk(PI_clk),
    .rst_n(PI_rst_n)
  );
`ifndef VERILATOR
  initial begin
    if ($value$plusargs("vcd=%s", vcdfile)) begin
      $dumpfile(vcdfile);
      $dumpvars(0, testbench);
    end
    #5 clock = 0;
    while (genclock) begin
      #5 clock = 0;
      #5 clock = 1;
    end
  end
`endif
  initial begin
`ifndef VERILATOR
    #1;
`endif
    // UUT.$formal$gate_props.\sv:29$10_EN  = 1'b0;
    UUT._witness_.anyinit_procdff_47 = 1'b0;
    UUT.seen = 1'b0;
    UUT.u_gate.cnt = 8'b00000000;
    UUT.was_count = 8'b00000000;
    UUT.was_in_reset = 1'b0;
    UUT.was_unlocked = 1'b0;

    // state 0
    PI_data_in = 8'b00000001;
    PI_key = 32'b11011110101011011011111011101111;
    PI_rst_n = 1'b0;
  end
  always @(posedge clock) begin
    genclock <= cycle < 0;
    cycle <= cycle + 1;
  end
endmodule
