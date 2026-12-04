#!/usr/bin/env bash
# Standalone saved-field CORR_SUPERB; select REDSTAR_BIN and CHROMA_BIN explicitly.
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || exit 1
exec python3 "$script_dir/scripts/run_chroma.py" "$@"
