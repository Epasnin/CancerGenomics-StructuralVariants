library(facets)
library(facetsSuite)

OUTDIR <- "results/facets"

# Load existing FACETS results
facets_output <- readRDS(
    file.path(OUTDIR, "AD2881_facets.rds")
)

# 1. Copy number log ratio plot
pdf(file.path(OUTDIR, "AD2881_cnlr.pdf"),
    width = 16, height = 5)

cnlr_plot(
    facets_output,
    genome = "hg38",
    plotX = FALSE
)

dev.off()

# 2. Allelic imbalance plot
pdf(file.path(OUTDIR, "AD2881_valor.pdf"),
    width = 16, height = 5)

valor_plot(
    facets_output,
    genome = "hg38",
    plotX = FALSE
)

dev.off()

# 3. Integer copy number plot
pdf(file.path(OUTDIR, "AD2881_icn.pdf"),
    width = 16, height = 5)

icn_plot(
    facets_output,
    method = "em",
    genome = "hg38",
    plotX = FALSE
)

dev.off()

cat("FACETS visualization completed.\n")