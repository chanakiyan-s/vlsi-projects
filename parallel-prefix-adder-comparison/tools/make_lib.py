#!/usr/bin/env python3
"""Writes a small standard-cell library with textbook logical-effort numbers.

It is NOT a real process: no slopes, no wires, one corner. It is fair for comparing circuits,
because fan-out costs time and bigger gates cost area, and everybody can check the numbers.
Units: time tau (5 tau = one FO4 inverter), load = input of the smallest inverter, area =
transistor width (smallest inverter = 3).
Usage: python3 tools/make_lib.py > textbook.lib
"""
#  name     function                 load of each pin          parasitic  width
GATES = [
    ("INV",   "!A",                  dict(A=1),                     1,      3),
    ("BUF",   "A",                   dict(A=1),                     3,      12),
    ("NAND2", "!(A*B)",              dict(A=4/3, B=4/3),            2,      8),
    ("NOR2",  "!(A+B)",              dict(A=5/3, B=5/3),            2,      10),
    ("AOI21", "!((A*B)+C)",          dict(A=2, B=2, C=5/3),         7/3,    17),
    ("OAI21", "!((A+B)*C)",          dict(A=2, B=2, C=4/3),         7/3,    16),
    ("XOR2",  "(A*!B)+(!A*B)",       dict(A=4, B=4),                4,      30),
    ("XNOR2", "(A*B)+(!A*!B)",       dict(A=4, B=4),                4,      30),
]
SIZES = {"INV": [1, 2, 4, 8, 16, 32], "BUF": [2, 4, 8, 16, 32]}
NEG = {"INV", "NAND2", "NOR2", "AOI21", "OAI21"}
CAPS = [0, 1000]

print("""library (textbook) {
  delay_model : table_lookup;
  time_unit : "1ps"; voltage_unit : "1V"; current_unit : "1mA"; pulling_resistance_unit : "1kohm";
  leakage_power_unit : "1nW"; capacitive_load_unit (1, ff);
  nom_process : 1; nom_voltage : 1; nom_temperature : 25;
  input_threshold_pct_rise : 50; input_threshold_pct_fall : 50;
  output_threshold_pct_rise : 50; output_threshold_pct_fall : 50;
  slew_lower_threshold_pct_rise : 20; slew_lower_threshold_pct_fall : 20;
  slew_upper_threshold_pct_rise : 80; slew_upper_threshold_pct_fall : 80;
  lu_table_template (t) { variable_1 : input_net_transition; variable_2 : total_output_net_capacitance;
    index_1 ("0, 1000"); index_2 ("0, 1000"); }""")
for name, fn, pins, par, width in GATES:
    for s in SIZES.get(name, [1, 2, 4, 8]):
        # a buffer is an inverter of size s/3 or so and one of size s
        row = ", ".join(f"{par + c / s:.4f}" for c in CAPS)
        flat = '"1, 1", "1, 1"'
        print(f"  cell ({name}_X{s}) {{ area : {width * s};")
        for p, load in pins.items():
            print(f"    pin ({p}) {{ direction : input; capacitance : {load * s:.4f}; }}")
        print(f'    pin (Y) {{ direction : output; function : "{fn}"; max_capacitance : 1000;')
        for p in pins:
            sense = "negative_unate" if name in NEG else "positive_unate" if name == "BUF" else "non_unate"
            print(f'      timing () {{ related_pin : "{p}"; timing_sense : {sense};')
            for t in ("cell_rise", "cell_fall"):
                print(f'        {t} (t) {{ index_1 ("0, 1000"); index_2 ("0, 1000"); values ("{row}", "{row}"); }}')
            for t in ("rise_transition", "fall_transition"):
                print(f'        {t} (t) {{ index_1 ("0, 1000"); index_2 ("0, 1000"); values ({flat}); }}')
            print("      }")
        print("    }\n  }")
print("}")
