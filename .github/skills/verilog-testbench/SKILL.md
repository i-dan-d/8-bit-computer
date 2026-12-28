---
name: verilog-testbench
description: Create, compile, simulate, log, and document self-checking Verilog testbenches for the project's IC models with ModelSim. Use when adding or updating a module testbench.
---

# Verilog module testbench workflow

## Before editing

1. Read the module's test plan, its Verilog model, and an existing related testbench such as `Verilog/tb/tb_sn74ls00.v` or `Verilog/tb/tb_sn74ls04.v`.
2. Map each test-plan ID to stimulus, expected results, and check counts. Confirm port names and pin mapping against the model.
3. Build an independent expected-value function from the functional table; do not copy the model's gate expression as the sole oracle.
4. Preserve unrelated worktree changes and existing test-plan content.
5. Treat the approved test plan as the acceptance source of truth. Do not weaken, skip, reinterpret, or change planned stimulus, expected values, timing, or test IDs to obtain PASS.

## Testbench requirements

1. Save as `Verilog/tb/tb_<module>.v`, using the repository's Verilog-2001 style, `` `timescale 1ns/1ps ``, and `` `default_nettype none `` / `` `default_nettype wire ``.
2. Implement every test-plan ID with self-checking tasks. Check all independent gates, exhaustively enumerate small combinational input spaces, and test `x`/`z` using case-inequality (`!==`).
3. For timing models, instantiate a zero-delay DUT and a parameterized DUT. Verify output before and after the specified propagation delay with a small epsilon, and exercise narrow-pulse filtering when required by the plan.
4. Count checks and errors, print per-ID PASS/FAIL and a final PASS/FAIL summary, report exhaustive vectors passed, and include a watchdog.
5. Write per-run test results to `Verilog/sim/logs/`. Use separate typical and maximum timing logs; verify the log contains the final result. Keep generated `*.log` files out of commits.

## Compile and simulate

Run from the `Verilog` project directory:

```text
vlog libmodules/<module>.v tb/tb_<module>.v
vsim -c work.tb_<module> -do "run -all; quit -f"
```

Run again with ModelSim parameter overrides for maximum datasheet delays when applicable, for example:

```text
vsim -c work.tb_<module> -GTPLH=<max-rise-ns> -GTPHL=<max-fall-ns> -do "run -all; quit -f"
```

The compile must report zero errors and warnings. Both timing profiles must report every planned test ID passing, zero errors, and a final PASS line. Confirm the expected log files were created and contain the summary.

If a test fails, stop and report the failing test ID, observed result, and log location. Compare the failure against the corresponding test-plan requirement before proposing any change. Never alter the testbench or plan just to make the result PASS; get the user's approval before changing an ambiguous or incorrect plan requirement.

## Finish and handoff

1. Update the test plan with the actual simulation state, date, test results, log paths, and the testbench commit hash. Mark only requirements actually verified.
2. Run `git diff --check`. Stage only the testbench, required log-ignore configuration, and the related test-plan update. Do not include unrelated simulator outputs or user changes.
3. Commit locally and report the commit hash and validation results. **Do not push until the user has reviewed and approved the changes.**
