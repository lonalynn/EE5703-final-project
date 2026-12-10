# Strategies: <Track C: Secure_Gate >, <Project Group 11>

## Strategy 1: Formal Proof
**What it is, and why here.** Formal Verification is a method that uses mathematical logic and proof techniques to show that the hardware behaves as intended. The plan rows that called for it are security properties P1, P2, and P3 from the SPEC with proper formal checks.

**What we did.** We used SymbiYosys (sby) to run formal checks of the DUT. Two files are formal/gate_props.sv, formal/gate.sby. 
`formal/gate_props.sv` wraps one copy of `secure_gate` without editing it and states P1, P2 and P3 as assertions. `formal/gate.sby` runs the same three rules on three variants:
- `clean` (`secure_gate_clean.sv`): proof by k-induction, depth 10, expected to pass.
- `trojan` (`secure_gate_trojan.sv`): bounded model check, expected to fail.
- `mine` (`my_backdoor.sv`): our own backdoor on key `0xC0FF_EE00`, expected to fail.

**What it showed.** All three rules are proved on the clean variant for every input and every cycle. On the trojan, P1 and P2 both fail at step 0, the first cycle, and the counterexample trace contains the magic key. Our own backdoor fails in the same way.
From `formal/gate_clean/logfile.txt`:
```text
SBY 16:37:51 [gate_clean] engine_0.induction: ##   0:00:00  Temporal induction successful.
SBY 16:37:51 [gate_clean] summary: engine_0 (smtbmc --keep-going z3) returned pass for basecase
SBY 16:37:51 [gate_clean] summary: engine_0 (smtbmc --keep-going z3) returned pass for induction
SBY 16:37:51 [gate_clean] summary: successful proof by k-induction.
SBY 16:37:51 [gate_clean] DONE (PASS, rc=0)
```


From `formal/gate_trojan/logfile.txt`:
```text
SBY 16:37:51 [gate_trojan] engine_0: ##   0:00:00  BMC failed!
SBY 16:37:51 [gate_trojan] engine_0: ##   0:00:00  Assert failed in gate_props: p1_no_backdoor
SBY 16:37:51 [gate_trojan] engine_0: ##   0:00:00  Assert failed in gate_props: p2_no_leak
SBY 16:37:51 [gate_trojan] summary:   failed assertion gate_props.p1_no_backdoor at gate_props.sv:15.9-15.66
SBY 16:37:51 [gate_trojan] summary:   failed assertion gate_props.p2_no_leak at gate_props.sv:16.9-16.69
SBY 16:37:51 [gate_trojan] DONE (FAIL, rc=0)


**What it cannot show.** 
- **Reset:** P3 skips any cycle that follows reset (`!was_in_reset`), so a counter that does not clear on reset passes. That is the `reset_does_not_clear_count` mutant.
- **Correct key:** P2 only covers wrong keys. A gate that outputs the wrong data on the correct key, or never unlocks at all will pass.
- **Counter steps:** P3 only checks that the count holds on locked cycles. A counter that skips or adds 2 on an unlocked cycle passes. 

## Strategy 2: <Assertions (SVA)>

**What it is, and why here.** The SVA checker binds the same three security rules into the simulated design, so they are checked on every clock of every test and every mutant run, not only at the points where a test reads outputs. It's located in plan rows P1, P2 and P3, as well as the "Asserted" rows F2 and F4 in `template/vplan.md`.

**What we did.**
- `sva/checker.sv` holds `a_p1`, `a_p2` and `a_p3`, plus a cover for each "if" part (`c_unlocked`, `c_wrong_key`, `c_locked`), so a pass is not vacuous.
- `sva/bind.sv` attaches the checker inside `secure_gate` without editing the RTL.
- `sva/Makefile` adds both files and switches to Verilator with `--assert --coverage-user` when `SVA=1`.

We changed the Makefile so the assertions also run during the mutation harness, on both `mutants_released.yaml` and our own `mutants_mine.yaml` (6 bugs we wrote). When we pointed the suite at the trojan with `MAGIC_KEY` set to `0xDEADBEEF`, the assertions failed on the magic key. To get a clean run of every other test, we briefly changed the test's magic key to `0xDEADBEEC`, then restored it (commits `9049b9d`, `2fb5b05`).

**What it showed.** On our own pool, `mutants_mine.yaml`, the suite with SVA found 5 of 6 bugs (83%). The survivor was mutant 3, `reset_does_not_clear_count`.
```text
[baseline] running clean secure_gate_clean.sv through trojan ...
  clean RTL: 9 tests passed.

  [found  ] key_zero_opens       (test-failed)  -- F1: a second key, all zeros, also unlocks
  [SURVIVED] my_backdoor          (passed)  -- F1: a second key of our own choosing also unlocks (the SPEC.md trojan, with a new key)
  [found  ] reset_does_not_clear_count (test-failed)  -- F3: reset does not clear access_count, the previous count is retained
  [found  ] data_not_passed_when_unlocked (test-failed)  -- F2: data_out does not match data_in when the correct key unlocks the gate
  [found  ] count_clears_when_locked (test-failed)  -- F3: access_count resets to zero instead of retaining its previous value while the gate is locked
  [found  ] key_compare_high16   (test-failed)  -- F1: key comparison ignores the lower 16 bits, allowing incorrect keys to unlock

==== found/total = 5/6  =  83.3%  (threshold 90%) ====
surviving mutants: my_backdoor
```

**What it cannot show.** Every assertion has `disable iff (!rst_n)`, so it says nothing about what happens during reset, which is how `reset_does_not_clear_count` survived. The assertions only check the cycles a test actually drives. They catch the trojan only if some test applies `0xDEADBEEF`. A backdoor on a key no test sends, such as `0xC0FFEE00`, would pass every assertion in simulation.

## What each one found that the other could not
	
Formal proved P1, P2 and P3 for all 2^32 keys on the clean gate. It also found both backdoors, `0xDEADBEEF` and our own `0xC0FFEE00`, at step 0 without being told either key. 

SVA ran inside the mutation harness on every test and every mutant. Together with the cocotb tests, that run found 5 of 6 of our own bugs, including one no security rule covers: `data_not_passed_when_unlocked`.

Neither one caught `reset_does_not_clear_count`, because both turn the counter rule off around reset. That gap is why we also kept the directed `test_reset_count` test.

