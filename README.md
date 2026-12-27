# EvoPINNs · IEEE CEC 2027 Competition

**Evolutionary Large-Scale Multi-Objective Optimization for PINN Training**

Can an optimizer train a physics-informed neural network using loss values alone? This practice release provides 12 MATLAB tasks with 901 to 45,901 variables and two or three objectives.

**Accepted for IEEE CEC 2027 · Practice preview 0.2-rc2 · Entries are not open.** The budget is now 300,000 evaluations per run, A6 uses (120000000, 0.5, 0.75), and checkpoint MAT records replace routine CSV uploads. Use a fresh directory. Do not mix versions or submit preview results as official entries.

[Competition page](https://www.chenghehust.com/events/cec2027-evopinns/) · [Rules](Competition_Rules.md) · [PDF](Competition_Rules.pdf) · [Submission and verification](Submission/README.md)

## 1. Install once and check

Unpack the repository in a writable directory. Use Python 3.9+ (standard library) and MATLAB with the JVM and Statistics and Machine Learning Toolbox. The reference environment is Windows with MATLAB R2025b. The evaluator uses R2022a-format P-code. Open a terminal in the repository root:

```sh
python install_dependencies.py
python install_dependencies.py --verify
matlab -singleCompThread
```

In MATLAB, keep the repository root as the working directory:

```matlab
setup_evopinns;
check_checkpoints;   % Synthetic data only
```

Optional: `check_preview` performs three real A11 evaluations to check the original evaluator and audit CSV replay. Neither check launches a competition run.

## 2. Run one task or your full method

One **full-budget** example (A3, run 1). This is not a quick check:

```matlab
[file,hv] = run_competition(@NSGAII,3,1);
```

For a custom method, place your standard PlatEMO class in `Entries/MyAlgorithm/MyAlgorithm.m` with its helper .m files in that same folder. Use a dedicated folder: all its top-level .m files go in the ZIP. Include a short `Description.pdf` there describing the method, parameter settings and dependencies. A practice ZIP can be checked without the PDF. Do not include private files or external data.

- Follow [ExampleSearch](Algorithms/ExampleSearch.m). Use Problem.Initialization and Problem.Evaluation, and call Algorithm.NotTerminated as in PlatEMO. Trim the last batch to `Problem.maxFE - Problem.FE`. Return 1–100 previously evaluated pairs. No custom logger or exporter is needed.
- For one custom run, use `addpath('Entries/MyAlgorithm'); run_competition(@MyAlgorithm,3,1);`.
- To run **all 12 tasks × 20 trials = 72 million evaluations** and package the results, use the command below. It runs serially. Do not start a second copy on the same files.

```matlab
archive = ExperimentRun(@MyAlgorithm);
report = CheckSubmission(archive);
disp(report.status)
```

The runner fixes N=100 and the trial seed. It records the first 100 queries and every 15,000 queries through 300,000. Repeat the same command after an interruption: completed records with local archives are checked and skipped; unfinished runs restart at FE 0. These are audit checkpoints, not solver snapshots. Never mix source revisions or settings. Move the old method folder under Results out of the way before changing a method.

## 3. Prepare the submission

| Path under Results/MyAlgorithm | Purpose |
|---|---|
| `MyAlgorithm.zip` | One package to submit when entries open: algorithm source, description if supplied, and 240 compact records. |
| `Submission/` | Automatically generated numeric MAT files, one per run. |
| `LocalArchive/` | Keep private for audits. Contains full-precision final decision vectors and local progress. |
| `Audit/` | Created only on request. Not part of the ZIP. |

Rebuild the package without training using `archive = export_submission('MyAlgorithm');`. An example method provided by the platform produces a practice-only results ZIP. Never submit the entire Results folder. See [format and audit instructions](Submission/README.md) for checking a ZIP and answering a replay request.

**No official uploads yet.** The [competition page](https://www.chenghehust.com/events/cec2027-evopinns/#submission) will announce the final rules and submission channel. The checkpoint review is preliminary; organizers may independently verify the original solutions and rerun the method.

## Dependencies and provenance

- The installer retrieves [17 PlatEMO files](platform_files.json) from [BIMK/PlatEMO](https://github.com/BIMK/PlatEMO/tree/0bb596df2630007a39a74565dada1290f0be7116/PlatEMO) and verifies their SHA-256 digests. Please follow the [upstream terms and citation guidance](https://github.com/BIMK/PlatEMO).
- A9 uses the KdV data and a 50-stage IRK table. The installer reads only these [two pinned inputs](Problems/reference_data/kdv_irk50_manifest.json) from the [earlier public competition archive](https://github.com/ChengHust/IEEE-CEC-Large-scale-Competition/tree/593682b0c38185b82b2d0a088450badc66c9e0e8). See also [Raissi et al., PINNs](https://github.com/maziarraissi/PINNs). Do not substitute a different IRK table.
- For offline setup use `python install_dependencies.py --platemo "/path/to/PlatEMO" --archive "/path/to/PlatEMO(EvoPINN).zip"` with those exact versions. The PlatEMO directory must contain `Problems` and `Algorithms`. Verification never downloads files. The installer refuses to overwrite altered inputs.

## Attribution

When reporting results, identify the preview version, commit, budget and provisional reference inputs. Cite the platform if used.

Y. Tian, R. Cheng, X. Zhang and Y. Jin, “PlatEMO: A MATLAB Platform for Evolutionary Multi-Objective Optimization,” *IEEE Computational Intelligence Magazine*, vol. 12, no. 4, pp. 73–87, 2017.

This package is shared for local research and competition practice. The evaluator is distributed as MATLAB P-code. Third-party dependencies remain subject to their respective terms. No general open-source license is granted for the evaluator.
