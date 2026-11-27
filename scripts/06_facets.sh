#!/bin/bash
#SBATCH --job-name=facets
#SBATCH --partition=pibu_el8
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --mem=32G
#SBATCH --time=04:00:00
#SBATCH --output=logs/facets_%j.out
#SBATCH --error=logs/facets_%j.err

set -euo pipefail

WORKDIR="/data/users/epasnin/CancerGenomics-StructuralVariants"
cd "$WORKDIR"

# Input file
INPUT="/data/courses/cancergenomics/2026/facets/AD2881__AD2882.snp_pileup.gz"

# Container
CONTAINER="/data/courses/cancergenomics/2026/containers/facets-suite-dev.img"

# Output directory
OUTPUT_DIR="$WORKDIR/results/facets"
mkdir -p "$OUTPUT_DIR"

# Run FACETS analysis
apptainer exec "$CONTAINER" \
    Rscript "$WORKDIR/scripts/07_facets.R" \
    "$INPUT" \
    "$OUTPUT_DIR"

echo "FACETS analysis completed."
