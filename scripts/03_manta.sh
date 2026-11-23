#!/bin/bash
#SBATCH --job-name=manta
#SBATCH --partition=pibu_el8
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=6
#SBATCH --mem=48G
#SBATCH --time=04:00:00
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=emma.pasnin@students.unibe.ch
#SBATCH --output=logs/manta_%j.out
#SBATCH --error=logs/manta_%j.err

set -euo pipefail

WORKDIR="/data/users/epasnin/CancerGenomics-StructuralVariants"
cd "$WORKDIR"

# input files
BAMDIR="/data/courses/cancergenomics/2026/bam"
TUMOR="$BAMDIR/AD2881.recal.bam"
NORMAL="$BAMDIR/AD2882.recal.bam"

# reference genome
REF="/data/courses/cancergenomics/2026/references/Homo_sapiens_assembly38.fasta"

# container
CONTAINER="/data/courses/cancergenomics/2026/containers/manta_1.6.0.sif"

# output directory
OUTDIR="$WORKDIR/results/manta"
mkdir -p "$OUTDIR"

# Configure Manta
apptainer exec "$CONTAINER" configManta.py \
    --tumorBam "$TUMOR" \
    --normalBam "$NORMAL" \
    --referenceFasta "$REF" \
    --runDir "$OUTDIR/run"

# Run Manta
apptainer exec "$CONTAINER" \
    python2 "$OUTDIR/run/runWorkflow.py" \
    -m local \
    -j "$SLURM_CPUS_PER_TASK"