# EvoPINNs 2027 · Practice rules 0.2-rc2

**Accepted for IEEE CEC 2027. Practice only. Entries are not yet open.**

[Printable PDF](Competition_Rules.pdf) · [Submission format](Submission/README.md) · [Machine-readable settings](protocol.json)

## Run a method in MATLAB

Start MATLAB with -singleCompThread after installing and verifying the pinned dependencies. Put a standard PlatEMO class and its .m helpers in Entries/MyAlgorithm/. Use ExperimentRun(@MyAlgorithm) from the repository root to run all tasks and create one ZIP. The runner records checkpoints automatically.

## Queries and independence

Only Problem.Evaluation(X) may supply losses. Use rows in [-1, 1]. Leave the evaluator, data, sampling points and networks unchanged. Estimates from charged queries are allowed. No analytical or automatic derivatives of the benchmark, pretrained solutions or information from other runs.

## Budget and seeds

Use N = 100 and 20 independent runs on each of 12 tasks. Spend exactly 300,000 evaluations per run, including initialization, repeats and probes. Trim the final batch. Use MATLAB twister seed 20270000 + 100i + j for task i and run j, both starting at 1. Use at most four independent single-thread processes.

## Checkpoints and return set

Record FE 100 and every 15,000 FE through 300,000. A restarted batch skips completed runs; unfinished runs restart from zero. Return 1-100 evaluated pairs. Only the final nondominated set counts for ranking, not the cumulative checkpoint hypervolume.

## What to submit

Package 240 compact numeric MAT records, MATLAB source and Description.pdf in one ZIP per method. Run CheckSubmission on the ZIP. Keep LocalArchive private for audit. Organizers may request original vectors and independently replay methods. Checkpoints alone do not prove compliance.

## Scoring and verification

Divide losses by 1.1 times the reference inputs in the task table. Compute HV against the all-ones point. Average over 20 runs, then average the 12 task means and multiply by 100. Invalid records score zero. Missing or extra records stop scoring. Scores are provisional. Replay tolerance per loss is 1e-12 + 1e-11 times the absolute recomputed value.

## Task table

| Task | Problem | D | M | Loss order | Reference inputs |
|:---|:---|---:|---:|:---|:---|
| A1 | Poisson equation, 1D | 5,251 | 2 | pde, bc | 50, 4 |
| A2 | Multiscale Poisson equation, 1D | 20,901 | 2 | pde, bc | 3200000.0, 2.6 |
| A3 | Heat equation, 1D | 921 | 3 | pde, bc, ic | 7.5, 1, 0.65 |
| A4 | Burgers equation, 1D | 921 | 3 | pde, bc, ic | 4.1, 0.8, 0.65 |
| A5 | Allen–Cahn equation, 1D | 921 | 3 | pde, bc, ic | 125, 1.05, 0.85 |
| A6 | Wave equation, 1D | 21,201 | 3 | pde, bc, ic | 120000000.0, 0.5, 0.75 |
| A7 | Helmholtz equation, 2D | 45,901 | 2 | pde, bc | 6300, 0.016 |
| A8 | Nonlinear Schrödinger equation, 1D | 30,802 | 3 | ic, periodic_bc, pde | 0.45, 0.18, 17 |
| A9 | Discrete-time KdV equation, 1D | 10,300 | 2 | data_t0, data_t1 | 0.5, 0.51 |
| A10 | Kovasznay flow, 2D | 7,953 | 3 | momentum, continuity, boundary_data | 2, 0.6, 1.2 |
| A11 | Euler–Bernoulli beam, 1D | 901 | 3 | pde, clamped_bc, free_bc | 1.1, 65, 0.25 |
| A12 | Linear elasticity, 2D | 5,245 | 2 | equilibrium, constitutive | 1050, 16 |

M is the number of losses. The D columns of a decision vector are real-valued.

PDE denotes the equation residual, BC a boundary condition and IC an initial condition. A9 uses observations at two time levels. A10 uses momentum, continuity and boundary data. A12 uses equilibrium and constitutive losses.

Reference inputs are provisional. Multiply by 1.1 once. For example, A1 uses (55, 4.4) in raw objective units. Check protocol.json for the exact objective order before comparing methods.
