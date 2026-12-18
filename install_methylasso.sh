#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
script_path="$script_dir/$(basename "${BASH_SOURCE[0]}")"
source_dir="$script_dir/Methylasso"
r_library="$(Rscript --vanilla -e 'cat(.Library)')"
lock_file="$r_library/.methylasso-build.lock"

smoke_test() {
    Rscript --vanilla -e 'library(MethyLasso, lib.loc = .Library)' >/dev/null 2>&1
}

build_if_needed() {
    if smoke_test; then
        echo "MethyLasso is already installed; skipping build."
        return
    fi
    echo "Installing MethyLasso from source..."
    echo "Installation library: $r_library"
    R CMD INSTALL --library="$r_library" "$source_dir"
    if ! smoke_test; then
        echo "MethyLasso installation smoke test failed." >&2
        exit 1
    fi
    Rscript --vanilla -e 'cat("MethyLasso version:", as.character(packageVersion("MethyLasso")), "\n")'
    printf 'MethyLasso installation passed on %s/%s.\n' "$(uname -s)" "$(uname -m)"
}

if [[ "${1:-}" == "--_locked" ]]; then
    build_if_needed
elif command -v flock >/dev/null 2>&1; then
    exec 9>"$lock_file"
    flock -x 9
    build_if_needed
elif command -v lockf >/dev/null 2>&1; then
    lockf -k "$lock_file" bash "$script_path" --_locked
else
    echo "Neither flock nor lockf is available." >&2
    exit 1
fi
