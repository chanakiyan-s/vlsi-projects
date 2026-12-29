#!/usr/bin/env python3
"""Runs tb/cocotb/test_cocotb.py for three bus widths (pip install cocotb cocotbext-axi)."""
import pathlib
import sys
import tempfile

from cocotb_tools.runner import get_results, get_runner

root = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(root / "tb" / "cocotb"))
bad = 0
for width, burst in ((32, 16), (64, 16), (128, 32)):
    with tempfile.TemporaryDirectory() as tmp:
        r = get_runner("icarus")
        r.build(sources=[*sorted((root / "rtl").glob("*.v")), root / "tb/cocotb/dma_with_ids.v"], hdl_toplevel="dma_with_ids", build_dir=tmp,
                build_args=["-g2012"], parameters={"DATA_W": width, "MAX_BURST": burst}, timescale=("1ns", "1ps"))
        tests, failed = get_results(r.test(hdl_toplevel="dma_with_ids", test_module="test_cocotb", build_dir=tmp,
                                           extra_env={"COCOTB_LOG_LEVEL": "WARNING", "PYTHONWARNINGS": "ignore"}))
        bad += failed + (tests == 0)
print("COCOTB PASSED" if bad == 0 else "COCOTB FAILED")
sys.exit(bad != 0)
