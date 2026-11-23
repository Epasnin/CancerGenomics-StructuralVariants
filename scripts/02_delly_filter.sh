#!/bin/bash
#SBATCH --job-name=delly_filter
#SBATCH --partition=pibu_el8
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=4G
#SBATCH --time=00:30:00
#SBATCH --output=logs/delly_filter_%j.out
#SBATCH --error=logs/delly_filter_%j.err

set -euo pipefail

WORKDIR="/data/users/epasnin/CancerGenomics-StructuralVariants"
cd "$WORKDIR"

# DELLY container
CONTAINER="/data/courses/cancergenomics/2026/containers/delly.sif"

# Input and output
INPUT="$WORKDIR/results/delly/delly_raw.bcf"
OUTPUT="$WORKDIR/results/delly/delly_somatic.bcf"
SAMPLES="$WORKDIR/samples.tsv"

# Check input files
for FILE in "$CONTAINER" "$INPUT" "$SAMPLES"; do
    if [[ ! -f "$FILE" ]]; then
        echo "ERROR: Missing file: $FILE"
        exit 1
    fi
done

# Somatic structural variant filtering
apptainer exec "$CONTAINER" \
    delly filter \
    -f somatic \
    -s "$SAMPLES" \
    -o "$OUTPUT" \
    "$INPUT"

echo "DELLY somatic filtering completed."
