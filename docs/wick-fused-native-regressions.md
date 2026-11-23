# Fused remapping: full Kanoni native regressions

17 November 2026. Committed Redstar `dcccd10` (`devel-rge-wick`) passes the
full active experimental native-double NPT/CORR_SUPERB suite and the separate
NPT-only lane. **Devel remains the baseline; no_1pt remains experimental.**

| Coverage | Cases | Keys | Finite complex values | Strict failures |
| --- | ---: | ---: | ---: | ---: |
| NPT versus CORR_SUPERB | 30 | 925 | 4,197 | 0 |
| Separate NPT-only checks | 3 | 6 | 96 | Not a CORR comparison |

The maximum NPT/CORR absolute difference is `1.2195766457225513e-13`.
All **33 freshly generated graph binaries and NPT databases**, and all
**30 CORR databases**, are byte-identical to the preceding
[`6d80a78` canonical/datalib regression](wick-native-regressions.md).
The fused remapping path executes in all 33 graph cases, with no legacy fallback.
Both lanes passed their initial invocation; no failed attempts or retries were
needed for this run.

## Build and data qualification

Redstar was freshly built and installed from a Git archive of
`dcccd10432f86eab416522aa602a09cae1c0625a` in an isolated source/build/install workspace.
`make check` passed. Installed `redstar-config` flags produced actual OpenMP
teams of one and eight; the native suite retains its established one-worker,
one-MPI-rank execution settings. The compiler is Apple Clang with libomp and
Accelerate, with no mixed OpenMP runtime.

The retained qualified dependency route is canonical-derived ADAT `ebef988`,
standalone datalib `71d6eed`, ColorVec `bab4ff2`, Hadron/tensor libraries and
matching datalib-linked Chroma `0f832d7`. This is a fresh Redstar build against
retained qualified dependencies, not a rebuild of all projects or a claim about
their latest branch tips. The exact Chroma, ADAT `dbutil` and numbered-exporter
hashes match the prior qualification. Hashes of all 16 resolved static archives,
including the fresh Redstar archive, were recorded and verified unchanged after
the suite. No Eloy ADAT chain or old Redstar binary was substituted.

Every case generated a fresh **binary format-4 graph** from XML schema 14 and
consumed it with the matching evaluator. `average_1pt_diagrams=false` and fake
data disabled are explicit. The pinned RsdCG=`1e-14` native tensor collection,
complete meson momentum sphere and direct-DISCO supplement are unchanged;
input/payload hashes and gauge/RNG compatibility were validated. All comparisons
used saved tensors and performed **zero CG solves**.

## Independent numerical and compatibility checks

The second audit independently reread every exported complex value and verified
exact expected keys, one-configuration/time shapes, finiteness, graph versions,
matching NPT/CORR settings and source/tool/data provenance. The two-vector
`pion_3pt` setting is preserved. Nonevaluatable graph counts match the prior run.
The declared `eta_eta_3pt` control alone has an exactly-zero channel and zero
graphs, with its expected one key; it is not treated as a positive channel.

The unchanged matched per-value gate is:

```text
abs(NPT-CORR) <= 1e-9 * max(abs(NPT),abs(CORR))
                + 1e-12 * max(reference_global_max,1e-30)
```

The relative-only `dbutil` diagnostic is retained separately from acceptance.
Historical NPT and CORR exports also pass the same strict comparison, in
addition to the database byte comparisons. No channels were dropped and no
numerical tolerance, input physics flag, 900-second timeout or 8192-MiB RSS cap
was changed.

The paired suite uses the already qualified `SB_CACHEGB_CPU=1` setting, with
`REDSTAR_SB_MEM_GB=2`. The NPT-only lane retains the default CPU cache, matching
the preceding validation. The default-cache failures recorded in the
[older report](wick-native-regressions.md) remain historical evidence; this run
uses the proven paired-suite cache setting from the outset. This is functional
regression validation, not an idle-machine timing benchmark.

## Deferrals, limits and reproduction

The [regression policy](regression-policy.json) is unchanged. `ff_3pt` remains
deferred in both NPT and CORR. `fsq_3pt`, `glue` and `tetra_F27_S2` remain deferred
in CORR and have the separate passing NPT-only checks (six keys, 96 values).
`fsq_3pt` retains its authorized legacy `gpdf_2_0.00.sdb` exception.
This does not extend validation to full-lattice one-point averaging, on-demand
GenProp, latest-YLM, multi-rank MPI/GPU or ensemble physics.

With absolute bin/data paths set to the qualified artifacts in the
[machine-readable record](wick-fused-native-regressions.json), run from Kanoni:

```sh
SB_CACHEGB_CPU=1 python3 scripts/compare_regression_chains.py \
  --chain no_1pt \
  --feature-redstar-bin "$REDSTAR_BIN" \
  --feature-chroma-bin "$CHROMA_BIN" \
  --dataset "$native_dataset" --disco-dataset "$disco_dataset" \
  --dbutil "$adat_bin/dbutil" --exporter "$exporter" \
  --output "$fresh_paired_output" \
  --qualification "$build_qualification"
```

Omit `--cases` to keep the full inventory and its declared deferrals. The separate
NPT-only lane uses `--npt-only --cases fsq_3pt glue tetra_F27_S2`, its own fresh
output path, and no explicit CPU-cache override. Exact executed commands,
source/library/tool/data hashes, per-case results and audit details are saved
in the JSON record. The prior results were not overwritten.

Raw local evidence is under `runs/wick-dcccd10-native-20261117-001/`:
`paired/suite/results.json`, `npt-only/suite/results.json`, build/install and
OpenMP qualification records, plus `independent-audit.json` and its script.
Four large diagnostics were gzip-compressed only after verifying their restored
hashes. SDBs, binaries, numerical runs and raw logs remain Git-ignored.
