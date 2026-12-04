#!/usr/bin/env bash
# Pass an explicit XML path, e.g. test_inputs/pipi_i1.xml.
# Select an absolute REDSTAR_BIN directory or --redstar-bin; --tools accepts bin directories.
# Combined XML is a development convenience; production uses separate inputs.
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || exit 1
exec python3 "$script_dir/scripts/run_colorvec.py" "$@"
