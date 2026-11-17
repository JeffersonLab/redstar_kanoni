# Optimized Redstar: full Kanoni native regressions

13 November 2026. Redstar `6d80a78` (`devel-rge-wick`) passes the full active
experimental format-4 native NPT/CORR_SUPERB suite and the separate NPT-only lane.
**Devel remains the regression baseline; no_1pt remains experimental.**

| Coverage | Cases | Keys | Finite complex values | Strict failures |
| --- | ---: | ---: | ---: | ---: |
| NPT versus CORR_SUPERB | 30 | 925 | 4,197 | 0 |
| Separate NPT-only checks | 3 | 6 | 96 | Not a CORR comparison |

The maximum NPT/CORR absolute difference is `1.2195766457225513e-13`.
All 33 fresh graph binaries and NPT databases are byte-identical to the prior
canonical/datalib `0ab9282` run, and all 30 CORR databases are byte-identical too.
The independent audit rechecked every exported value, exact keys and
one-configuration/time shapes, finite readback, graph formats, tool/data hashes,
and matching NPT/CORR vector counts, time origins and physics flags. The intentional
two-vector `pion_3pt` input is preserved. Only `eta_eta_3pt`, the declared symmetry
control, has an exactly zero channel; it has exactly zero graphs and its expected
one key. Nonevaluatable graph counts match the historical run.

## Build and chain qualification

Redstar was rebuilt from a Git archive of commit
`6d80a78f862fff4808e6af52d65429938df47d46`, in an empty source,
build and install workspace. `make check` passed. The installed
`redstar-config` compile/link flags produced actual OpenMP teams of one and eight.
The native suite uses one worker and one MPI rank, matching its existing setup.

This uses the previously qualified canonical-derived ADAT `ebef988` plus standalone
datalib `71d6eed` route, ColorVec `bab4ff2`, and datalib-linked Chroma `0f832d7`.
Dependency libraries and Chroma are retained qualified artifacts; this is a fresh
Redstar build, not a fresh rebuild of all dependencies. The retained Chroma,
ADAT `dbutil` and numbered-export helper hashes match the previous canonical
qualification. Each executable uses Apple Clang/libomp without a mixed OpenMP
runtime. No Eloy ADAT stack is substituted.

The checksum-pinned RsdCG=`1e-14` native-double collection and explicit direct-DISCO
supplement are unchanged. Fake data is disabled. Every graph was freshly generated
in binary format 4 from XML schema 14, with explicit
`average_1pt_diagrams=false`. Saved tensors supplied every comparison: zero CG
solves were performed. Historical successful inputs, results and baseline branches
were preserved.

## Resource failure and completed rerun

The first full attempt passed 29 paired cases. `nucnuc_small` hit the existing
8192-MiB RSS cap in Chroma; an identical fresh-directory retry hit it again.
Both failed attempts are retained. Its graph binary, NPT output and Chroma XML
were byte-identical to the historical passing run.

SuperbBLAS's default CPU permutation cache is 10% of total RAM, separate from
the contraction workspace budget. The final **complete 30-case paired sweep**
sets `SB_CACHEGB_CPU=1`. `REDSTAR_SB_MEM_GB=2`, the 8192-MiB RSS cap, the
900-second per-executable timeout, all numerical inputs and the acceptance gate
remain unchanged. All 30 cases then passed in that one invocation. The three
NPT-only cases passed with the default CPU cache in their separate invocation.
The explicit CPU-cache setting is part of this run's qualification; the failed
default-cache attempts are not described as passing.

The unchanged strict per-value gate is:

```text
abs(NPT-CORR) <= 1e-9 * max(abs(NPT),abs(CORR))
                + 1e-12 * max(reference_global_max,1e-30)
```

The relative-only `dbutil` diagnostic remains separate from acceptance. No channels
were dropped and no tolerance or process-memory limit was relaxed.

## Coverage and reproduction

The four existing CORR deferrals remain `ff_3pt`, `fsq_3pt`, `glue`, and
`tetra_F27_S2`. The latter three have the separate passing NPT-only checks;
`ff_3pt` remains deferred in NPT too. `fsq_3pt` retains its authorized legacy
`gpdf_2_0.00.sdb` exception. The [regression policy](regression-policy.json) is unchanged.
This does not validate full-lattice one-point averaging, on-demand GenProp,
latest-YLM, GPU, multiple MPI ranks, or ensemble physics.

Select the installed Redstar from this run with an absolute bin directory and
its matching qualified Chroma/ADAT readback tools. From the Kanoni checkout, the
full paired runner accepts:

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

Set the path variables to the verified artifacts/data recorded in the
[machine-readable record](wick-native-regressions.json), and use a new output path.
Omit `--cases` to retain the full inventory and explicit deferrals. The separate
NPT lane uses `--npt-only --cases fsq_3pt glue tetra_F27_S2` and its own fresh
output path. Exact commands, source/tool/data hashes, per-case results and both
failed attempts are saved in that record.

Local raw evidence is under
`runs/wick-6d80a78-native-20261113-001/`: `paired-cache1/suite/results.json`,
`npt-only/suite/results.json`, `independent-audit.json`, qualification/build logs,
and original failed attempts. Large diagnostics were gzip-compressed only after
verifying their uncompressed hashes. Binaries, SDBs, raw logs and data remain
Git-ignored.
