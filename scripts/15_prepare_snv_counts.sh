#!/bin/bash
#SBATCH --job-name=snv_counts
#SBATCH --partition=pibu_el8
#SBATCH --cpus-per-task=1
#SBATCH --mem=4G
#SBATCH --time=00:15:00
#SBATCH --output=logs/snv_counts_%j.out
#SBATCH --error=logs/snv_counts_%j.err

set -euo pipefail
cd /data/users/epasnin/CancerGenomics-StructuralVariants
module load BCFtools/1.12-GCC-10.3.0

VCF="/data/courses/cancergenomics/2026/VEP/input/Panagiotis_Chouvardas_2026/AD2881.PASS.vcf.gz"
OUT="results/clonality/AD2881_snv_counts.tsv"
mkdir -p results/clonality

# Extract PASS biallelic SNVs and calculate tumor VAF from allele depths
bcftools view -f PASS -m2 -M2 -v snps "$VCF" -Ou \
| bcftools query -s AD2881 -f '%CHROM\t%POS\t%REF\t%ALT[\t%AD\t%AF\t%DP]\n' \
| awk -F '\t' '
BEGIN {
    OFS="\t"
    print "CHROM","POS","REF","ALT","REF_COUNT","ALT_COUNT","VAF","AF","DP"
}
$3~/^[ACGT]$/ && $4~/^[ACGT]$/ {
    n=split($5,ad,",")
    if (n==2 && ad[1]~/^[0-9]+$/ && ad[2]~/^[0-9]+$/ && ad[2]>0)
        print $1,$2,$3,$4,ad[1],ad[2],ad[2]/(ad[1]+ad[2]),$6,$7
}' > "$OUT"

# Quality control
head -n 6 "$OUT" | column -t -s $'\t'
awk -F '\t' 'NR>1 {
    sum+=$7; n++
    if (n==1 || $7<min) min=$7
    if (n==1 || $7>max) max=$7
}
END {
    if (!n) exit 1
    print "Total SNVs:",n,"\nMin VAF:",min,"\nMax VAF:",max,"\nMean VAF:",sum/n
}' "$OUT"