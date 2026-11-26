#!/bin/bash
#SBATCH --job-name=extract_igv
#SBATCH --partition=pibu_el8
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --mem=16G
#SBATCH --time=02:00:00
#SBATCH --output=logs/extract_igv_%j.out
#SBATCH --error=logs/extract_igv_%j.err

set -euo pipefail

WORKDIR="/data/users/epasnin/CancerGenomics-StructuralVariants"
BAMDIR="/data/courses/cancergenomics/2026/bam"
OUTDIR="$WORKDIR/results/igv"

mkdir -p "$OUTDIR"
cd "$WORKDIR"

module load SAMtools/1.13-GCC-10.3.0

# Regions around selected structural variant breakpoints
REGIONS=(
    "chr1:25278000-25415000"
    "chr8:49036000-49047000"
    "chr12:16749000-16760000"
    "chr3:87553000-87564000"
    "chr19:4507000-4518000"
)

for SAMPLE in AD2881 AD2882; do

    echo "Extracting $SAMPLE"

    samtools view \
        -@ 4 \
        -b \
        -o "$OUTDIR/${SAMPLE}_IGV.bam" \
        "$BAMDIR/${SAMPLE}.recal.bam" \
        "${REGIONS[@]}"

    samtools index \
        -@ 4 \
        "$OUTDIR/${SAMPLE}_IGV.bam"

    echo "Completed $SAMPLE"

done

echo "All IGV BAM files created."
