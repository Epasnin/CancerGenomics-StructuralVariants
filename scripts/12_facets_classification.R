OUTDIR <- "results/facets"

# Load FACETS results
facets_output <- readRDS(
    file.path(OUTDIR, "AD2881_facets.rds")
)

segs <- facets_output$segs

# Restrict analysis to autosomes
segs <- segs[segs$chrom %in% 1:22, ]

# Calculate segment length in base pairs
segs$length_bp <- segs$end - segs$start + 1

# Classify copy number alterations
segs$CN_state <- "Unclassified"

segs$CN_state[which(segs$tcn.em == 0)] <-
    "Homozygous deletion"

segs$CN_state[which(segs$tcn.em == 1)] <-
    "Single-copy loss"

segs$CN_state[which(segs$tcn.em == 2 &
                    segs$lcn.em == 1)] <-
    "Balanced diploid"

segs$CN_state[which(segs$tcn.em == 2 &
                    segs$lcn.em == 0)] <-
    "Copy-neutral LOH"

segs$CN_state[which(segs$tcn.em == 2 &
                    is.na(segs$lcn.em))] <-
    "Diploid - unknown allelic state"

segs$CN_state[which(segs$tcn.em >= 3 &
                    segs$tcn.em < 6)] <-
    "Gain"

segs$CN_state[which(segs$tcn.em >= 6)] <-
    "Amplification"

# Identify loss of heterozygosity separately
segs$LOH <- NA

segs$LOH[which(segs$tcn.em > 0 &
               !is.na(segs$lcn.em))] <-
    segs$lcn.em[which(segs$tcn.em > 0 &
                      !is.na(segs$lcn.em))] == 0

# Extract copy number alterations
altered <- segs[which(segs$tcn.em != 2), ]

# Extract regions with LOH
loh <- segs[which(segs$LOH == TRUE), ]

# Print summary
cat("\n=== COPY NUMBER CLASSIFICATION ===\n")
print(table(segs$CN_state))

cat("\n=== LOH STATUS ===\n")
print(table(segs$LOH, useNA = "always"))

cat("\n=== TOTAL LENGTH PER COPY NUMBER STATE (Mb) ===\n")
print(aggregate(
    length_bp / 1e6 ~ CN_state,
    data = segs,
    FUN = sum
))

cat("\n=== COPY NUMBER ALTERATIONS ===\n")
print(altered[, c("chrom", "start", "end",
                  "tcn.em", "lcn.em", "cf.em",
                  "CN_state", "LOH")])

cat("\n=== LOH REGIONS ===\n")
print(loh[, c("chrom", "start", "end",
              "tcn.em", "lcn.em", "CN_state")])

# Export results
write.table(
    segs,
    file.path(OUTDIR, "AD2881_classified_segments.tsv"),
    sep = "\t", row.names = FALSE, quote = FALSE
)

write.table(
    altered,
    file.path(OUTDIR, "AD2881_CNA_segments.tsv"),
    sep = "\t", row.names = FALSE, quote = FALSE
)

write.table(
    loh,
    file.path(OUTDIR, "AD2881_LOH_segments.tsv"),
    sep = "\t", row.names = FALSE, quote = FALSE
)

cat("\nFACETS classification completed.\n")