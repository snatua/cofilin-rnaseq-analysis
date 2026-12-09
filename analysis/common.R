# Copyright (c) 2026 The Board of Trustees of the University of Illinois.
# All Rights Reserved.
#
# SPDX-License-Identifier: MIT
#
# Licensed under the MIT License.
# See the LICENSE file for permissions and limitations.

# Shared path and exact sample-order helpers. No statistical operations here.
count_dir <- Sys.getenv("COFILIN_COUNT_DIR", unset = file.path(root, "data", "counts_reverse"))
count_dir <- normalizePath(count_dir, mustWork = FALSE)
results_dir <- Sys.getenv("COFILIN_RESULTS_DIR", unset = file.path(root, "results"))
results_dir <- normalizePath(results_dir, mustWork = FALSE)
make_output_dir <- function(name) {
  p <- file.path(results_dir, name)
  dir.create(p, recursive = TRUE, showWarnings = FALSE)
  if (!dir.exists(p)) stop("Cannot create output directory: ", p)
  p
}
analysis_samples <- read.delim(file.path(root, "metadata", "analysis_samples.tsv"),
                               stringsAsFactors = FALSE, check.names = FALSE)
count_files_for <- function(name) {
  m <- analysis_samples[analysis_samples$analysis == name, , drop = FALSE]
  m <- m[order(m$position), , drop = FALSE]
  if (!nrow(m) || anyDuplicated(m$count_file)) stop("Invalid analysis membership: ", name)
  paths <- file.path(count_dir, m$count_file)
  if (any(!file.exists(paths))) stop("Missing count files:\n", paste(paths[!file.exists(paths)], collapse = "\n"))
  paths
}
