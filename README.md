# EvoPINNs · CEC 2027 proposal

**Evolutionary Large-Scale Multi-Objective Optimization for PINN Training**

Can a search algorithm train a physics-informed neural network using only loss values? This MATLAB benchmark offers 12 fixed tasks with 901–45,901 real variables and two or three objectives.

**Practice preview 0.1 · Entries are closed.** The proposed competition is awaiting confirmation. The evaluation budget and hypervolume reference points are under calibration. Preview results do not count towards a competition ranking. Please wait for the final protocol before committing to full runs.

[Competition page](https://www.chenghehust.com/events/cec2027-evopinns/) · [Rules](Competition_Rules.md) · [Printable rules](Competition_Rules.pdf) · [CSV format](Submission/README.md) · [IEEE CEC 2027](https://ieeecec.org/2027)

## Start with a local check

Use Python 3.9+ (standard library) and MATLAB with the JVM and Statistics and Machine Learning Toolbox. Tested on Windows with MATLAB R2025b. The evaluator uses R2022a-format P-code. Compatibility with other releases has not been established.

Clone or unpack this repository in a writable folder. From that folder run

```sh
python install_dependencies.py
python install_dependencies.py --verify
matlab -singleCompThread
```

In a fresh MATLAB session, with this folder as the current directory, run

```matlab
setup_evopinns;
check_preview;
```

This opens all 12 tasks and checks the counters, scoring and CSV replay using three A11 evaluations. It does not launch an optimization run. If setup reports a path conflict, start a clean session without another PlatEMO installation on the path.

## Try one run

The following example spends the **full provisional 100,000 evaluations** on A3, run 1. Use it only when ready. A run can take hours on the larger tasks.

```matlab
[file,hv] = run_competition(@NSGAII,3,1);
[verifiedHV,status] = check_run(file,3,1);
```

Results go to `Results/NSGAII/A03_R01.csv`. Pick a fresh folder for a repeat. The fourth argument is an optional output folder. To implement another method, start with [ExampleSearch](Algorithms/ExampleSearch.m), a simple random search with a bounded archive. NSGA-II is installed from the pinned PlatEMO source. Each algorithm must use only `Problem.Evaluation(X)` for loss queries and keep the final population at 100 rows or fewer.

For a complete local rehearsal, use `report = score_submission(folder)` on one method's 240 CSVs. Inspect `report.status` alongside `report.HV`. Replay checks the objective values of each submitted decision vector. Budget compliance also requires the algorithm and a reproducible run record.

## Dependencies and provenance

- The installer retrieves [17 PlatEMO files](platform_files.json) from [BIMK/PlatEMO](https://github.com/BIMK/PlatEMO/tree/0bb596df2630007a39a74565dada1290f0be7116/PlatEMO) and verifies their SHA-256 digests. Please follow the [upstream terms and citation guidance](https://github.com/BIMK/PlatEMO).
- A9 uses the KdV data and a 50-stage IRK table. The installer reads only these [two pinned inputs](Problems/reference_data/kdv_irk50_manifest.json) from the [earlier public competition archive](https://github.com/ChengHust/IEEE-CEC-Large-scale-Competition/tree/593682b0c38185b82b2d0a088450badc66c9e0e8). See also [Raissi et al., PINNs](https://github.com/maziarraissi/PINNs). Do not substitute a different IRK table.
- For offline setup use `python install_dependencies.py --platemo "/path/to/PlatEMO" --archive "/path/to/PlatEMO(EvoPINN).zip"` with those exact versions. The PlatEMO directory must contain `Problems` and `Algorithms`. Verification never downloads files. The installer refuses to overwrite altered inputs.

## Attribution

When reporting results, identify the preview version, commit, budget and provisional reference inputs. Cite the platform if used.

Y. Tian, R. Cheng, X. Zhang and Y. Jin, “PlatEMO: A MATLAB Platform for Evolutionary Multi-Objective Optimization,” *IEEE Computational Intelligence Magazine*, vol. 12, no. 4, pp. 73–87, 2017.

This package is shared for local research and competition practice. The evaluator is distributed as MATLAB P-code. Third-party dependencies remain subject to their respective terms. No general open-source license is granted for the evaluator.
