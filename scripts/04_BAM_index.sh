#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/common.sh"
# Original command: samtools index for each coordinate-sorted BAM.
bam_dir=${1:-"$ROOT/data/bam"}; need_cmd samtools
while IFS=$'\t' read -r id group run count prefix r1 r2 status; do
  need_file "$bam_dir/${prefix}Aligned.sortedByCoord.out.bam"
done < <(manifest_rows)
while IFS=$'\t' read -r id group run count prefix r1 r2 status; do
  samtools index "$bam_dir/${prefix}Aligned.sortedByCoord.out.bam"
done < <(manifest_rows)
