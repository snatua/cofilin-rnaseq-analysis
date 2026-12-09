# Copyright (c) 2026 The Board of Trustees of the University of Illinois.
# All Rights Reserved.
#
# SPDX-License-Identifier: MIT
#
# Licensed under the MIT License.
# See the LICENSE file for permissions and limitations.

# Run from repository root: Rscript scripts/06_render_analysis.R
root <- normalizePath(getwd(), mustWork = TRUE)
stopifnot(file.exists(file.path(root, "metadata", "samples.tsv")))
Sys.setenv(COFILIN_ROOT = root)
report_dir <- file.path(root, "results", "reports")
dir.create(report_dir, recursive = TRUE, showWarnings = FALSE)
for (name in c("01_differential_expression", "02_mds_batch", "03_alluvial", "04_upset")) {
  rmarkdown::render(file.path(root, "analysis", paste0(name, ".Rmd")),
                    output_format = "html_document", output_dir = report_dir,
                    knit_root_dir = root, envir = new.env(parent = globalenv()))
}
