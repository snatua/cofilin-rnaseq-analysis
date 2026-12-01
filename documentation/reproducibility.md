# Reproducibility record

On 1 December 2026 the repository's count-to-results workflow was executed on the original Linux workstation. The attached validation records were generated there, not synthesized from the manuscript. The 39 count files and 21 reference tables are unchanged from the original inputs.

- Input check: 39 files, 17,633 genes, five HTSeq summary rows per file, identical row order, valid integer counts. All seven expression filters and BH FDR values agreed with reference tables. Recomputing assigned-only library sizes changes the tested sets; the original handling is retained.
- DGE check: all 21 reference exports passed with zero missing, extra or changed rows under the comparator's tested fields and tolerance (relative 1e-7, absolute zero). It does not test other columns such as gene symbols or logCPM, file byte identity, or graphical appearance.
- Rendering: four HTML reports and the seven volcano PDFs, two MDS PDFs with coordinate CSVs, alluvial plot variants and transition lists, and two UpSet PDFs were generated. Visual identity with the final manuscript panels has not been independently checked.
- Raw-read processing: consolidated original STAR and HTSeq commands and reconstructed FastQC command; actual raw reads were not rerun. WT filenames are inferred from the supplied naming rule. Het R6 at 18°C mapping is supported by the separate original STAR script. SAMtools version is not recorded.
- Enrichment: original PANGEA outputs not included; enrichment itself was not rerun. The preliminary MDS plot used to exclude WT chronic R1 is not included; the reason was confirmed by the analyst.
- Scope: this repository covers the supplied RNA-seq workflow, not every experimental or statistical analysis in the article. A separate exploratory inbred MDS chunk requiring six additional files is outside this release scope; confirm against the final manuscript before release.

See `validation/` for the original workstation reports. `input_validation.tsv` records the independent input check performed during repository preparation. Software versions in `software_versions.tsv` distinguish reported preprocessing versions from the observed R validation environment.
