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

***results:***:
delly identified 89,605 structural variant candidates from the tumor-normal analysis. the next step is to identify which of these are potential somatic structural variants, rather than variants also present in the normal sample.
### 02_delly_filter.sh 

***input***:
- delly_raw.bcf         # output file from previous step

***output***:
- delly_somatic.bcf     # contains somatic SVs candidates

***results***:
the DELLy somatic filtering reduced the initial 89,605 structural variant candidates to 10 potetional somatic SVs.
DEL	4	Deletions       # DNA segments potentially lost
BND	4	Breakends       # rearrangement breakpoints, potentially involving translocations
INV	2	Inversions      # DNA segments potentially reversed
Total	10	

Variant	                        Type	Tumor GT	Normal GT	FILTER	    Priority
chr1:25,283,643	                INV	    0/1	        0/0	        PASS	    High
chr1:227,894,537	            DEL	    0/0	        0/0	        PASS	    Low
chr2:117,982,086	            DEL	    0/1	        0/0	        PASS	    High
chr9:83,888,038	                INV	    0/1	        0/0	        PASS	    High
chr9:109,523,765	            DEL	    0/1	        0/0	        PASS	    High
chr12:16,754,820	            BND	    0/0	        0/0	        LowQual	    Low
chr18:75,858,051	            DEL	    0/1	        0/0	        PASS	    High
chr19:4,512,571	                BND	    0/0	        0/0	        LowQual	    Low
chr22:10,754,701	            BND	    0/1	        0/0	        PASS	    Medium
chr4_GL000008v2_random:5,286	BND	    0/0	        0/0	        PASS	    Low

- the strongest candidates consist of PASS and 0/1

## step 2: manta
### 03_manta.sh
**MANTA**:
***input***:
1. AD2881.recal.bam	                # Tumor BAM. Identify SVs in the tumor
2. AD2882.recal.bam	                # Normal BAM. Distinguish somatic from shared/germline SVs
3. Homo_sapiens_assembly38.fasta    #Reference FASTA. GRCh38 reference genome

***output***:
1. somaticSV.vcf.gz	            # Somatic SV candidates identified using tumor and normal	Most important for your project
2. diploidSV.vcf.gz	            # Diploid SV calls from the normal sample	Useful for comparison
3. candidateSV.vcf.gz	        # Broader set of SV candidates before somatic classification
4. candidateSmallIndels.vcf.gz	# Candidate small insertions and deletions

***results***:
82 somatic SV records, of which 17 passed quality, 65 were non-PASS records 
- 68 candidates were BND (Breakend) SVs

*quality filtering*: Manta assigns filtering labels to indicate whether an SV meets its quality requirements. ~20% of the somatic candidate records passed filtering.
FILTER	                    Number	Interpretation
PASS	                    17	    Passed applied quality filters
MinSomaticScore	            57	    Insufficient somatic confidence
MaxDepth	                3	    Excessive read depth
MaxDepth;MinSomaticScore	5	    Failed both criteria
Total	82	

the 17 PASS records comprise:
1. BND     14
2. DEL     1
3. DUP     2   # tandem duplications

*breakend rearrangements*:
Breakpoint 1	    Breakpoint 2	                Rearrangement
chr1:25,283,660	    chr1:25,409,849	                Intrachromosomal
chr1:30,680,250	    chr9:129,514,661	            Interchromosomal
chr3:87,558,390	    chr19:4,512,571	                Interchromosomal
chr7:92,552,093	    chr16:64,162,393	            Interchromosomal
chr8:49,041,532	    chr12:16,754,820	            Interchromosomal
chr9:42,001	        chr12_GL877875v1_alt:34,237	    Interchromosomal, involving an alternate contig
chr9:65,285,735	    chr9:65,735,690	                Intrachromosomal
- 6 scomple BND pairs
- 1 unpaired PASS breakend. its listed as interchromosmoal by contig name, but requires caution because one breakpoint lies on an alternative reference contig

*deetions and suplications:
Chromosome	Position	    Type
chr1	    56,719,767	    Tandem duplication
chr2	    60,558,713	    Deletion
chr2	    240,037,850	    Tandem duplication

## Comparison
both DELLY and MANTA was run on the same tumor-normal pair and GRCh38 reference genome. they use related types of sequencing evidence but differ in how they discover, represent and filter structural variants. 

the candidates that are of priority for further analysis are:
Location	                        DELLY	        Manta	    Interpretation
chr1:25,283,643 / 25,283,660	    INV, PASS	    BND, PASS	Breakpoints 17 bp apart
chr12:16,754,820	                BND, LowQual	BND, PASS	Identical breakpoint position
chr19:4,512,571	                    BND, LowQual	BND, PASS	Identical breakpoint position