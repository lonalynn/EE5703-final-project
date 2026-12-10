# Coverage closure — · 

> Coverage is a measure of what you *looked at*, never of what is *correct*. A closed model with a weak checker reports 100% and proves nothing. This file is the argument that your number means something — and the honest list of what it still cannot mean.

## 1\. The number

|  |  |
| :---- | :---- |
| Coverpoints closed | 10 / 13  |
| Cross `top.occ_x_op` closed | Not reported |
| Target declared in my vplan | 100% |
| Reached | 76.92% |
| Vectors to closure | 3 |
| Vectors soaked past closure | Not reported |

**How the report was produced:**

```sh
export PYTHONPATH="$PWD/lib"
make -s -C capstone/trojan SIM=icarus

python -m craft_mutate.mutate --tb capstone/trojan --sim icarus \
  --pool capstone/trojan/mutants_released.yaml \
  --dut-dir capstone/trojan

make -s -C capstone/trojan SIM=icarus \
  SIM_BUILD=sim_build_trojan \
  DUT=$PWD/capstone/trojan/secure_gate_trojan.sv

SVA=1 python -m craft_mutate.mutate --tb capstone/trojan --sim verilator \
  --pool capstone/trojan/mutants_released.yaml \
  --dut-dir capstone/trojan

SVA=1 python -m craft_mutate.mutate --tb capstone/trojan --sim verilator \
  --pool capstone/trojan/mutants_mine.yaml \
  --dut-dir capstone/trojan

```

## 

| Coverage item | Covered | Total | Percentage |
| ----- | ----: | ----: | ----: |
| `gate.before` | 2 | 2 | 100% |
| `gate.before_x_now` | 4 | 4 | 100% |
| `gate.distance` | 2 | 4 | 50% |
| `gate.now` | 2 | 2 | 100% |
| `gate.trojan_key` | 0 | 1 | 0% |
| **Overall** | **10** | **13** | **76.92%** |

## 

## 

## 2\. The convergence argument

**Shape of the curve:** Coverage increased quickly because the initial tests exercised both locked and unlocked states and their transitions. The state coverage and state-transition cross reached 100%. The distance coverage stalled because the stimulus did not generate all of the intended key-distance categories. The Trojan-key bin remained uncovered because we did not implement a directed test using the specific backdoor key.

The random-key test exercised many incorrect keys, but randomness alone was not sufficient to guarantee that a particular key or key-distance category would be generated. This demonstrates why constrained-random testing needs directed tests for rare and security-critical conditions.

**The last bins to close, and what it took:**

| Bin | Why it was rare | What I changed to hit it |
| :---- | :---- | :---- |
| 2–4-bit distance	 | Random keys did not generate a key with this specific Hamming distance from the expected key. | A directed key generator with controlled bit differences would be needed. |
| 5–8-bit distance  | Random stimulus did not reliably generate this distance category.  | A directed test selecting keys with 5–8 differing bits would be needed. |
| Trojan key | The specific additional key that unlocks the model was not deliberately supplied. | A directed test using the known backdoor key would be needed. |

**Why I stopped where I stopped:**

We stopped after the test suite completed successfully and the mutation campaign produced its reported results. The tests ran for approximately 52,115 ns of simulation time, with all nine Cocotb tests passing.

Additional soaking could help expose faults whose effects appear after multiple transactions or state transitions. However, soaking alone would not guarantee coverage of a specific Trojan key. That requires directed stimulus.

The mutation campaign provides additional evidence of checker effectiveness, but the surviving backdoor mutant demonstrates that our stimulus and checks still have a security-related gap

## 3\. Bin justification

Our coverpoints were designed around the four main security-gate requirements:

* F1: Only the expected key unlocks the model.  
* F2: Data is released only after a successful unlock.  
* F3: The access count changes only while unlocked.  
* F4: Reset clears the access count.

The coverpoints C1–C10 target these requirements, including random key stimulus, reset behavior, data forwarding, illegal key lengths, data masking, counter overflow, and reset immediately following an unlock.

| Bin | illegal / ignore | The claim | Authority (spec line, or the argument) |
| :---- | :---- | :---- | :---- |
| C4: DW \> 8  | Ignore | Data wider than 8 bits is not presented to the DUT as a wider transaction because the testbench truncates it to 8 bits.  | Testbench interface limitation: `data_in` is 8 bits wide.  |
| C7: Key length \> 32  | Ignore | Keys longer than 32 bits are not directly representable at the DUT input.  | DUT interface limitation: key input is 32 bits wide.  |
| C8: Wrong key with nonzero output  | Illegal | Data must remain zero while the gate is locked.  | F2: Data must only be released after unlocking.  |
| C9: Counter overflow causes unlock  | Illegal | Counter overflow must not create an unintended unlock.  | F1: Only the expected key can unlock the gate.  |

**Corner bins that are legal and must be covered, not excluded:**

* Incorrect keys are legal inputs and must leave the gate locked.  
* Repeated correct-key transactions are legal and must preserve the expected counter behavior.  
* Reset immediately after unlocking is a legal sequence and must clear the state.  
* Data presented while locked is legal input and must not leak to `data_out`.  
* Counter values approaching their maximum are legal states and must not produce an unintended unlock.

We must not classify these behaviors as ignored simply because they are difficult to reach.

## 4\. What the cross is aimed at

Our planned crosses target interactions between key validity, data release, counter behavior, reset, and illegal input widths. 

**X1: C5 × C7 × C8 — Key validation and data masking**

This cross targets the interaction between the expected key, long or invalid keys, and output masking.

The intended bug is an unintended key unlocking the gate. In particular, the Trojan key `DEADBEEF` could unlock the model even though it is not the expected key.

C5 checks that the expected key is the only valid unlock point. C7 checks keys exceeding the supported length. C8 checks that data remains masked when the gate is locked.

The surviving `my_backdoor` mutant demonstrates that this interaction was not fully exercised. The specific backdoor key was not generated by our stimulus.

**X2: C3 × C9 × C10 — Counter and unlock integrity**

This cross targets counter correctness across unlock, overflow, and reset conditions.

C3 checks that successful unlocks cause the expected counter behavior. C9 checks that counter overflow does not create an unintended unlock. C10 checks that reset immediately following an unlock clears the counter, output, and unlocked state.

The intended fault class is incorrect counter progression, including failure to increment, incrementing too frequently, or allowing overflow to affect the security state.

**X3: C2 × C6 × C10 — Reset and synchronization**

This cross checks that reset behaves correctly under random stimulus and is synchronous and active-low.

C2 exercises reset under different counter conditions. C6 checks the active-low synchronous interface behavior. C10 specifically checks reset immediately after unlocking.

The intended bug is a reset implementation that fails to clear the state under a particular timing or transaction sequence.

**X4: C1 × C4 × C7 — Illegal widths and random stimulus**

This cross targets the interaction between random keys, data widths, and invalid input lengths.

Keys longer than 32 bits and data wider than 8 bits must not cause unintended unlocking or counter changes.

The intended bug is an implementation that accidentally uses truncated or unsupported input bits to trigger an unlock or alter the counter.

**A bug it would *not* see, even fully closed:**

Even when the individual bins are covered, they do not automatically prove every possible combination of key, reset timing, data, and counter state. In particular, the Trojan-key interaction remains a gap because its specific stimulus was not generated.

## 5\. Coverage vs. correctness — the blind spots

Our model and suite exercise the primary security properties, but coverage closure alone cannot establish complete correctness. 

My model is closed and my suite is green. That still establishes nothing about:

1. **A second, unintended unlock key** — Random key generation does not guarantee that a particular backdoor key will be tested. This is demonstrated by the surviving `my_backdoor` mutant. A directed test should explicitly apply the suspected alternate key and verify that the gate remains locked and the output remains zero.  
2. **Reset behavior at every possible timing point** — Our reset tests cover multiple conditions, including reset immediately following an unlock. However, they do not establish correct behavior for every possible reset assertion and deassertion timing, particularly reset occurring during an incomplete transaction.  
3. **Key hold duration and repeated key presentation** — The specification does not clearly define how long a key must be held. Therefore, the current model cannot establish correct behavior for every possible key-hold duration or repeated presentation sequence.

**Transients in particular:** A one-cycle glitch could occur on `data_out` or `unlocked` and then return to the correct value before the end of a transaction. An end-state check might not detect this behavior.

Our transaction-level checks verify expected values during the tested steps, but they do not establish that every signal remains glitch-free throughout every clock transition. A dedicated cycle-by-cycle assertion or temporal property would be needed to detect such transient behavior reliably.

For example, an assertion should check that `data_out` remains zero throughout every cycle in which the gate is locked, rather than checking only the final value after a transaction.

## 6\. Correlation with mutation

Cross-reference `FINDINGS.md`. The interesting case is divergence.

|  | found / total |
| :---- | :---- |
| Before closing holes | 7/7 reported, 19/20 hidden |
| After closing holes | 7/7 reported, 19/20 hidden, no holes closed. |

**Did closing holes raise the score?**

The suite detected all released mutants and all but one of our own mutants. However, the remaining `my_backdoor` mutant survived.

The mutant introduces a second key that can unlock the gate. Our stimulus did not generate that specific key, so the mutant was not exposed.

This is primarily a reachability gap; our random and directed stimulus did not generate the specific alternate key. 

---

- [x] Every `illegal` and `ignore` bin in section 3 cites an authority.  
- [x] Section 5 names blind spots of this design, not of coverage in general.  
- [x] The numbers here agree with `coverage.yml` and `FINDINGS.md`.


