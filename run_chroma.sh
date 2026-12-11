#!/usr/bin/env bash
# Saved-field format-4 CORR_SUPERB: --graph-input XML or --graph-bin binary.
# Select DATALIB_BIN and CHROMA_BIN; XML mode also needs REDSTAR_BIN.
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || exit 1
exec python3 "$script_dir/scripts/run_chroma.py" "$@"
