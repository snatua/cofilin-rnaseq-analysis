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
# Manifest-driven consolidation of the two original STAR alignment scripts.
[[ $# -ge 2 && $# -le 4 ]] || { echo "Usage: $0 WT_FASTQ_DIR HET_FASTQ_DIR [STAR_INDEX_DIR] [BAM_DIR]" >&2; exit 2; }
wt_dir=$1; het_dir=$2; index_dir=${3:-"$ROOT/reference/star_index"}; bam_dir=${4:-"$ROOT/data/bam"}
need_cmd STAR; need_file "$index_dir/Genome"; raw_preflight "$wt_dir" "$het_dir"
# Refuse to overwrite existing alignments.
while IFS=$'\t' read -r id group run count prefix r1 r2 status; do
  [[ ! -e "$bam_dir/${prefix}Aligned.sortedByCoord.out.bam" ]] || { echo "BAM already exists for $id" >&2; exit 1; }
done < <(manifest_rows)
mkdir -p "$bam_dir"
while IFS=$'\t' read -r id group run count prefix r1 r2 status; do
  if [[ "$run" == WT ]]; then raw_dir=$wt_dir; threads=14; else raw_dir=$het_dir; threads=12; fi
  STAR --runMode alignReads --runThreadN "$threads" --readFilesCommand zcat \
    --genomeDir "$index_dir" --readFilesIn "$raw_dir/$r1" "$raw_dir/$r2" \
    --outSAMtype BAM SortedByCoordinate --outFileNamePrefix "$bam_dir/$prefix"
done < <(manifest_rows)
