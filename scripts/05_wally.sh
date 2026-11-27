#!/bin/bash
#SBATCH --job-name=wally
#SBATCH --partition=pibu_el8
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --mem=16G
#SBATCH --time=02:00:00
#SBATCH --output=logs/wally_%j.out
#SBATCH --error=logs/wally_%j.err

set -euo pipefail

WORKDIR="/data/users/epasnin/CancerGenomics-StructuralVariants"
cd "$WORKDIR"

# Input BAM files
BAMDIR="/data/courses/cancergenomics/2026/bam"
TUMOR="$BAMDIR/AD2881.recal.bam"
NORMAL="$BAMDIR/AD2882.recal.bam"

# Reference genome
REF="/data/courses/cancergenomics/2026/references/Homo_sapiens_assembly38.fasta"

# Container
CONTAINER="/data/courses/cancergenomics/2026/containers/wally.sif"

# Output directory
OUTPUT_DIR="$WORKDIR/results/wally"
mkdir -p "$OUTPUT_DIR"
cd "$OUTPUT_DIR"

# Selected breakpoint regions from DELLY and Manta
REGIONS=(
    "chr1:25283300-25284000"
    "chr1:25409500-25410200"
    "chr8:49041200-49041900"
    "chr12:16754500-16755200"
    "chr3:87558000-87558700"
    "chr19:4512200-4512900"
)

# Visualize each breakpoint
for REGION in "${REGIONS[@]}"; do

    echo "Visualizing $REGION"

    apptainer exec "$CONTAINER" \
        wally region \
        -g "$REF" \
        -r "$REGION" \
        -p \
        -u \
        -c \
        -q 20 \
        -x 2000 \
        -y 0 \
        "$TUMOR" \
        "$NORMAL"

done

echo "Wally visualization completed."
