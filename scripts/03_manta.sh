#!/bin/bash
#SBATCH --job-name=manta
#SBATCH --partition=pibu_el8
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=6
#SBATCH --mem=48G
#SBATCH --time=02:00:00
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=emma.pasnin@students.unibe.ch
#SBATCH --output=logs/delly_%j.out
#SBATCH --error=logs/delly_%j.err