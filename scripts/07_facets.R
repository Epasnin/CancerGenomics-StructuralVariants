library(facets)
library(facetsSuite)

# Command-line arguments
args <- commandArgs(trailingOnly = TRUE)

input_file <- args[1]
output_dir <- args[2]

dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

# 1. Read SNP pileup
cat("Reading SNP pileup...\n")

read_counts <- read_snp_matrix(input_file)

# 2. Run FACETS
cat("Running FACETS...\n")

facets_output <- run_facets(
    read_counts = read_counts,
    cval = 100,
    genome = "hg38",
    seed = 100
)

# 3. Save complete FACETS output
saveRDS(
    facets_output,
    file.path(output_dir, "AD2881_facets.rds")
)

# 4. Inspect output structure
capture.output(
    str(facets_output, max.level = 2),
    file = file.path(output_dir, "AD2881_facets_structure.txt")
)

cat("\nFACETS output components:\n")
print(names(facets_output))

cat("\nFACETS analysis completed.\n")
