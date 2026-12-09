# Cofilin dosage and heat stress in Drosophila embryos: RNA-seq analysis workflow

Computational RNA-seq analysis accompanying the manuscript
*Reducing Cofilin dosage promotes stress adaptation and
thermotolerance in Drosophila melanogaster embryos*.

**Manuscript authors:** Natalie Biel, Subhashis Natua,
Faizan Rashid, Divisha Biswas, Ting-Yu Wang, Tsui-Fen Chou,
Auinash Kalsotra, and Anna Marie Sokac.

[Associated manuscript — bioRxiv preprint, Version 3](https://www.biorxiv.org/content/10.1101/2025.01.02.631102v3.full).


The study investigates transcriptional responses to acute and chronic heat stress in outcrossed wild-type and cofilin heterozygous embryos. This repository includes gene-level read counts, pairwise differential expression, sequencing-run assessment, and RNA-seq visualizations. Seven differential-expression comparisons were reproduced from the original counts, with all 21 original result tables passing numerical comparison.

## Repository contents

| Directory | Contents |
| --- | --- |
| `analysis/` | Four R Markdown notebooks and shared path/sample helpers |
| `scripts/` | Read processing, rendering and validation utilities |
| `metadata/` | Sample manifest, analysis-specific sample order, signed contrasts and exclusion |
| `data/counts_reverse/` | 39 original HTSeq count files |
| `data/original_dge/` | 21 original reference DGE tables |
| `documentation/` | Software versions, validation records and scope of reproduction |

## Reproduce the analysis from counts

Run from the repository root. The original count files are included; downloading raw reads is not required for this workflow.

The validated environment is Ubuntu 22.04.5 LTS, R 4.2.2 Patched, edgeR 3.40.2 and Pandoc. Other R packages used include limma, ggplot2, ggbreak, patchwork, cowplot, ggrepel, dplyr, AnnotationDbi, org.Dm.eg.db, readr, stringr, ggalluvial, scales, svglite, ComplexHeatmap, rmarkdown, knitr and statmod. Exact versions are documented in `documentation/software_versions.tsv` and full session records in `documentation/validation/`. Use the recorded versions when reproducing results; this repository does not supply a fully locked installation environment. Python 3 (standard library only) is required for validation utilities.

```bash
python3 scripts/08_validate_inputs.py
Rscript scripts/06_render_analysis.R
python3 scripts/07_compare_dge.py data/original_dge results/dge
```

The renderer executes the four notebooks in order: differential expression, MDS, alluvial plots, and UpSet plots. Output tables, figures and HTML reports are written under `results/`, which is excluded from Git. Alternate count and results directories can be specified through absolute `COFILIN_COUNT_DIR` and `COFILIN_RESULTS_DIR` environment variables. The original reference tables are not overwritten.

## Samples and statistical analysis

The DGE analysis uses 35 experimental samples (six per genotype/temperature group except chronic 32°C WT, n = 5). Four independent Ore-R 18°C controls are included in the sequencing-run assessment. WT chronic R1 was excluded after preliminary MDS identified it as an outlier. The exclusion and exact sample memberships are recorded in `metadata/`. Positive logFC indicates higher expression in the numerator of the comparison in `metadata/contrasts.tsv`.

For each pairwise contrast, genes with CPM > 1 in at least two samples were retained. The original library-size handling (including HTSeq summary counts in the initial library sizes) is preserved. TMM normalization, robust dispersion estimation, negative-binomial GLM fitting, likelihood-ratio testing and Benjamini–Hochberg FDR < 0.05 are used as in the original analysis. Sequencing-run assessment is documented separately; sequencing run was not included in the final DGE models.

## Reproducibility checks

The input validator checks sample identity, gene order, integer counts, expression filtering, FDR and significant subsets. The DGE comparator checks FlyBase ID membership, logFC, PValue, FDR and regulation classification using relative tolerance 1e-7 and zero absolute tolerance. All seven comparisons and all 21 tables passed on the workstation. All four notebooks generated their outputs. See `documentation/validation/` and `documentation/reproducibility.md` for the recorded results and limitations.

## Raw-read processing

The original alignments used FlyBase r6.50, STAR (alignment version reported as 2.7.11b) and HTSeq 2.0.2 with reverse strandedness. The supplied genome-generation log specifies STAR 2.7.10b_alpha_220111, sjdbOverhang 99 and genomeSAindexNbases 12. Place `dmel-all-chromosome-r6.50.fasta` and `dmel-all-r6.50.gtf` under `reference/`. Supply paired reads in the names specified in the manifest (or update the FASTQ columns to reflect archive filenames). The WT FASTQ names are inferred from the original naming rule; check them against the raw files before execution. Confirm compatibility of the STAR versions. The raw-read workflow is provided as a reconstruction and has not been independently rerun from FASTQ.

```bash
bash scripts/01_fastqc.sh /path/to/WT/fastq /path/to/Het/fastq
bash scripts/02_STAR_genome_generate.sh
bash scripts/03_STAR_alignment.sh /path/to/WT/fastq /path/to/Het/fastq
bash scripts/04_BAM_index.sh
bash scripts/05_HTSeq_count.sh
COFILIN_COUNT_DIR="$PWD/data/rebuilt_counts" COFILIN_RESULTS_DIR="$PWD/results/rebuilt" Rscript scripts/06_render_analysis.R
```

The rebuilt counts are separate from the original counts. FastQC commands were reconstructed from the reported methods. See `metadata/samples.tsv` for filename provenance. Raw RNA-seq data have been deposited at NCBI under BioProject
[PRJNA1368972](https://www.ncbi.nlm.nih.gov/bioproject/PRJNA1368972).

## Gene ontology enrichment

The original study used PANGEA with Direct GO Biological Processes, using the genes retained after expression filtering as the background. DGE exports include significant up/down lists and tested-gene backgrounds. Alluvial transition gene lists are also generated by the notebooks. Original PANGEA exports and supplementary spreadsheets are not duplicated here; refer to the article's supplementary GO table once published. PANGEA was not rerun as part of the present validation.


## Authorship and citation

The RNA-seq analysis workflow was developed by Subhashis Natua, Auinash Kalsotra, and Anna Marie Sokac,
at the University of Illinois Urbana-Champaign.

Software authors:

- Subhashis Natua
- Auinash Kalsotra
- Anna Marie Sokac

This repository accompanies the research article by Biel et al.
The full manuscript authorship is acknowledged in the
[associated preprint](https://www.biorxiv.org/content/10.1101/2025.01.02.631102v3.full).

Please cite both the versioned software archive and the
accompanying research article when using this workflow.

See `CITATION.cff` for software citation metadata.

## Archived software

Version 1.0.0

DOI: [10.5281/zenodo.24990082](https://doi.org/10.5281/zenodo.24990082)

## License

The original analysis code in this repository is licensed under the
[MIT License](LICENSE).

Copyright (c) 2026 The Board of Trustees of the University of Illinois.
All Rights Reserved.
