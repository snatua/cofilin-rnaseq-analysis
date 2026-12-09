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
# Both original counting scripts used identical HTSeq flags. Rebuilt counts are separate from archived counts.
bam_dir=${1:-"$ROOT/data/bam"}; gtf=${2:-"$ROOT/reference/dmel-all-r6.50.gtf"}; dest=${3:-"$ROOT/data/rebuilt_counts"}
need_cmd htseq-count; need_file "$gtf"
while IFS=$'\t' read -r id group run count prefix r1 r2 status; do
  need_file "$bam_dir/${prefix}Aligned.sortedByCoord.out.bam"
  [[ ! -e "$dest/$count" ]] || { echo "Count file already exists: $dest/$count" >&2; exit 1; }
done < <(manifest_rows)
mkdir -p "$dest"
tmp=''
trap 'if [[ -n "$tmp" ]]; then rm -f -- "$tmp"; fi' EXIT
while IFS=$'\t' read -r id group run count prefix r1 r2 status; do
  tmp=$(mktemp "$dest/.htseq.XXXXXX")
  htseq-count -s reverse -r pos -f bam "$bam_dir/${prefix}Aligned.sortedByCoord.out.bam" "$gtf" > "$tmp"
  mv -- "$tmp" "$dest/$count"; tmp=''
done < <(manifest_rows)
