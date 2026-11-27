library(facets)
library(facetsSuite)

OUTDIR <- "results/facets"

# Load previously calculated FACETS results
facets_output <- readRDS(
    file.path(OUTDIR, "AD2881_facets.rds")
)

# 1. Tumor properties
cat("\n=== TUMOR PURITY ===\n")
print(facets_output$purity)

cat("\n=== TUMOR PLOIDY ===\n")
print(facets_output$ploidy)

cat("\n=== DIPLOID BASELINE ===\n")
print(facets_output$diplogr)

# 2. Quality assessment
cat("\n=== QUALITY FLAGS ===\n")
print(facets_output$flags)

cat("\n=== EM FLAGS ===\n")
print(facets_output$em_flags)

cat("\n=== LOG-LIKELIHOOD ===\n")
print(facets_output$loglik)

# 3. Inspect segments
cat("\n=== NUMBER OF SEGMENTS ===\n")
print(nrow(facets_output$segs))

cat("\n=== SEGMENT COLUMN NAMES ===\n")
print(colnames(facets_output$segs))

cat("\n=== FIRST SIX SEGMENTS ===\n")
print(head(facets_output$segs))

# 4. Export segments
write.table(
    facets_output$segs,
    file = file.path(OUTDIR, "AD2881_segments.tsv"),
    sep = "\t",
    row.names = FALSE,
    quote = FALSE
)

cat("\nFACETS summary completed.\n")
