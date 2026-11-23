#!/bin/bash
#SBATCH --job-name=delly
#SBATCH --partition=pibu_el8
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=6
#SBATCH --mem=48G
#SBATCH --time=04:00:00
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=emma.pasnin@students.unibe.ch
#SBATCH --output=logs/delly_%j.out
#SBATCH --error=logs/delly_%j.err

set -euo pipefail

WORKDIR="/data/users/epasnin/CancerGenomics-StructuralVariants"
cd "$WORKDIR"

#input files
BAMDIR="/data/courses/cancergenomics/2026/bam"
TUMOR="$BAMDIR/AD2881.recal.bam"
NORMAL="$BAMDIR/AD2882.recal.bam"

#reference genome
REFDIR="/data/courses/cancergenomics/2026/references"
REF="$REFDIR/Homo_sapiens_assembly38.fasta"

#DELLYcontainer
CONTAINER="/data/courses/cancergenomics/2026/containers/delly.sif"

#Output directory
OUTDIR="/data/users/epasnin/CancerGenomics-StructuralVariants/results/delly"
mkdir -p "$OUTDIR"

#delly analysis
apptainer exec \
    "$CONTAINER" \
    delly sr \
    -g "$REF" \
    -o "$OUTDIR/delly_raw.bcf" \
    "$TUMOR" \
    "$NORMAL"
