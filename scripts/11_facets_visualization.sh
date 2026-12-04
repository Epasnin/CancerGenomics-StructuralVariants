#!/bin/bash
#SBATCH --job-name=facets_visualization
#SBATCH --partition=pibu_el8
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=8G
#SBATCH --time=01:00:00
#SBATCH --output=logs/facets_visualization_%j.out
#SBATCH --error=logs/facets_visualization_%j.err

set -euo pipefail

WORKDIR="/data/users/epasnin/CancerGenomics-StructuralVariants"
CONTAINER="/data/courses/cancergenomics/2026/containers/facets-suite-dev.img"

cd "$WORKDIR"

apptainer exec "$CONTAINER" \
    Rscript scripts/11_facets_visualization.R