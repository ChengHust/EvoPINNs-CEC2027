# EvoPINNs 2027 · Practice rules 0.1

**Proposed IEEE CEC 2027 competition. Practice only. Entries are closed.**

[Printable PDF](Competition_Rules.pdf) · [Submission format](Submission/README.md) · [Machine-readable settings](protocol.json)

## Search interface

Minimize the two or three losses returned by each fixed multilayer perceptron. Use only Problem.Evaluation(X). Each row is a real decision vector in [-1, 1]. Leave the networks, sampling points, data and evaluator unchanged. Analytical gradients and automatic differentiation are excluded. Count every queried row, including repeats and any probes.

## Budget and independence

Run each method independently 20 times per task. The preview uses N = 100 and exactly 100,000 evaluations per run, including initialization. Trim the last batch to the remaining budget. Use the same seeds across methods. For task i and run j, use MATLAB twister with seed 20270000 + 100i + j, starting both indices at 1. Do not transfer information between runs.

## Compute and timing

Use one MATLAB compute thread per process and up to four concurrent independent runs. The planning target is 5-7 days per method on a four-worker workstation. The provisional budget is being calibrated. Hardware and implementation affect elapsed time.

## Output and verification

Return 1-100 previously evaluated decision and objective pairs per run. Save one numeric CSV without headers per run. Include the task, run, seed, FE count, decision vector and objective vector in that order. Keep source, settings and run logs for reproducibility. P-code and run checks assist validation. Organizers may rerun methods to audit budget use.

## Score out of 100

Replay every submitted row. The absolute tolerance per objective is 1e-12 + 1e-11 times the absolute recomputed value. Use only verified losses. Remove dominated rows and duplicates. Divide each objective by 1.1 times its corresponding reference input in the task table. Compute hypervolume (HV) against the all-ones point. Rows reaching or exceeding 1 on any axis add no volume.

## Aggregation and exceptions

Average HV over all 20 runs for each task. Multiply the unweighted mean of the 12 task means by 100. Higher is better. Invalid or empty files score zero. Missing or extra CSV files halt scoring until the folder is complete. A setup failure stops verification.

## Task table

| Task | Problem | D | M | Loss order | Reference inputs |
|:---|:---|---:|---:|:---|:---|
| A1 | Poisson equation, 1D | 5,251 | 2 | pde, bc | 50, 4 |
| A2 | Multiscale Poisson equation, 1D | 20,901 | 2 | pde, bc | 3200000.0, 2.6 |
| A3 | Heat equation, 1D | 921 | 3 | pde, bc, ic | 7.5, 1, 0.65 |
| A4 | Burgers equation, 1D | 921 | 3 | pde, bc, ic | 4.1, 0.8, 0.65 |
| A5 | Allen–Cahn equation, 1D | 921 | 3 | pde, bc, ic | 125, 1.05, 0.85 |
| A6 | Wave equation, 1D | 21,201 | 3 | pde, bc, ic | 120000000.0, 0.5, 0.6 |
| A7 | Helmholtz equation, 2D | 45,901 | 2 | pde, bc | 6300, 0.016 |
| A8 | Nonlinear Schrödinger equation, 1D | 30,802 | 3 | ic, periodic_bc, pde | 0.45, 0.18, 17 |
| A9 | Discrete-time KdV equation, 1D | 10,300 | 2 | data_t0, data_t1 | 0.5, 0.51 |
| A10 | Kovasznay flow, 2D | 7,953 | 3 | momentum, continuity, boundary_data | 2, 0.6, 1.2 |
| A11 | Euler–Bernoulli beam, 1D | 901 | 3 | pde, clamped_bc, free_bc | 1.1, 65, 0.25 |
| A12 | Linear elasticity, 2D | 5,245 | 2 | equilibrium, constitutive | 1050, 16 |

M is the number of losses. The D columns of a decision vector are real-valued.

PDE denotes the equation residual, BC a boundary condition and IC an initial condition. A9 uses observations at two time levels. A10 uses momentum, continuity and boundary data. A12 uses equilibrium and constitutive losses.

Reference inputs are provisional. Multiply by 1.1 once. For example, A1 uses (55, 4.4) in raw objective units. Check protocol.json for the exact objective order before comparing methods.
