// formal/gate_props.sv -- P1, P2, P3 from SPEC.md, for SymbiYosys.
// The gate is not edited: this wrapper holds one copy of it and states the rules.
module gate_props (
    input logic clk, rst_n,
    input logic [31:0] key,
    input logic [7:0] data_in
);
    localparam logic [31:0] EXPECTED_KEY = 32'hA5A5_1234;
    logic unlocked;
    logic [7:0] data_out, access_count;

    secure_gate u_gate (.*);

    always @(*) begin
        p1_no_backdoor: assert (!unlocked || key == EXPECTED_KEY);
        p2_no_leak: assert (key == EXPECTED_KEY || data_out == 8'd0);
    end

    // P3 looks back one clock, so it needs a clocked block and a first cycle to look back to.
    logic seen = 1'b0;
    logic was_unlocked, was_in_reset;
    logic [7:0] was_count;
    always @(posedge clk) begin
        seen <= 1'b1;
        was_unlocked <= unlocked;
        was_in_reset <= !rst_n;
        was_count <= access_count;
        if (seen && !was_in_reset && !was_unlocked)
        p3_count_holds: assert (access_count == was_count);
    end
endmodule