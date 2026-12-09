#!/usr/bin/env bash
# Copyright (c) 2026 The Board of Trustees of the University of Illinois.
# All Rights Reserved.
#
# SPDX-License-Identifier: MIT
#
# Licensed under the MIT License.
# See the LICENSE file for permissions and limitations.

set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/common.sh"
# Copies only the 39 exact DGE/MDS count files; never edits source files.
[[ $# -eq 2 || $# -eq 3 ]] || { echo "Usage: $0 WT_COUNT_DIR HET_COUNT_DIR [DEST_DIR]" >&2; exit 2; }
wt_dir=$1; het_dir=$2; dest=${3:-"$ROOT/data/counts_reverse"}
# Preflight all sources and existing destination files before copying.
while IFS=$'\t' read -r id group run count prefix r1 r2 status; do
  if [[ "$run" == WT ]]; then src=$wt_dir; else src=$het_dir; fi
  need_file "$src/$count"
  if [[ -e "$dest/$count" ]] && ! cmp -s "$src/$count" "$dest/$count"; then
    echo "Existing destination differs: $dest/$count" >&2; exit 1
  fi
done < <(manifest_rows)
mkdir -p "$dest"
while IFS=$'\t' read -r id group run count prefix r1 r2 status; do
  if [[ "$run" == WT ]]; then src=$wt_dir; else src=$het_dir; fi
  if [[ ! -e "$dest/$count" ]]; then cp -- "$src/$count" "$dest/$count"; fi
  cmp -s "$src/$count" "$dest/$count"
done < <(manifest_rows)
echo "Staged $(manifest_rows | wc -l) manifest files in $dest"
