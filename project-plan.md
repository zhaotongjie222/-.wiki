# Project Plan: Adaptive Mechanisms of Enterococcus faecium E745 During Growth in Human Serum

________________________________________

## Summary

This analysis plan outlines a standardized, reproducible workflow to replicate and validate the core findings of the original study, which combined RNA sequencing (RNA-seq) and transposon mutant library sequencing (Tn-seq) to identify fitness determinants of vancomycin-resistant Enterococcus faecium (VRE) E745 during growth in human serum. The plan leverages raw sequencing data deposited in the European Nucleotide Archive (ENA) under project accession PRJEB19025, and strictly aligns with the experimental design, statistical thresholds, and analytical methods of the original publication. The ultimate goal is to characterize the metabolic and genetic adaptive mechanisms that enable E. faecium E745 to survive and proliferate in human serum, a critical step in the pathogenesis of hospital-acquired enterococcal bloodstream infections.

________________________________________

## 1. Project Background & Core Objectives

### 1.1 Background

E. faecium is a commensal of the human gastrointestinal tract and a leading cause of multidrug-resistant hospital-acquired infections in immunocompromised patients. Clade A-1 epidemic strains, including the vancomycin-resistant clinical isolate E745, are the primary cause of enterococcal bacteremia, which is associated with high morbidity and mortality due to limited treatment options. To cause bloodstream infections, E. faecium must adapt to the nutrient-poor, immune-competent environment of human serum, yet the genetic and metabolic mechanisms underlying this adaptation were not fully characterized prior to the original study.

The original study addressed this gap using two complementary high-throughput functional genomics approaches:

1. RNA-seq: To profile genome-wide transcriptional changes of E. faecium E745 during exponential growth in rich medium (Brain Heart Infusion, BHI) versus human serum.  
2. Tn-seq: To perform genome-wide screening of a mariner-based transposon mutant library to identify genes conditionally essential for growth in human serum.  

Key original findings included the critical role of de novo nucleotide biosynthesis and carbohydrate metabolism (via phosphotransferase system, PTS) in serum adaptation and virulence, validated via in vitro growth assays and an in vivo zebrafish infection model.

### 1.2 Core Objectives

**Primary Objective**

Replicate the core findings of the original study via reanalysis of PRJEB19025 sequencing data, and identify genes that are transcriptionally responsive and functionally required for E. faecium E745 growth in human serum.

**Secondary Objectives**

1. Validate the essentiality of purine/pyrimidine biosynthesis and carbohydrate metabolism pathways for serum adaptation.  
2. Cross-validate the overlap between genes significantly upregulated in serum (RNA-seq) and genes required for serum fitness (Tn-seq).  
3. Characterize the contribution of plasmid-encoded genes to serum growth, as 8 of the 37 identified fitness determinants were located on the 6 plasmids of E745.  
4. Generate a fully documented, open-source, reproducible bioinformatics workflow for future functional genomics studies of E. faecium and other Gram-positive pathogens.  

________________________________________

## 2. Study Design & Experimental Context

This analysis strictly follows the experimental design of the original study to ensure direct comparability of results:

- Strain: E. faecium E745, a vanA-type vancomycin-resistant, ampicillin-resistant clinical isolate belonging to the epidemic clade A-1, with a closed 2,765,010 nt chromosome and 6 plasmids (9.3 kbp to 223.7 kbp).  

- Experimental Conditions:  
  - Control: Exponential growth in BHI rich medium.  
  - Treatment: Growth in heat-inactivated human serum (primary analysis, as in the original study; native human serum for supplementary comparison).  

- Sequencing Datasets: Whole-genome sequencing (WGS), strand-specific RNA-seq (3 biological replicates per condition), and Tn-seq (8 biological replicates per condition).  

________________________________________

## 3. Task Breakdown, Workflow & Timeline

| Phase | Core Task | Estimated Timeline |
|------|----------|------------------|
| 1 | Data Acquisition, Quality Control & Preprocessing | 3–5 days |
| 2 | Reference Genome Curation, Assembly & Functional Annotation | 5–7 days |
| 3 | RNA-seq Differential Expression & Functional Enrichment Analysis | 7–10 days |
| 4 | Tn-seq Fitness Determinant Identification & Statistical Analysis | 10–14 days |
| 5 | Multi-omics Integration, Validation & Final Reporting | 5–7 days |

---

### 3.1 Phase 1: Data Acquisition, Quality Control & Preprocessing

**Raw Data Quality Assessment:**  
Perform comprehensive quality control using FastQC and aggregate results into a unified report with MultiQC. Key metrics include per-base sequence quality, adapter contamination, GC content distribution, sequence duplication levels, and overrepresented sequences.

**Data Preprocessing & Trimming:**

- For RNA-seq/WGS data: Use fastp to remove adapter sequences, trim low-quality bases (Phred score <20), filter short reads (<50 bp), and discard reads with >10% low-quality bases.  

- For Tn-seq data: Use Cutadapt to first trim the mariner transposon-specific flanking sequences and MmeI restriction site motifs, then perform quality trimming as above to retain only high-quality genomic DNA fragments for insertion site mapping.  

---

### 3.2 Phase 2: Reference Genome Curation, Assembly & Functional Annotation

1. **Reference Genome Curation:**

   - Primary Approach: Directly download the complete, closed reference genome of E. faecium E745 from NCBI GenBank, including the full chromosome and all 6 plasmids.  

   - Alternative De Novo Assembly Approach: For validation, perform hybrid assembly of the Illumina WGS data using Unicycler or SPAdes, and align the assembly to the published reference genome using BWA-MEM to confirm assembly accuracy and completeness.  

2. **Functional Annotation:**

   - Perform standardized genome annotation using Prokka, consistent with the original study, to predict CDS, rRNA, tRNA, and operon structures.  

   - Use ResFinder to identify and annotate antibiotic resistance genes (including vanA, dfrG, msrC) to match the original study’s genomic characterization.  

   - Generate a genome index for Bowtie2/STAR for downstream read alignment.  

---

### 3.3 Phase 3: RNA-seq Differential Expression & Functional Enrichment Analysis

1. **Read Alignment & Quantification:**

   - Align trimmed, strand-specific RNA-seq reads to the E745 reference genome chromosome + plasmids using Bowtie2), with parameters optimized for bacterial strand-specific RNA-seq data.  

   - Use Samtools to filter mapped reads (mapping quality ≥30) and remove PCR duplicates.  

   - Quantify gene-level read counts using featureCounts, and calculate RPKM for each gene, consistent with the original study.  

2. **Differential Expression Analysis:**

   - Use R with the DESeq2 or edgeR package to perform differential gene expression analysis between serum and BHI conditions, using 3 biological replicates per group.  

   - Apply the exact statistical thresholds from the original study: significantly differentially expressed genes (DEGs) are defined as those with a Benjamini-Hochberg adjusted p-value (q-value) <0.001 and absolute fold change ≥2 (|log2FC| ≥1).  

   - Validate the expression of the 8 genes used for qPCR validation in the original study, and confirm the correlation between our reanalyzed expression values and the original qPCR/RNA-seq results.  

3. **Functional Enrichment Analysis:**

   - Perform Gene Ontology (GO) and Kyoto Encyclopedia of Genes and Genomes (KEGG) pathway enrichment analysis using the R package clusterProfiler.  

   - Prioritize enrichment of pathways highlighted in the original study, including de novo purine/pyrimidine nucleotide biosynthesis, carbohydrate metabolism, and PTS sugar transport.  

   - Analyze differential expression of plasmid-encoded genes to identify transcripts associated with serum adaptation.  

---

### 3.4 Phase 4: Tn-seq Fitness Determinant Identification & Statistical Analysis

1. **Insertion Site Mapping & Filtering:**

   - Align trimmed Tn-seq reads to the E745 reference genome using Bowtie2, with strict parameters to retain only uniquely mapped reads (mapping quality ≥30).  

   - Identify and annotate transposon insertion sites across the genome, using a 25-nt sliding window approach as in the original study.  

   - Apply the original study’s critical filtering rule: discard insertions mapping to the 3' terminal 10% of a gene, as these insertions are unlikely to fully inactivate gene function.  

2. **Fitness Quantification & Statistical Analysis:**

   - Calculate normalized RPKM values for each gene in BHI and serum conditions, to account for differences in sequencing depth and gene length.  

   - Perform statistical comparison of insertion read counts between BHI and serum groups using Cyber-T (the Bayesian statistical framework used in the original study) or the ESSENTIALS pipeline, with 8 biological replicates per condition.  

   - Define serum fitness determinants as genes with a Benjamini-Hochberg adjusted p-value (q-value) <0.05 and a ≥2-fold reduction in mutant abundance in serum versus BHI (indicating the gene is required for optimal growth in serum).  

   - Identify genes with negative fitness effects (increased mutant abundance in serum) for supplementary analysis, as reported in the original study.  

3. **Validation of Core Hits:**

   - Confirm the fitness defects of the 5 key mutants validated in the original study: pyrK_2, pyrF, purD, purH, and manY_2.  

   - Verify the genomic location (chromosome vs. plasmid) of all identified fitness determinants, consistent with the original study’s findings.  

---

### 3.5 Phase 5: Multi-omics Integration, Validation & Final Reporting

1. **Multi-omics Cross-Validation:**

   - Identify the overlap between genes significantly upregulated in serum (RNA-seq) and genes identified as conditionally essential for serum growth (Tn-seq), to prioritize high-confidence adaptive determinants (e.g., purD, purH, purL as in the original study).  

   - Integrate DEGs and fitness determinants into core metabolic pathways, with a focus on nucleotide biosynthesis and carbohydrate uptake/metabolism.  

2. **Data Visualization:**

   - Generate publication-quality visualizations, including:  

     - Volcano plots for RNA-seq DEGs and Tn-seq fitness values.  
     - Manhattan plots of Tn-seq insertion fitness across the E745 genome and plasmids.  
     - Heatmaps of expression profiles for core fitness determinant genes.  
     - Venn diagrams of overlapping genes between RNA-seq and Tn-seq datasets.  
     - Genome browser tracks (IGV) of RNA-seq coverage and Tn-seq insertion sites for key gene clusters.  

3. **Replication Validation:**

   - Quantify the concordance between our reanalyzed results and the core findings of the original study, including the number of overlapping DEGs and fitness determinants, and the fold change correlation for key genes.  

4. **Final Reporting:**

   - Compile all results, methods, and validation into a comprehensive final report, with full documentation of all code, parameters, and analytical steps for full reproducibility.  

________________________________________

## 4. Full Sequencing Data Inventory (PRJEB19025)

### 4.1 Whole Genome Sequencing (WGS)

| Dataset Type | Strain | Run Accession | Description |
|-------------|--------|--------------|------------|
| Illumina WGS | E. faecium E745 | ERR1797969 | Paired-end short reads for genome assembly/validation |

---

### 4.2 RNA-seq Transcriptome Data

| Experimental Condition | Biological Replicate | Run Accession |
|----------------------|---------------------|--------------|
| BHI Rich Medium (Control) | Rep 1 | ERR1801012 |
| BHI Rich Medium (Control) | Rep 2 | ERR1801013 |
| BHI Rich Medium (Control) | Rep 3 | ERR1801014 |
| Human Serum (Treatment) | Rep 1 | ERR1801009 |
| Human Serum (Treatment) | Rep 2 | ERR1801010 |
| Human Serum (Treatment) | Rep 3 | ERR1801011 |

---

### 4.3 Tn-seq Transposon Library Data

| Experimental Condition | Biological Replicates | Run Accession Range |
|----------------------|----------------------|-------------------|
| BHI Rich Medium (Control) | 8 replicates | ERR1800786 – ERR1800793 |
| Human Serum (Treatment) | 8 replicates | ERR1800794 – ERR1800801 |

________________________________________

## 5. Bioinformatics Toolchain & Computational Environment

### 5.1 software

| Analysis Module | Tool Suite |
|---------------|-----------|
| Quality Control & Preprocessing | FastQC, MultiQC, fastp, Trimmomatic, Cutadapt |
| Genome Assembly & Annotation | BWA-MEM, Samtools, Unicycler, SPAdes, Prokka, ResFinder, Bandage |
| RNA-seq Analysis | Bowtie2, STAR, Rockhopper, featureCounts, DESeq2, edgeR, clusterProfiler, ggplot2 |
| Tn-seq Analysis | Bowtie2, Samtools, ESSENTIALS, Bio-TrAnS, Cyber-T, Pandas, NumPy |
| Visualization & Reporting | IGV, Circos, R Markdown, Quarto |

________________________________________

## 6. Critical Technical Considerations & Quality Checkpoints

1. Plasmid Sequence Inclusion: The full 6-plasmid complement of E745 must be included in all reference genome alignments and analyses, as 8 of the 37 serum fitness determinants identified in the original study are plasmid-encoded. Exclusion of plasmids will result in the loss of critical findings.  

2. Strand-Specific RNA-seq Handling: All RNA-seq alignment and quantification steps must use strand-specific parameters, as the original study generated strand-specific libraries, to avoid inaccurate gene expression quantification.  

3. Statistical Threshold Consistency: The exact statistical thresholds from the original study must be applied (RNA-seq: q<0.001, |log2FC|≥1; Tn-seq: q<0.05, |log2FC|≥1) to ensure direct comparability of results.  

4. Tn-seq Filtering Rules: Strict adherence to the 3' end 10% read filtering rule is required to eliminate false-positive fitness calls from non-inactivating transposon insertions.  

5. Biological Replication: All statistical analyses must use the full set of biological replicates, to account for biological variability and match the original study’s experimental design.  

6. Heat-Inactivated Serum Priority: The primary Tn-seq analysis will focus on heat-inactivated human serum datasets, consistent with the original study’s core findings, with native serum used for supplementary comparative analysis.  

________________________________________

## 7. Expected Deliverables

1. A fully documented, open-source, reproducible Snakemake workflow for all analytical steps, with annotated code and parameter files.  
2. A comprehensive quality control report for all sequencing datasets, including pre- and post-trimming metrics.  
3. RNA-seq analysis results: full DEG list, functional enrichment reports, expression validation of key genes, and publication-ready visualizations.  
4. Tn-seq analysis results: full list of serum fitness determinants, fitness score statistics, validation of core mutant hits, and genomic visualization of insertion sites.  
5. A multi-omics integration report, including overlapping high-confidence adaptive genes, pathway-level analysis, and a formal comparison of replication results to the original study’s core findings.  
6. A final summary report detailing the adaptive mechanisms of E. faecium E745 in human serum, with full methods, results, and discussion.  

________________________________________

## References

Zhang X, de Maat V, Guzmán Prieto AM, et al. RNA-seq and Tn-seq reveal fitness determinants of vancomycin-resistant Enterococcus faecium during growth in human serum. BMC Genomics. 2017;18(1):893. doi:10.1186/s12864-017-4299-9