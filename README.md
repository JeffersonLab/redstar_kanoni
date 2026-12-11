# redstar_kanoni

Canonical Redstar demos and a sandbox for new tests.

This checkout's working branch is `rge/devel-datalib-reorg`, paired with the
matching branches in `chromaform.devel-datalib-reorg`. The wick branch is
experimental. Historical regression results retain their recorded branch and
build qualifications.

## Quick start

```sh
export REDSTAR_BIN=/path/to/redstar/install/bin
./setup-data
./run_colorvec.sh test_inputs/pion.xml
```

`setup-data` installs the 16 active checksum-verified SDBs as real files in this
checkout's `data/` directory (about 1 GB). The immutable release manifest retains
all 18 historical entries; `test_inputs/data-policy.json` excludes the retired
`hada_0-511_…ref0001.sdb` and `peram.only0.sdb` from installation.
The directory and payloads are ignored by Git; no SDB or data-directory symlinks are needed. Repeating setup reuses
verified files and downloads only missing ones.

To import an existing dataset instead of downloading it:

```sh
./setup-data --source-dir /path/to/existing-sdbs
```

Imports copy the verified bytes without moving the source SDB files. Dataset files
are made read-only. `--data-dir` or `KANONI_DATA_DIR` selects another real data
directory; explicit options take precedence. Symlink destination directories and
symlink SDB files are rejected. The old `--adopt` mode has been removed.

When upgrading an older checkout, unset an obsolete `KANONI_DATA_DIR` setting or
point it at the new `data/` directory. For a one-time local import you can use:

```sh
./setup-data --source-dir /path/to/old-dataset --data-dir data
```

After installation, setup removes verified top-level SDB compatibility links and
the old `test_inputs/data` directory link. Links to different data are preserved
and reported for review. The actual source files are not removed.

## Build selection

Select an absolute bin directory for each stack you use:

```sh
# sh, bash, zsh
export REDSTAR_BIN=/path/to/redstar/install/bin
export CHROMA_BIN=/path/to/chroma/install/bin
# tcsh
setenv REDSTAR_BIN /path/to/redstar/install/bin
setenv CHROMA_BIN /path/to/chroma/install/bin
```

`REDSTAR_BIN` supplies `redstar_corr_graph` and `redstar_npt`. For reorganized
builds, set absolute `DATALIB_BIN` for `view_corr_graph` and `dump_corr_graph`.
The standalone Chroma and split-workflow runners also accept `--datalib-bin`;
tool TOML files accept `datalib_bin`. Use tools matching the graph format.
`run_chroma.sh` accepts either `--graph-input` XML or `--graph-bin` for an
existing format-4 binary; see [the Chroma guide](docs/run-chroma.md).
Graph inspection requires an explicit datalib selection; there is no Redstar fallback. Chroma workflows require `CHROMA_BIN/chroma`. Equivalent
`--redstar-bin` / `--chroma-bin` options or absolute `redstar_bin` / `chroma_bin`
entries in an explicit tool TOML are accepted. Command-line directories override
the environment, which overrides TOML. There is no PATH search, sibling-checkout
fallback, legacy `CHROMA` variable, or individual Redstar/Chroma executable override.

Build Redstar with OpenMP using its
[clean-build guide](https://github.com/JeffersonLab/redstar/blob/devel/docs/build.md)
and one-command script. Linux uses GCC/libgomp and chromaform/OpenBLAS; macOS uses
Apple Clang/libomp and Accelerate. Use matching Redstar and ADAT installations.

## Layout and outputs

- `test_inputs/`: tracked XML inputs, operator lists, and weights.
- `test_inputs/data-manifest.json`: dataset sizes and SHA-256 checksums.
- `data/`: the actual read-only SDB files, downloaded or imported locally; Git-ignored.
- `runs/<demo>-<timestamp>-<unique>/`: isolated logs, XML output, and `.sdb1` results.
- `run_inputs/<same-name>/`: only the selected original/prepared XML and required weight snapshots.
- XML demos live directly in `test_inputs/`; the top-level XML aliases have been removed.

`run_colorvec` writes only outputs in `runs/<name>/`: the graph binary,
correlator database, logs, XML reports and `run.json`. It does not copy the
`test_inputs` tree there. The prepared `input.xml`, original selected XML and
only its declared projected-weight files are frozen separately under
`run_inputs/<name>/` (Git-ignored), with paths and hashes recorded in `run.json`.
Relative database paths refer directly to regular files in `data/`; no per-run
SDB aliases or copies are made. Source XMLs and weights remain unchanged.

The runner saves `graph.log`, `npt.log`, separate XML reports and `run.json`.
Default OpenMP settings request four workers and disable dynamic teams;
`--threads` overrides this. The installed Redstar build must itself have OpenMP
enabled. Large diagnostic dumps are disabled unless `--keep-diagnostics` is
supplied. Personal inputs use their own declared projected-weight paths, relative
to the input's directory or absolute.

Existing outputs and personal demo files are left in place. Removing an unwanted
run does not delete `data/` or its separate `run_inputs/` provenance snapshot.
Input paths resolve from the current directory, with no basename lookup or XML
compatibility aliases. From the checkout root use `test_inputs/pipi_i1.xml`, for
example:

```sh
./run_colorvec.sh test_inputs/pipi_i1.xml
```

When invoking the runner from another directory, pass the full input path, such
as `/path/to/redstar_kanoni/test_inputs/pipi_i1.xml`.

After setup, use this checkout as the stable database home for Redstar generators:

```sh
export KANONI_DATA_DIR="$PWD/data"
```

The Kanoni runner uses that variable too:

```sh
python3 scripts/run_colorvec.py test_inputs/pion.xml --threads 4
# Explicit paths win over the environment:
python3 scripts/run_colorvec.py test_inputs/pion.xml --database-dir /path/to/verified-sdbs
```

Redstar input generators accept that variable; `--database-dir` overrides it.
Kanoni runners generate relative database paths even for an alternate real data
directory. External Redstar helpers expand their selected data home when preparing
inputs. Historical run records keep their original paths; replay an old numerical
input through the current runner into a fresh directory to use the new layout.
The fitter's bundled 135-key `rho.single.sdb` is a derived correlator fixture and
remains self-contained; these raw SDBs are used for contraction regeneration.

## Saved Chroma fields

Run the saved-field pion example with the new standalone driver:

```sh
export REDSTAR_BIN=/absolute/path/to/redstar/install/bin
export CHROMA_BIN=/absolute/path/to/chroma/install/bin
./run_chroma.sh regressions/corr_superb/chroma.xml \
  --graph-input regressions/direct/pion/graph.xml --threads 1
```

It generates the graph, converts the matching saved gauge and runs ordinary
Chroma in a fresh output directory. Selected original/prepared XMLs and weights
stay separately in `run_inputs/`; only generated outputs enter the run directory.
See [run_chroma usage](docs/run-chroma.md) for data checks, converter selection,
resource limits and the distinction between execution and numerical validation.

For a matching devel QDP-parscalar/MPI-QMP installation, set an absolute
`MPIEXEC` and add `--mpi-ranks 2 --threads 2` to launch a single distributed job.
The driver guards each rank and keeps the same outputs-only directory layout;
see [MPI usage and qualification](docs/run-chroma.md#mpi-with-qdp-parscalar-and-mpi-backed-qmp).


The historical saved-field CORR_SUPERB template reads `data/colorvec.mod`.
Keep it and its matching `data/gauge.mod` as regular read-only files in `data/`;
their separate checksums are recorded in `test_inputs/mod-manifest.json`.
To import the matching pair from an existing collection:

```sh
python3 scripts/import_mod_data.py --source-dir /path/to/matched-mod-files
```

`setup-data` installs the SDB release, not these separate MOD files. The
CORR_SUPERB runner rebases the color-vector path to the actual data home and
imports the matching gauge into its fresh run. When invoking Chroma manually,
relative paths resolve from its working directory, not the XML's directory.
The tracked `../../data/colorvec.mod` path assumes a run immediately under
`runs/`. Supply a matching graph and `gauge.lime` in that directory, and use
`"$CHROMA_BIN/chroma" -i chroma.xml -o chroma.out.xml`. Preserve graph format,
vector count, gauge, source origin and time-window consistency.

## Download distribution

This repository and its SDB release assets are public. Cloning over HTTPS and
running `./setup-data` require no GitHub account, token, GitHub CLI, or login.
Python 3.9 or newer is required; the shell launchers also need Bash.
The Python runner can be invoked directly without Bash.

The versioned [kanoni-data-v1 release](https://github.com/JeffersonLab/redstar_kanoni/releases/tag/kanoni-data-v1)
contains all 18 SDB files, the dataset manifest, and SHA-256 checksums. A fresh
clone downloads any missing data automatically:

```sh
git clone --branch devel https://github.com/JeffersonLab/redstar_kanoni.git
cd redstar_kanoni
export REDSTAR_BIN=/path/to/redstar/install/bin
./setup-data
./run_colorvec.sh test_inputs/pion.xml
```

Git stores the small inputs and manifest, not the large SDBs or LFS pointers.
The default download URL is pinned in `test_inputs/data-manifest.json`, so copies
and branches reuse the same dataset version. Existing verified files in `data/` are
reused without downloading them again. Setup downloads public release assets
directly over HTTPS. An authenticated GitHub CLI fallback remains available for
private mirrors; it is not needed for the default public dataset.
`--base-url` or `KANONI_DATA_URL` can select
a mirror. `--source-dir` can import existing local data instead of downloading it.

Downloads are checked against the manifest before installation; a missing file,
LFS pointer, or mismatched checksum produces an error, not a silent replacement.
Transient network interruptions are retried up to three times per asset. If a
transfer still fails, rerun `./setup-data`; verified files are reused.
Dataset versions are immutable: publish a new release and manifest/version for
changed inputs instead of replacing existing assets.

## Cleanup

Each new run writes under `runs/`; remove an unwanted run directory to discard
its output without touching the dataset in `data/`. `interior_nodes.*.log` files are
intermediate Redstar diagnostic output and are ignored by Git. Older saved outputs
from the checkout root have been preserved locally under `runs/legacy-*`.

Run the setup and runner regression tests with:

```sh
PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s tests -v
```

## Current input schemas and validation

The 39 `RedstarNPt` inputs in `test_inputs` use relative `../data/` database paths,
v14 and SUNClass keys,
root-level NPoint lists and explicit CG controls. Projected weights used at
runtime live under `weights/v4`; historical v3 weights are retained. The six
`GenerateXML` inputs and two `OpsList` maps have separate schemas and do not
receive a Redstar v14 tag.

See [VALIDATION.md](VALIDATION.md) and
[test_inputs/validation-reference.json](test_inputs/validation-reference.json)
for the original observed coverage and exact limitations. The later data-layout
migration and fresh relative-path checks are recorded in
[test_inputs/data-layout-validation.json](test_inputs/data-layout-validation.json). Two genprop cases require
additional data; the eta case is an exact symmetry-zero control. The full
121-correlator a1 graph attempt was stopped after reaching about 37 GB memory
footprint on the 32 GiB test Mac and remains unvalidated. The two inputs
that originally selected fake data retain that mode and are labelled separately.
A full-suite command returns nonzero if any requested case fails.

`scripts/migrate_inputs.py` defaults to a dry run. `--write` saves originals and
reports under a fresh `runs/input-migration-*`. It uses the installed converter
for typed SUN-to-SUNClass operators and projected-name factory aliases. Optional
compatibility changes are explicit:

```sh
# Unsupported fixed-CG mode requires current automatic CGs:
python3 scripts/migrate_inputs.py --write --enable-auto-cg
# These are deliberate, recorded repairs, applied only to named inputs:
python3 scripts/migrate_inputs.py --write --repair-rest-pairs test_inputs/a1.000_T1pM.xml
python3 scripts/migrate_inputs.py --write --enable-target-rotation test_inputs/kpi_3pt.xml
python3 scripts/migrate_inputs.py --write --fsq-database gpdf.more.sdb test_inputs/ff_3pt.xml
```

These conversions are already applied; structural conversion alone does not
establish numerical correctness. For independent validation use one matching
installation:

```sh
export REDSTAR_BIN=/path/to/redstar/bin
export DBUTIL=/path/to/adat/bin/dbutil
python3 scripts/validate_inputs.py --threads 4 --timeout 600
```

Specific input filenames can follow the options to rerun only selected cases.
Each validation suite creates a fresh directory under runs and writes results.json
after every case. It checks graph/assembly/key counts, all numerical readback
values, one-configuration/time dimensions, extracted operator definitions and
manifest-pinned raw database checksums. ADAT `dbutil` cannot export some long
multi-hadron filenames on this filesystem. In that case the validator builds
`scripts/export_correlators.cc` with the matching `adat-config`, exports numbered
files and checks every full key against independent `dbutil keysxml` output.
Set `ADAT_CONFIG`, pass `--adat-config`, or supply a matching `--exporter` if ADAT's
config tool is not beside dbutil. Keep compilers and OpenMP runtimes consistent.
Diagnostic verbosity and large graph/DAG dumps are disabled in the staged copy;
tracked input physics settings remain intact. Fake-data runs and zero channels
are reported explicitly. A failed or incomplete case is not a passing regression.

See AGENTS.md for source/dataset conventions and reference-work hygiene.

## Numerical regressions

`regressions/tools.toml` selects executable paths independently of the test list.
Copy `regressions/tools.example.toml` to that local, Git-ignored file and edit the
absolute paths to your matching Redstar/ADAT stack.
`executables.redstar_bin` switches all four Redstar tools at once;
`executables.chroma_bin` selects Chroma. Individual Redstar/Chroma executable
overrides and relative build paths are rejected. Existing local TOML files must
be updated to this directory-based selection before reuse. CLI/environment overrides in
the underlying validator remain available. Use Python 3.11+ for TOML, or install
`tomli` for Python 3.9/3.10. Ordinary runs without TOML still support Python 3.9.

```sh
# Run every established test in the default regressions/tests.toml:
python3 scripts/run_regressions.py
# Run a different list or just one explicit XML path:
python3 scripts/run_regressions.py --list /path/to/tests.toml --tools /path/to/tools.toml
python3 scripts/run_regressions.py test_inputs/pipi_i1.xml
# The ordinary development runner uses the same executable configuration:
./run_colorvec.sh --tools regressions/tools.toml test_inputs/pipi_i1.xml
```

List filenames resolve inside this checkout's `test_inputs`; command-line XML
paths resolve from the caller's working directory. Custom test lists can be as
simple as:

```toml
schema_version = 1
tests = ["pion.xml", "fred.george.xml"]
```

The established list uses `[[tests]]` entries with `xml`, baseline `sha256`, and
`kind` (`passed`, `passed_fake_data` or `passed_symmetry_zero`). Explicit
`[[excluded]]` entries record failures without adding them to the active list. Only the final
`.xml` suffix is stripped: `fred.george.xml` maps to
`regressions/fred.george/output.sdb1`. Every candidate also writes `output.sdb1`
in a fresh `runs/validation-*/fred.george/` directory. The ordinary runner and
validator share output preparation and executable command construction.

To establish **new** baselines explicitly:

```sh
python3 scripts/run_regressions.py --establish --all
# Or establish one additional input and append it to the chosen test list:
python3 scripts/run_regressions.py --establish test_inputs/fred.george.xml
```

`--all` selects only XMLs rooted at `RedstarNPt`; generator and operator-map XMLs
use different executables/schemas. Each attempt checks pinned raw data, graph and
assembly coverage, keys, extracted operators, finite complex values and expected
one-configuration/time shapes. Only successful cases are copied into
`regressions/<stem>/output.sdb1` and added to the TOML list. No existing baseline
is overwritten. Fake-data cases and the exact symmetry-zero control are labelled
separately. Unseeded/time-seeded fake data cannot establish an active numerical
baseline; its finite-value run evidence is retained, and the case fails promotion. Failure of any requested case produces a nonzero suite exit status;
the failure remains in the suite report and is excluded from the passing list.

Regression comparison independently exports **both** databases with the existing
small C++ numbered exporter, checks full keys against `dbutil keysxml`, rejects
duplicate/missing/extra keys and nonfinite values, and requires equal shapes.
Then `dbutil compare` applies relative Frobenius tolerance `1e-12` by default,
with ignore tolerance zero; `--tolerance` changes the relative tolerance.
Phasing and smearing participate in key equality. Listed baseline hashes are
checked too. Missing baselines fail; normal regression runs never update them.

The default per-executable timeout is 120 seconds (`--timeout`); an 8192 MiB
per-process RSS cap (`--memory-limit-mb`, zero disables) bounds large graph
attempts. Process monitoring uses `ps` and requires permission to inspect child
processes. Reports and failed evidence remain under `runs/validation-*`:
`results.json` records validation, `regressions.json` records baseline creation or
comparison, and per-case comparison reports retain commands, logs and hashes.
Saved baselines are read-only, Git-ignored SDBs. Adjacent `baseline.json` records
provenance; keep the referenced successful run directory and its support inputs.

### Combined development XML convention

The `test_inputs` regression XMLs deliberately combine inputs for two programs.
`redstar_corr_graph` consumes `NPointList` and ignores the ColorVec numerical
settings; `redstar_npt` consumes ColorVec/database settings and ignores
`NPointList`. Passing the same XML to both is convenient for development.
Production should use separate, purpose-specific graph and numerical XMLs,
sharing the generated graph binary through their configured paths. This combined
fixture convention is not a production input template.

Single-configuration numerical agreement validates software/data interfaces; it
does not establish ensemble statistics or fitted physical masses. See
[regressions/README.md](regressions/README.md) for the latest establishment results.

## Separate graph and numerical inputs

The [4³×16 split contraction workflows](regressions/CONTRACTIONS.md) provide three entry
points: graph only, graph then Redstar npt, and graph then vanilla Chroma
CORR_SUPERB. Cases live separately under `regressions/redstar/` and
`regressions/corr_superb/`, preserving the existing combined-input inventory.

## Development documentation

The [fused remapping `dcccd10` native regression](docs/wick-fused-native-regressions.md)
passes all 30 active format-4 NPT/CORR cases and three separate NPT-only cases
on the canonical-derived ADAT/datalib chain. All graph and numerical outputs
are byte-identical to the preceding `6d80a78` run; tolerances and policy
are unchanged. Devel remains the baseline and no_1pt experimental.

The [optimized Redstar `6d80a78` full native regression](docs/wick-native-regressions.md)
passes all 30 active format-4 NPT/CORR cases and three separate NPT-only cases
on the canonical-derived ADAT/datalib chain. The report records the explicit
1-GiB CPU cache needed to retain the existing RSS cap and the original failures.
Devel remains the baseline; no_1pt remains experimental.

The [runner and data cleanup validation](docs/kanoni-cleanup-validation.md) records
explicit bin-directory selection, output-only runs, the two retired local SDBs,
and targeted real-tool numerical checks.

The [historical datalib extraction design](docs/datalib-extraction-plan.md) and
[dependency inventory](docs/datalib-dependency-inventory.json) preserve the
original proposal and source pins. They are superseded by
[datalib's reorg documentation](https://github.com/JeffersonLab/datalib/tree/rge/devel-datalib-reorg/docs/reorg).
They do not describe pending integration work or current configure options.
The [historical serial, graph and storage checkpoints](docs/datalib-serial-checkpoint.md)
retain the early extraction results and their original evidence locations.

The [ARB merge validation](docs/arb-merge-validation.md) records the 3 November
2026 local Redstar devel integration, memory-audit and three-hadron checks,
and eight passing numerical baseline comparisons.
The subsequent [full native-double devel sweep](docs/arb-native-regressions.md)
passed all 30 active NPT/CORR comparisons while preserving the four CORR deferrals.
The separate [experimental no_1pt full sweep](docs/no1pt-native-regressions.md)
also passed all 30 active comparisons; devel remains the baseline.
The subsequent [Eloy-based clean build](docs/no1pt-clean-build.md) records
its source pins, backports and validation. It did not validate canonical ADAT
`origin/devel-rge-no_1pt`; see the branch correction in that report.

Start with the [Redstar primer](docs/redstar-primer.md) for continuum operators through corr_graph, NPT, and CORR_SUPERB. Devel is the baseline; no_1pt remains experimental.

See the [Development documentation](docs/README.md) for the current summary,
regression coverage, experimental no_1pt checks and dataset migration.
