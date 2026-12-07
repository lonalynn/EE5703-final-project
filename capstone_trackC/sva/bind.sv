// sva/bind.sv -- attach the checker inside secure_gate; .* connects ports by name.
bind secure_gate gate_checker #(.EXPECTED_KEY(EXPECTED_KEY)) u_checker (.*)