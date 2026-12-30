#!/bin/bash
#SBATCH --job-name=pyclone_inference
#SBATCH --partition=pibu_el8
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4
#SBATCH --mem=16G
#SBATCH --time=04:00:00
#SBATCH --output=logs/pyclone_inference_%j.out
#SBATCH --error=logs/pyclone_inference_%j.err

set -euo pipefail

cd /data/users/epasnin/CancerGenomics-StructuralVariants
module load Anaconda3/2022.05

ENV="$HOME/.conda/envs/pyclone-vi"
OUTDIR="results/clonality"
INPUT="$OUTDIR/AD2881_pyclone_input.tsv"
MODEL="$OUTDIR/AD2881_pyclone_model.h5"
RESULTS="$OUTDIR/AD2881_pyclone_results.tsv"

# Fit PyClone-VI model
"$ENV/bin/python" "$ENV/bin/pyclone-vi" fit \
    -i "$INPUT" \
    -o "$MODEL" \
    -c 20 \
    -d beta-binomial \
    -g 100 \
    -r 10 \
    -t "$SLURM_CPUS_PER_TASK" \
    --seed 100

# Export mutation-level results
"$ENV/bin/python" "$ENV/bin/pyclone-vi" write-results-file \
    -i "$MODEL" \
    -o "$RESULTS"

echo "PyClone-VI analysis completed."