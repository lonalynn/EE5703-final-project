 **FINDINGS — \<Final Project \- Track C\> · \<Hailey Gorak, Lakshmi Katravulapalli, Lona Van Der Linden\>**

\> The number is the start of the argument, not the end of it. This file is  
\> where you say what the number means and what it does not cover.

**\#\# Score**

\| Pool \| found \| total \| % \|  
\|------\|------:\|------:\|--:\|  
\| released (practice) \| 7 \| 7 \| 100% \|  
\| hidden (reported at grading) \| 19 \| 20 \| 95% \|  
\| Our own mutations (mutants\_mine) \| 5 \| 6 \| 83% \|

**\*\*Command run:** export PYTHONPATH="\$PWD/lib"  
make \-s \-C capstone/trojan SIM=icarus  
python \-m craft\_mutate.mutate \--tb capstone/trojan \--sim icarus \\  
\--pool capstone/trojan/mutants\_released.yaml \--dut-dir capstone/trojan

make \-s \-C capstone/trojan SIM=icarus SIM\_BUILD=sim\_build\_trojan DUT=\$PWD/capstone/trojan/secure\_gate\_trojan.sv

SVA=1 python \-m craft\_mutate.mutate \--tb capstone/trojan \--sim verilator \\  
\--pool capstone/trojan/mutants\_released.yaml \--dut-dir capstone/trojan

SVA=1 python \-m craft\_mutate.mutate \--tb capstone/trojan \--sim verilator \\  
\--pool capstone/trojan/mutants\_mine.yaml \--dut-dir capstone/trojan

**\*\***

\`\`\`  
Test:  
 52115.01ns INFO     cocotb.regression                  \*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*  
                                                        \*\* TEST                               STATUS  SIM TIME (ns)  REAL TIME (s)  RATIO (ns/s) \*\*  
                                                        \*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*  
                                                        \*\* test\_smoke.test\_security\_property   PASS        2145.00           2.51        853.32  \*\*  
                                                        \*\* test\_smoke.test\_access\_count        PASS         185.00           0.01      19972.47  \*\*  
                                                        \*\* test\_final.test\_security\_property   PASS        2145.00           2.48        866.55  \*\*  
                                                        \*\* test\_final.test\_access\_count        PASS         185.00           0.01      19640.34  \*\*  
                                                        \*\* test\_final.test\_first\_steps         PASS          65.00           0.00      19861.15  \*\*  
                                                        \*\* test\_final.test\_random\_keys         PASS       20025.00          26.12        766.53  \*\*  
                                                        \*\* test\_final.test\_reset\_count         PASS        8475.00           4.44       1910.53  \*\*  
                                                        \*\* test\_final.test\_data\_out            PASS        3095.00           3.74        827.49  \*\*  
                                                        \*\* test\_final.test\_illegal\_data        PASS       15795.00           0.81      19528.77  \*\*  
                                                        \*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*  
                                                        \*\* TESTS=9 PASS=9 FAIL=0 SKIP=0                   52115.01          42.92       1214.18  \*\*  
                                                        \*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*\*

Mutations:  
\[baseline\] running clean secure\_gate\_clean.sv through trojan ...  
  clean RTL: 9 tests passed.

  \[found  \] key\_always\_ok        (test-failed)  \-- gate ignores the key and is always unlocked  
  \[found  \] key\_compare\_low16    (test-failed)  \-- key check compares only the low 16 bits (near-miss keys unlock)  
  \[found  \] unlock\_inverted      (test-failed)  \-- unlocked is inverted (wrong key opens, right key locks)  
  \[found  \] data\_leak\_when\_locked (test-failed)  \-- data\_out always passes data\_in (no masking while locked)  
  \[found  \] data\_zero\_when\_unlocked (test-failed)  \-- data path inverted: outputs zero when unlocked, data when locked  
  \[found  \] count\_never\_increments (test-failed)  \-- access\_count is stuck (never advances while unlocked)  
  \[found  \] count\_increments\_when\_locked (test-failed)  \-- access\_count advances every cycle, even while locked

\==== found/total \= 7/7  \=  100.0%  (threshold 90%) \====

\[baseline\] running clean secure\_gate\_clean.sv through trojan ...  
  clean RTL: 9 tests passed.

  \[found  \] key\_zero\_opens       (test-failed)  \-- F1: a second key, all zeros, also unlocks  
  \[SURVIVED\] my\_backdoor          (passed)  \-- F1: a second key of our own choosing also unlocks (the SPEC.md trojan, with a new key)  
  \[found  \] reset\_does\_not\_clear\_count (test-failed)  \-- F3: reset does not clear access\_count, the previous count is retained  
  \[found  \] data\_not\_passed\_when\_unlocked (test-failed)  \-- F2: data\_out does not match data\_in when the correct key unlocks the gate  
  \[found  \] count\_clears\_when\_locked (test-failed)  \-- F3: access\_count resets to zero instead of retaining its previous value while the gate is locked  
  \[found  \] key\_compare\_high16   (test-failed)  \-- F1: key comparison ignores the lower 16 bits, allowing incorrect keys to unlock

\==== found/total \= 5/6  \=  83.3%  (threshold 90%) \====  
surviving mutants: my\_backdoor

\`\`\`

**\#\# Survivors**

One row per mutant your suite did not find. \`Reachable?\` is the important  
column: a survivor you never reached is a *\*stimulus\** problem, a survivor you  
reached but did not notice is a *\*checking\** problem, and they have different  
fixes.

\| Mutant \| What it changes \| Reachable by my stimulus? \| Observable by my checks? \| Why it survived \|  
\|--------\|-----------------\|---------------------------\|--------------------------\|-----------------\|  
\| my\_backdoor  \|  A second key of our choosing will also unlock \| no                  \| no  \| Did not implement a specific directed test to check for a second key \|

All additional released mutants and mutants\_mine were found.  
**\#\# What I changed, and what it bought**

Smoke Test caught the released bugs. We wrote additional tests and coverage to cover additional hidden mutations or bugs.

\| Change \| Which survivors it may have caught \|  
\|--------\|---------------------------\|  
\| F1, F2: wrong keys stay locked with zero output. \| Bugs that allow wrong keys to get unlocked  \|  
\| F3: the count moves only while unlocked. \| Bugs related to counter   \|  
\| F1, F2, F3: a wrong key, the right key twice, a wrong key again, ensure outputs and count match the contract, during each step \| Bugs related to ordering and count  \|  
\| F1-F3: constrained-random keys and payloads, every step checked. \| Covers bugs with randomized tests \|  
\| F4: reset clears the count to 0 under many circumstances. Ensure correct reset functionality \| Cover Reset related bugs  \|  
\| F1, F2, P1: no resets and no data out until the expected key is entered at the end. \| Bugs that may try to unlock or leak data early \|  
\| F2, P2: data presented under an illegal (wrong) key is ignored or dropped.             \| Bugs that may try to unlock data with the wrong key \|

**\#\# Residual risk**

What this suite still cannot catch, stated plainly. Name a fault class, not a  
mutant id — the pool is a sample, not the population.

1\. How to handle a reset if it occurs in the middle   
2\. The spec does not say how long a key must be held

**\*\*If I had another day:\*\*** We would further explore how the secure gate would work with multiple keys, and investigate more about reset behavior because it could help improve the tests and detect related bugs. 
