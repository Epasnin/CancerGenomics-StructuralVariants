# Structural Analysis and Identification of Somatic Changes
this analysis will focus on identifying potentially interesting somatic structure variants (SVs) in a tumor-normal sample pair. 

**goal**: detect structual variants, identify which may be somatic, vizualize intersting cadidates and criticaly evaluate the results

### Background
**Structural Variants**:large-scale genomic alterations—typically 50 base pairs (bp) or larger—in which segments of DNA are deleted, inserted, duplicated, inverted, or rearranged across chromosomes.
- ***deletion***: removal of a DNA segment from the genome, which can eliminate genes or regulatory regions
- ***duplication***: creation of one or more extra copies of a DNA segment, potentially altering gene dosage or expression
- ***inversion***: a DNA segment breaks and reattaches in the reverse orientation in the same position
- ***insertion***: addition of a new DNA sequence, including mobile elements into a site in the genome
- ***translocation***: movement or exchange of DNA segments between different chromosomes or diferent location on the same chromsome

### Data
- AD2881        # tumor sample
- AD2882        # normal sample
The samples AD2881 and AD2882 are primary tongue tumor and paired adjacent tongue tissue normal, from a clinically early stage (T2N0M0) tongue cancer patient

## Step 1: delly
### 01_delly.sh
**DELLY**:

***input***:
1. AD2881_recal.bam     # tumor sample bam
2. AD2882_recal.bam     # normal sample bam
3. REf                  # reference genome

***output***:
1. delly_raw.bcf        # contains structural variant candidates that have not been clasified or filteres as somatic variants yet

### 03_delly_filter.sh 

## step 2: manta
### 03_manta.sh
**MANTA**:

