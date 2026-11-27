#!/bin/bash
#SBATCH --job-name=sv_annotation
#SBATCH --partition=pibu_el8
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=8G
#SBATCH --time=01:00:00
#SBATCH --output=logs/sv_annotation_%j.out
#SBATCH --error=logs/sv_annotation_%j.err

set -euo pipefail

module load BEDTools/2.30.0-GCC-10.3.0
module load BCFtools/1.12-GCC-10.3.0

WORKDIR="/data/users/epasnin/CancerGenomics-StructuralVariants"
cd "$WORKDIR"

GTF="$WORKDIR/references/gencode.v33.primary_assembly.annotation.gtf.gz"
DELLY="$WORKDIR/results/delly/delly_somatic.bcf"
MANTA="$WORKDIR/results/manta/run/results/variants/somaticSV_PASS.vcf.gz"

OUTDIR="$WORKDIR/results/annotation"
mkdir -p "$OUTDIR"

# 1. Convert GTF gene annotations to BED
echo "Preparing gene annotations..."

zcat "$GTF" | awk -F '\t' '
BEGIN {OFS="\t"}
$3 == "gene" {
    split($9, a, "\"")
    id="."; name="."; type="."

    for (i=1; i<length(a); i+=2) {
        if (a[i] ~ /gene_id[[:space:]]*$/)
            id=a[i+1]
        if (a[i] ~ /gene_name[[:space:]]*$/)
            name=a[i+1]
        if (a[i] ~ /gene_type[[:space:]]*$/)
            type=a[i+1]
    }

    print $1, $4-1, $5, name, id, type, $7
}' > "$OUTDIR/genes.bed"

# 2. Extract DELLY variant information
echo "Extracting DELLY variants..."

bcftools query \
    -f '%CHROM\t%POS\t%ID\t%INFO/SVTYPE\t%INFO/END\t%INFO/CHR2\t%INFO/POS2\t%FILTER\n' \
    "$DELLY" > "$OUTDIR/delly_variants.tsv"

# DELLY breakpoints
awk 'BEGIN {FS=OFS="\t"}
{
    print $1,$2-1,$2,$3,$4,$8,"BP1"

    if ($4=="BND" && $6!="." && $7!="." && $7>0)
        print $6,$7-1,$7,$3,$4,$8,"BP2"
    else if ($4!="BND" && $5!="." && $5>0)
        print $1,$5-1,$5,$3,$4,$8,"BP2"
}' "$OUTDIR/delly_variants.tsv" \
    > "$OUTDIR/delly_breakpoints.bed"

# DELLY genomic intervals
awk 'BEGIN {FS=OFS="\t"}
($4=="DEL" || $4=="DUP" || $4=="INV") && $5!="." && $5>$2 {
    print $1,$2-1,$5,$3,$4,$8,"INTERVAL"
}' "$OUTDIR/delly_variants.tsv" \
    > "$OUTDIR/delly_intervals.bed"

# 3. Extract Manta variant information
echo "Extracting Manta variants..."

bcftools query \
    -f '%CHROM\t%POS\t%ID\t%INFO/SVTYPE\t%INFO/END\t%FILTER\n' \
    "$MANTA" > "$OUTDIR/manta_variants.tsv"

# Manta breakpoints
# BND partners are already represented by reciprocal records
awk 'BEGIN {FS=OFS="\t"}
{
    print $1,$2-1,$2,$3,$4,$6,"BP1"

    if ($4!="BND" && $5!="." && $5>0)
        print $1,$5-1,$5,$3,$4,$6,"BP2"
}' "$OUTDIR/manta_variants.tsv" \
    > "$OUTDIR/manta_breakpoints.bed"

# Manta genomic intervals
awk 'BEGIN {FS=OFS="\t"}
($4=="DEL" || $4=="DUP" || $4=="INV") && $5!="." && $5>$2 {
    print $1,$2-1,$5,$3,$4,$6,"INTERVAL"
}' "$OUTDIR/manta_variants.tsv" \
    > "$OUTDIR/manta_intervals.bed"

# 4. Intersect variants with gene annotations
echo "Annotating structural variants..."

for CALLER in delly manta; do
    for REGION in breakpoints intervals; do

        OUTPUT="$OUTDIR/${CALLER}_${REGION}_genes.tsv"

        printf 'SV_CHROM\tSV_START\tSV_END\tSV_ID\tSVTYPE\tFILTER\tREGION\tGENE_CHROM\tGENE_START\tGENE_END\tGENE_NAME\tGENE_ID\tGENE_TYPE\tSTRAND\n' \
            > "$OUTPUT"

        bedtools intersect \
            -a "$OUTDIR/${CALLER}_${REGION}.bed" \
            -b "$OUTDIR/genes.bed" \
            -wa -wb -loj \
            >> "$OUTPUT"

    done
done

# 5. Summary
echo "Number of annotated genes in reference:"
wc -l "$OUTDIR/genes.bed"

echo "Number of extracted breakpoints:"
wc -l "$OUTDIR/"*_breakpoints.bed

echo "Number of extracted intervals:"
wc -l "$OUTDIR/"*_intervals.bed

echo "Annotation completed."
