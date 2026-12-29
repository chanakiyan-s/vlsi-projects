#!/usr/bin/env python3
"""Runs tb/cocotb/test_cocotb.py for both latency settings
(pip install cocotb cocotbext-ahb cocotbext-apb)."""
import pathlib
import sys
import tempfile

from cocotb_tools.runner import get_results, get_runner

root = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(root / "tb" / "cocotb"))
bad = 0
for ll in (0, 1):
    with tempfile.TemporaryDirectory() as tmp:
        r = get_runner("icarus")
        r.build(sources=[*sorted((root / "rtl").glob("*.v")), root / "tb/cocotb/bridge_cocotb_top.v"], hdl_toplevel="bridge_cocotb_top",
                build_dir=tmp, build_args=["-g2012"], parameters={"LOW_LATENCY": ll}, timescale=("1ns", "1ps"))
        tests, failed = get_results(r.test(hdl_toplevel="bridge_cocotb_top", test_module="test_cocotb", build_dir=tmp,
                                           extra_env={"LL": str(ll), "COCOTB_LOG_LEVEL": "WARNING", "PYTHONWARNINGS": "ignore"}))
        bad += failed + (tests == 0)
print("COCOTB PASSED" if bad == 0 else "COCOTB FAILED")
sys.exit(bad != 0)
