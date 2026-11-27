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

## IGV Comparison
both DELLY and MANTA was run on the same tumor-normal pair and GRCh38 reference genome. they use related types of sequencing evidence but differ in how they discover, represent and filter structural variants. 

the candidates that are of priority for further analysis are:
Location	                        DELLY	        Manta	    Interpretation
chr1:25,283,643 / 25,283,660	    INV, PASS	    BND, PASS	Breakpoints 17 bp apart
chr12:16,754,820	                BND, LowQual	BND, PASS	Identical breakpoint position
chr19:4,512,571	                    BND, LowQual	BND, PASS	Identical breakpoint position

## WALLY comparision
Wally v0.9.2 was used to visualize the sequencing alignments surrounding six breakpoints associated with three candidate structural rearrangements identified by DELLY and Manta. Tumor and matched normal samples were visualized simultaneously, including paired-end reads, supplementary alignments and clipped reads, using a minimum mapping quality of 20.

The chromosome 1 rearrangement showed the clearest visual differences between the tumor and normal samples. Clusters of coloured alignments were observed in the tumor at both predicted breakpoint regions, without comparable clusters in the normal sample. This pattern is consistent with a potential somatic rearrangement.

The candidate interchromosomal rearrangements between chromosomes 3 and 19 and chromosomes 8 and 12 showed less readily interpretable alignment patterns and require further investigation.

Visual inspection alone does not confirm the predicted structural variants. Quantitative assessment of discordant read pairs, split-read support and breakpoint orientation is required.

the candidates that are of priority for further analysis are:
Location	                        DELLY	        Manta	    Interpretation                  
1. chr1:25,283,643 / 25,283,660	    INV, PASS	    BND, PASS	Breakpoints 17 bp apart         
2. chr12:16,754,820	                BND, LowQual	BND, PASS	Identical breakpoint position   
3. chr19:4,512,571	                    BND, LowQual	BND, PASS	Identical breakpoint position

### Quantitative assessment of structural variant support
Paired-read (PR) and split-read (SR) support was extracted from the Manta PASS-filtered VCF using BCFtools. Reciprocal breakend records were grouped to avoid double-counting rearrangement junctions.

The chromosome 1 rearrangement had the highest somatic score (49), with seven alternative-supporting read pairs in the tumor and none in the matched normal sample. Split-read support was not reported. This candidate was particularly interesting due to nearby breakpoint agreement between DELLY and Manta and the differences observed in the Wally visualizations.

The chr3–chr19 and chr8–chr12 rearrangements had somatic scores of 44 and 40, respectively. Both candidates were supported by discordant read pairs and split reads in the tumor, with no alternative read support reported in the normal sample.

However, alternative split-read support was also observed in the normal sample for some other PASS-filtered variants, particularly the chromosome 2 deletion. This highlights the importance of additional variant prioritization beyond automated quality filtering.

The three selected rearrangements were therefore prioritized for further investigation of their genomic locations and potential biological significance.

### Cross-caller comparison of structural variants

Complete breakpoint coordinates, connection orientations, filtering status and sample-specific read support were extracted from the DELLY somatic BCF and compared with the Manta PASS-filtered VCF.

Three concordant rearrangement junctions were identified:

- **Chromosome 1 inversion-like rearrangement:** Both callers identified compatible breakpoint connections, with coordinate differences of 17 bp and 71 bp. DELLY and Manta reported eight and seven alternative-supporting read pairs, respectively, in the tumor sample. Neither caller reported alternative paired-read support in the normal sample. Both variants passed their respective quality filters.

- **chr3–chr19 rearrangement:** Identical breakpoint coordinates were identified by both callers. Both reported three alternative-supporting read pairs and five alternative-supporting split/junction reads in the tumor, with no alternative support in the normal sample.

- **chr8–chr12 rearrangement:** Identical breakpoint coordinates were identified by both callers. Both reported four alternative-supporting read pairs and five alternative-supporting split/junction reads in the tumor, with no alternative support in the normal sample.

Interestingly, the two interchromosomal rearrangements passed Manta's somatic filtering but were classified as LowQual and assigned reference genotypes by DELLY, despite concordant breakpoint coordinates and alternative read-support counts. This illustrates differences in variant genotyping and filtering between structural variant callers.

The chromosome 1 rearrangement was prioritized as the strongest cross-caller candidate, while the two interchromosomal rearrangements were retained for further biological investigation.

Cross-caller concordance increases confidence in the predicted rearrangement junctions but does not constitute independent experimental validation, as both tools analyzed the same sequencing data.

### Structural variant gene annotation
Structural variants identified by DELLY and Manta were annotated using GENCODE v33 (GRCh38, Ensembl 99). Gene coordinates were extracted from the GTF annotation file and converted to BED format. BEDTools was used to identify overlaps between predicted structural variant breakpoints, genomic intervals and annotated genes.

Breakpoint and interval annotations were performed separately to distinguish potential direct gene disruption from genes located within rearranged genomic regions.

The concordant chromosome 1 inversion-like rearrangement overlapped the protein-coding genes RSRP1, RHD and RHCE at its predicted breakpoints. TMEM50A was additionally identified within the DELLY inversion interval.

The concordant chromosome 3–19 rearrangement overlapped PLIN4, whereas the chromosome 8–12 rearrangement overlapped the long non-coding RNA AC007529.2.

Additional potentially interesting variants included a chromosome 1 deletion overlapping WNT9A and a chromosome 9 inversion containing several genes associated with cellular signalling, gene regulation and genome stability, including NTRK2, HNRNPK and RMI1.

These findings provide candidates for further biological investigation. However, gene overlap alone does not establish functional disruption, altered expression, pathogenicity or a causal role in cancer.

### Additional cross-caller comparison following gene annotation
Following gene annotation, the unfiltered Manta somatic structural variant output was examined for two additional biologically interesting DELLY calls.

A 95.6 kb deletion on chromosome 1 encompassing the entire WNT9A gene was detected by both callers, with breakpoint coordinates differing by only 2 bp at the second breakpoint. Both callers reported two supporting read pairs and five supporting split or junction reads in the tumor, with no corresponding alternate read support in the matched normal. However, Manta classified the variant as MaxDepth, and DELLY assigned a reference tumor genotype despite the supporting reads. Consequently, the deletion remains a candidate requiring further investigation.

A second concordant rearrangement was identified on chromosome 9, spanning approximately 1.95 Mb. DELLY classified this rearrangement as an inversion, whereas Manta represented it as reciprocal breakends. The predicted breakpoints differed by 25 and 62 bp, respectively. The interval contained several biologically interesting genes, including NTRK2, HNRNPK and RMI1, while one breakpoint overlapped KIF27. Manta classified the rearrangement as MinSomaticScore.

In total, five concordant rearrangements were identified through manual comparison, including variants that failed filtering in one caller. Only one rearrangement passed filtering in both callers. These results highlight the importance of examining caller-specific filtering criteria rather than relying exclusively on PASS variants when comparing structural variant detection tools.
## step 3: copy number analysis
**purity**: the proportion of cancer cells ina. tumor sampke compared to non-cancerous cell in the tumor environment
**poidy**: ht enumber of complete sets of chromsomes in a cell or organism

## 05_facets.sh
