# Submission and verification · 0.2-rc2

**Practice only.** No portal is open. Use the [experiment guide](../README.md) from the repository root. The runner logs queries itself; do not edit the records.

## What to send when entries open

One ZIP per method, produced by `archive = ExperimentRun(@MyAlgorithm);` or rebuilt with `archive = export_submission('MyAlgorithm');`. The lightweight results are intended to stay below 10 MB per method, not a guaranteed size for the complete package. Check the contents before sharing.

```text
MyAlgorithm.zip
  Algorithm/MyAlgorithm.m
  Algorithm/Helper.m            (if used)
  Description.pdf               (method, settings and dependencies)
  Submission/A01_R01.mat
  ...
  Submission/A12_R20.mat
```

Only files in the dedicated top level of `Entries/MyAlgorithm/` ending in .m and its optional practice Description.pdf are copied. Use ordinary MATLAB identifiers for file names. For this preview use flat helper files, no subpackages or private data. The ZIP checker accepts at most 1,000 files, 10 MB per member and 32 MB total uncompressed. No extra folders or result files. Keep your original code version, settings and LocalArchive until verification is complete. Do not include network weights, downloaded dependencies, data or the evaluator.

## What is recorded

Each MAT file contains only real numeric Level-4 matrices. Run `setup_evopinns; R = read_record(file);` to inspect one. Checkpoints occur at FE 100 and then every 15,000 FE, including 300,000. A batch crossing a boundary is split for accounting only. Elapsed times are sampled when the batch has returned.

| Matrix | Contents |
|---|---|
| Version, Algorithm | Version and MATLAB class name as bytes. |
| Info | Task, trial, seed, N, D, M, budget, actual FE, elapsed seconds, final HV. |
| Checkpoint | FE, seconds, cumulative HV, cumulative front size, distinct pairs in this interval, M cumulative minima, M interval means and M interval sample standard deviations. |
| Block, Chain | Ordered query-pair digest per interval and cumulative digest including deterministic statistics. Timing is excluded from replay comparisons. |
| Final | First matching evaluation index and M unscaled losses for each distinct returned nondominated point, up to 100 rows. |
| SolutionDigest, Seal | Pair identities and a consistency digest for the final result. No decision vectors. |

## Check a package

In a clean copy of the organizer code, run `report = CheckSubmission('MyAlgorithm.zip');`. This reads only bounded numeric records, without running the submitted algorithm. `score_submission` is an alias. A directory of 240 MAT records is also accepted. Missing or extra records stop scoring. Archive layout errors stop processing. Invalid numeric records score zero. Look at:

- `report.status` and `report.notes` (task × trial): PASS means structural checks only. REVIEW flags identical complete sets within a task, not automatic misconduct. INVALID identifies rejected records.
- `report.HV`, `report.meanHV`, `report.stdHV`, `report.score`: provisional scores computed from the final losses. A legitimate HV can be zero.
- `report.runtime` and `report.checkpoints`: inspect timing, interval statistics and cumulative HV. For ZIPs also check `report.hasSource` and `report.hasDescription`. Both should be true for a complete custom entry. Built-in practice examples need neither.

## Only if an organizer requests a run

For example, the participant exports the original final vectors for A6, trial 3, from their own trusted local archive:

```matlab
csv = export_audit('MyAlgorithm',6,3);
```

Send only that requested CSV. The organizer uses the corresponding original checkpoint record with the official evaluator in a separate, clean working directory:

```matlab
setup_evopinns;
[hv,reason] = check_run('A06_R03.csv',6,3,'A06_R03.mat');
```

This matches the submitted pair digests and independently reevaluates each returned vector. It does not establish how the solutions were obtained. Checkpoints are not trusted signatures. Organizers may review the source and replay runs independently to check the budget and run independence. Differences in timing or floating-point behavior require review, not automatic disqualification.
