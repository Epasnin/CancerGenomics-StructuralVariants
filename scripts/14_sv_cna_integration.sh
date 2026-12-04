#!/bin/bash
#SBATCH --job-name=sv_cna_integration
#SBATCH --partition=pibu_el8
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=8G
#SBATCH --time=00:30:00
#SBATCH --output=logs/sv_cna_integration_%j.out
#SBATCH --error=logs/sv_cna_integration_%j.err

set -euo pipefail

WORKDIR="/data/users/epasnin/CancerGenomics-StructuralVariants"

cd "$WORKDIR"

module load BEDTools/2.30.0-GCC-10.3.0

# Input files
FACETS="$WORKDIR/results/facets/AD2881_classified_segments.tsv"
SV_DIR="$WORKDIR/results/annotation"

# Output directory
OUTDIR="$WORKDIR/results/integration"

mkdir -p "$OUTDIR"

# Check input files
for FILE in \
    "$FACETS" \
    "$SV_DIR/delly_breakpoints.bed" \
    "$SV_DIR/delly_intervals.bed" \
    "$SV_DIR/manta_breakpoints.bed" \
    "$SV_DIR/manta_intervals.bed"
do
    if [[ ! -s "$FILE" ]]; then
        echo "ERROR: Missing or empty file: $FILE"
        exit 1
    fi
done

# Check SV BED column structure
for FILE in "$SV_DIR"/{delly,manta}_{breakpoints,intervals}.bed
do
    awk -F '\t' '
    NF != 7 {
        print "ERROR: Expected seven columns in", FILENAME
        exit 1
    }
    ' "$FILE"
done

# Convert all FACETS segments to BED format
# Retain balanced diploid and altered segments

awk -F '\t' '
BEGIN {OFS="\t"}

NR==1 {
    for (i=1; i<=NF; i++) {
        col[$i]=i
    }
    next
}

{
    print "chr"$(col["chrom"]),
          $(col["start"])-1,
          $(col["end"]),
          $(col["seg"]),
          $(col["tcn.em"]),
          $(col["lcn.em"]),
          $(col["cf.em"]),
          $(col["CN_state"]),
          $(col["LOH"])
}
' "$FACETS" > "$OUTDIR/facets_all_segments.bed"

# Compare DELLY and Manta calls against FACETS

for CALLER in delly manta; do

    for REGION in breakpoints intervals; do

        INPUT="$SV_DIR/${CALLER}_${REGION}.bed"

        OUTPUT="$OUTDIR/${CALLER}_${REGION}_facets.tsv"

        echo "Integrating $CALLER $REGION"

        # Add column names
        printf 'SV_CHROM\tSV_START\tSV_END\tSV_ID\tSVTYPE\tFILTER\tREGION\tCN_CHROM\tCN_START\tCN_END\tSEGMENT\tTCN\tLCN\tCF\tCN_STATE\tLOH\tOVERLAP_BP\tSV_FRACTION\n' \
            > "$OUTPUT"

        # Retain SVs without overlapping FACETS segments
        bedtools intersect \
            -a "$INPUT" \
            -b "$OUTDIR/facets_all_segments.bed" \
            -wao \
        | awk -F '\t' '
        BEGIN {OFS="\t"}
        {
            sv_length=$3-$2

            if (sv_length>0) {
                print $0, $17/sv_length
            } else {
                print $0, "NA"
            }
        }
        ' >> "$OUTPUT"

    done

done

# Summarize results
echo ""
echo "=== INTEGRATION SUMMARY ==="

for FILE in "$OUTDIR"/*_facets.tsv; do

    echo ""
    echo "=== $(basename "$FILE") ==="

    awk -F '\t' '
    BEGIN {OFS="\t"}
    NR>1 {
        if ($17==0) {
            print $5, "No overlapping segment"
        } else {
            print $5, $15
        }
    }
    ' "$FILE" | sort | uniq -c

done

echo ""
echo "SV and FACETS integration completed."