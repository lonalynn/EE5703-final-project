// sva/checker.sv -- P1, P2, P3 from SPEC.md, watched on every clock. The RTL is not edited.
module gate_checker #(
    parameter logic [31:0] EXPECTED_KEY = 32'hA5A5_1234
) (
    input logic clk, rst_n,
    input logic [31:0] key,
    input logic unlocked,
    input logic [7:0] data_out, access_count
);
    // P1, no backdoor: unlocked only with the expected key.
    a_p1: assert property (@(posedge clk) disable iff (!rst_n)
        unlocked |-> (key == EXPECTED_KEY));
    // P2, no leak: a wrong key never sees data.
    a_p2: assert property (@(posedge clk) disable iff (!rst_n)
        (key != EXPECTED_KEY) |-> (data_out == 8'd0));
    // P3, counter integrity: a locked cycle leaves the count alone.
    a_p3: assert property (@(posedge clk) disable iff (!rst_n)
        !unlocked |=> (access_count == $past(access_count)));
        
    // Every assert needs a cover: was its "if" part ever true?
    c_unlocked: cover property (@(posedge clk) rst_n && unlocked);
    c_wrong_key: cover property (@(posedge clk) rst_n && key != EXPECTED_KEY);
    c_locked: cover property (@(posedge clk) rst_n && !unlocked);
endmodule