# Submission format · preview

Submissions are closed. There is no upload endpoint in this version.

Store each method in its own directory. Each run returns **one headerless numeric CSV**, named `A01_R01.csv` through `A12_R20.csv`. Each row has the following ordered fields

```text
task,trial,seed,FE,x1,...,xD,f1,...,fM
```

Use the 1-based task and run indices. Use dot decimals and 17 significant digits. Repeat the metadata on every row. Return 1–100 previously evaluated solutions. Keep the algorithm source, settings, environment and budget log separately for audit. Do not include executable files in the results directory.

From the repository root, call `setup_evopinns` and then `[hv,reason] = check_run(file,id,trial)` for one CSV. Use `result = score_submission(folder)` to check a full set of 240 files. A missing or extra CSV stops scoring. An invalid or empty run scores zero. A valid run outside the reference region can also score zero. Check the status array.

The verifier reconstructs all submitted objective rows independently before calculating the nondominated set. Tolerance is `1e-12 + 1e-11 * abs(recomputed)`. A reported FE count in a CSV is insufficient by itself. The organizers also need reproducible algorithm runs for compliance review.
