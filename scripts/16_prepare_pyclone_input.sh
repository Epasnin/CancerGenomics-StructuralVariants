#!/bin/bash
#SBATCH --job-name=pyclone_input
#SBATCH --partition=pibu_el8
#SBATCH --cpus-per-task=1
#SBATCH --mem=4G
#SBATCH --time=00:15:00
#SBATCH --output=logs/pyclone_input_%j.out
#SBATCH --error=logs/pyclone_input_%j.err

set -euo pipefail
cd /data/users/epasnin/CancerGenomics-StructuralVariants
module load BEDTools/2.30.0-GCC-10.3.0

DIR="results/clonality"
CN="results/integration/facets_all_segments.bed"

# Convert autosomal SNVs to BED coordinates
awk -F '\t' 'BEGIN {OFS="\t"}
NR>1 && $1~/^chr([1-9]|1[0-9]|2[0-2])$/ {
    print $1,$2-1,$2,$1":"$2":"$3">"$4,$5,$6,$7
}' "$DIR/AD2881_snv_counts.tsv" > "$DIR/AD2881_snvs.bed"

# Assign FACETS copy numbers to SNVs
bedtools intersect -a "$DIR/AD2881_snvs.bed" -b "$CN" -wao \
    > "$DIR/AD2881_snv_cn_overlaps.tsv"

# Prepare PyClone-VI input and summarize exclusions
awk -F '\t' '
BEGIN {
    OFS="\t"
    print "mutation_id","sample_id","ref_counts","alt_counts",
          "normal_cn","major_cn","minor_cn","tumour_content"
}
{
    tcn=$12; lcn=$13; cf=$14
    if ($17==0) {excluded["No FACETS overlap"]++; next}
    if (tcn!~/^[0-9]+$/ || lcn!~/^[0-9]+$/ || lcn>tcn/2) {
        excluded["Invalid or missing CN"]++; next
    }
    if (tcn==0) {excluded["Homozygous deletion"]++; next}
    if (!(tcn==2 && lcn==1) &&
        (cf=="NA" || cf<0.27 || cf>0.33)) {
        excluded["Potentially subclonal or uncertain CNA"]++; next
    }
    print $4,"AD2881",$5,$6,2,tcn-lcn,lcn,0.30
    retained++
}
END {
    for (i in excluded) print i":",excluded[i] > "/dev/stderr"
    print "Retained SNVs:",retained+0 > "/dev/stderr"
    if (!retained) exit 1
}' "$DIR/AD2881_snv_cn_overlaps.tsv" > "$DIR/AD2881_pyclone_input.tsv"

head -n 6 "$DIR/AD2881_pyclone_input.tsv" | column -t -s $'\t'
echo "Autosomal SNVs: $(wc -l < "$DIR/AD2881_snvs.bed")"