#!/usr/bin/env bash
# Copyright (c) 2026 The Board of Trustees of the University of Illinois.
# All Rights Reserved.
#
# SPDX-License-Identifier: MIT
#
# Licensed under the MIT License.
# See the LICENSE file for permissions and limitations.

set -euo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
MANIFEST="$ROOT/metadata/samples.tsv"
# Read the tab-separated manifest, without treating the header as a sample.
manifest_rows() { tail -n +2 "$MANIFEST"; }
need_file() { [[ -f "$1" ]] || { echo "Missing file: $1" >&2; exit 1; }; }
need_cmd() { command -v "$1" >/dev/null || { echo "Missing executable: $1" >&2; exit 1; }; }
raw_preflight() {
  local wt_dir=$1 het_dir=$2 id group run count prefix r1 r2 status raw_dir
  while IFS=$'\t' read -r id group run count prefix r1 r2 status; do
    if [[ "$run" == WT ]]; then raw_dir=$wt_dir; else raw_dir=$het_dir; fi
    if [[ "$r1" == UNRESOLVED || "$r2" == UNRESOLVED ]]; then
      echo "Unresolved FASTQ mapping: $id. Complete metadata/samples.tsv first." >&2; exit 1
    fi
    need_file "$raw_dir/$r1"; need_file "$raw_dir/$r2"
  done < <(manifest_rows)
}
