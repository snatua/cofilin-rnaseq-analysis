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
# Reconstructed from manuscript methods; original FastQC commands not supplied.
[[ $# -eq 2 || $# -eq 3 ]] || { echo "Usage: $0 WT_FASTQ_DIR HET_FASTQ_DIR [QC_DIR]" >&2; exit 2; }
wt_dir=$1; het_dir=$2; qc_dir=${3:-"$ROOT/results/fastqc"}
need_cmd fastqc; raw_preflight "$wt_dir" "$het_dir"
mkdir -p "$qc_dir"
while IFS=$'\t' read -r id group run count prefix r1 r2 status; do
  if [[ "$run" == WT ]]; then raw_dir=$wt_dir; else raw_dir=$het_dir; fi
  fastqc --outdir "$qc_dir" "$raw_dir/$r1" "$raw_dir/$r2"
done < <(manifest_rows)
