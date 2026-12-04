#!/bin/bash
#SBATCH --job-name=facets_annotation
#SBATCH --partition=pibu_el8
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=8G
#SBATCH --time=00:30:00
#SBATCH --output=logs/facets_annotation_%j.out
#SBATCH --error=logs/facets_annotation_%j.err

set -euo pipefail

WORKDIR="/data/users/epasnin/CancerGenomics-StructuralVariants"

cd "$WORKDIR"

module load BEDTools/2.30.0-GCC-10.3.0

# Input files
SEGMENTS="$WORKDIR/results/facets/AD2881_classified_segments.tsv"
GENES="$WORKDIR/results/annotation/genes.bed"

# Output directory
OUTDIR="$WORKDIR/results/facets/annotation"

mkdir -p "$OUTDIR"

# Check input files
for FILE in "$SEGMENTS" "$GENES"; do
    if [[ ! -s "$FILE" ]]; then
        echo "ERROR: Missing or empty file: $FILE"
        exit 1
    fi
done

# Convert altered FACETS segments to BED format
# Include copy number alterations and LOH

awk -F '\t' '
BEGIN {OFS="\t"}

NR==1 {
    for (i=1; i<=NF; i++) {
        col[$i]=i
    }
    next
}

{
    tcn=$(col["tcn.em"])
    lcn=$(col["lcn.em"])
    loh=$(col["LOH"])

    if ((tcn!="NA" && tcn!=2) || loh=="TRUE") {

        print "chr"$(col["chrom"]),
              $(col["start"])-1,
              $(col["end"]),
              $(col["seg"]),
              tcn,
              lcn,
              $(col["cf.em"]),
              $(col["CN_state"]),
              loh
    }
}
' "$SEGMENTS" > "$OUTDIR/altered_segments.bed"

# Intersect altered segments with annotated genes

bedtools intersect \
    -a "$OUTDIR/altered_segments.bed" \
    -b "$GENES" \
    -wo \
    > "$OUTDIR/segment_gene_overlaps.tmp"

# Add column names and calculate gene overlap fraction

printf 'CN_CHROM\tCN_START\tCN_END\tSEGMENT\tTCN\tLCN\tCF\tCN_STATE\tLOH\tGENE_CHROM\tGENE_START\tGENE_END\tGENE_NAME\tGENE_ID\tGENE_TYPE\tSTRAND\tOVERLAP_BP\tGENE_FRACTION\n' \
    > "$OUTDIR/AD2881_CNA_genes.tsv"

awk -F '\t' '
BEGIN {OFS="\t"}
{
    gene_length=$12-$11

    if (gene_length>0) {
        print $0, $17/gene_length
    }
}
' "$OUTDIR/segment_gene_overlaps.tmp" \
    >> "$OUTDIR/AD2881_CNA_genes.tsv"

# Extract protein-coding genes

awk -F '\t' '
NR==1 || $15=="protein_coding"
' "$OUTDIR/AD2881_CNA_genes.tsv" \
    > "$OUTDIR/AD2881_protein_coding_CNA_genes.tsv"

# Extract genes affected by homozygous deletions

awk -F '\t' '
NR==1 || $5==0
' "$OUTDIR/AD2881_CNA_genes.tsv" \
    > "$OUTDIR/AD2881_homozygous_deletion_genes.tsv"

# Extract genes affected by LOH

awk -F '\t' '
NR==1 || $9=="TRUE"
' "$OUTDIR/AD2881_CNA_genes.tsv" \
    > "$OUTDIR/AD2881_LOH_genes.tsv"

# Extract genes affected by copy number gains

awk -F '\t' '
NR==1 || $5>=3
' "$OUTDIR/AD2881_CNA_genes.tsv" \
    > "$OUTDIR/AD2881_gain_genes.tsv"

# Extract genes affected by single-copy losses

awk -F '\t' '
NR==1 || $5==1
' "$OUTDIR/AD2881_CNA_genes.tsv" \
    > "$OUTDIR/AD2881_single_copy_loss_genes.tsv"

rm "$OUTDIR/segment_gene_overlaps.tmp"

# Summary of unique affected genes

echo "=== UNIQUE AFFECTED GENES ==="

for FILE in "$OUTDIR"/*.tsv; do

    echo "$(basename "$FILE")"

    tail -n +2 "$FILE" \
        | cut -f14 \
        | sort -u \
        | wc -l

done

echo ""
echo "FACETS gene annotation completed."