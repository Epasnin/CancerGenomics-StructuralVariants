#!/bin/bash
#SBATCH --job-name=facets_summary
#SBATCH --partition=pibu_el8
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=8G
#SBATCH --time=00:30:00
#SBATCH --output=logs/facets_summary_%j.out
#SBATCH --error=logs/facets_summary_%j.err

set -euo pipefail

WORKDIR="/data/users/epasnin/CancerGenomics-StructuralVariants"
cd "$WORKDIR"

CONTAINER="/data/courses/cancergenomics/2026/containers/facets-suite-dev.img"

apptainer exec "$CONTAINER" \
    Rscript scripts/10_facets_summary.R
