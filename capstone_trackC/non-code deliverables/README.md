The one command that reproduces your run, the default seed, and the list of files you kept, changed, or replaced from this guide:

$ python -m craft_mutate.mutate --tb capstone/trojan --sim icarus --pool capstone/trojan/mutants_released.yaml --dut-dir capstone/trojan (cd capstone/trojan && python probe.py)

Default seed:
0xCOFFEE0

Files kept:
Test_smoke.py
Gate.sby
Gate_props.sv
sva/*.sv

Files changed:
MAKEFILE
Stimulus.py
Test_smoke.py (changes were merged with test_final.py, original script kept)
