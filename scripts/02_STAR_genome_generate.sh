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
# Exact supplied genomeGenerate parameters. Original index builder: STAR 2.7.10b_alpha_220111.
ref_dir=${1:-"$ROOT/reference"}; index_dir=${2:-"$ref_dir/star_index"}
need_cmd STAR
fasta="$ref_dir/dmel-all-chromosome-r6.50.fasta"; gtf="$ref_dir/dmel-all-r6.50.gtf"
need_file "$fasta"; need_file "$gtf"
mkdir -p "$index_dir"
if [[ -e "$index_dir/Genome" ]]; then echo "Index already exists; choose a fresh output directory." >&2; exit 1; fi
STAR --version
STAR --runThreadN 8 --runMode genomeGenerate --genomeDir "$index_dir" \
  --genomeFastaFiles "$fasta" --sjdbGTFfile "$gtf" --sjdbOverhang 99 --genomeSAindexNbases 12
