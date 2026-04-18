# Project Plan: Adaptive Mechanisms of *Enterococcus faecium* E7451

## 1. Project Overview & Objectives

This project aims to replicate the findings of Zhang et al. (2017) regarding the fitness of vancomycin-resistant *E. faecium* E745 in human serum. This plan prioritizes a **de novo assembly** approach using PacBio long reads, followed by a robust RNA-seq differential expression analysis.

### Core Objectives

- **De Novo Assembly:** Generate a high-quality assembly of the E745 genome using PacBio reads.  
- **Genome Annotation:** Perform structural and functional annotation to identify metabolic pathways and resistance genes.  
- **Comparative Genomics:** Conduct synteny analysis with closely related *E. faecium* strains to assess genomic architecture.  
- **Transcriptomic Profiling:** Identify genes significantly differentially expressed in heat-inactivated human serum vs. BHI medium.  

---
## 2. Data and Code Management

### 2.1 Directory Structure

To ensure project reproducibility and clarity, a standardized directory hierarchy will be maintained on UPPMAX within the `genome_analyses/` root folder:

- **data/**: Contains all data files, further subdivided into:
  - **raw_data/**: Original, read-only PacBio and Illumina FASTQ files. These will be accessed via symbolic links from the project directory `/proj/uppmax2026-1-61/` to save home directory space.
  - **trimmed_data/**: Preprocessed and cleaned reads.

- **code/**: Stores all bash scripts and R scripts used for analysis. Scripts will be numbered to reflect the order of execution.

- **analyses/**: Stores output files from each software tool, organized by phase.

---

### 2.2 Storage and Compression

- **UPPMAX Home Directory**: Small files, scripts, and final results will be stored here, staying within the 32 GB quota.

- **Compression**: All large FASTQ and SAM/BAM files will be kept compressed in `.gz` format to optimize storage. Tools will be run using `zcat` or standard input pipes where direct `.gz` support is unavailable.

---

### 2.3 Version Control and Documentation

- **GitHub Repository**: All scripts, small data files, and the project plan will be hosted on GitHub for version control. 
- **GitHub Wiki**: The Wiki will serve as the primary research report. It will document:
  - Project plan
  - Detailed methods and software parameters used.
  - Results and biological interpretations.

## 3. Methodology & Workflow

## Phase 1: Reads Preprocessing & Quality Control

### Steps

- **Quality Assessment:** Use **FastQC** to evaluate raw Illumina RNA-seq reads as in put.  
- **Trimming:** Use **Trimmomatic** for Illumina reads to remove adapters and filter by quality which generate clean reads as out put.  
---

## Phase 2: Genome Assembly & Evaluation

### Steps

- **Assembly:** Use **Canu** for the initial PacBio QC and assembly the input data is PacBio long reads for bacteria genome.  
- **Evaluation:**  
  - Use **QUAST** to generate assembly statistics.  
  - Use **MUMmerplot** to visualize assembly consistency.  
  - Check completeness using **BUSCO**.  
- **Output:** assembled fasta file
---

## Phase 3: Annotation & Synteny

### Steps

- **Annotation:** Run **Prokka** for rapid prokaryotic annotation use polished_genome.fasta as input.  
- **Functional Enrichment:** Supplement Prokka with **eggNOG-mapper** for detailed COG/KEGG assignments.  
- **Synteny Analysis:** Use **D-Genies** or **MUMmer** to compare the E745 assembly against a closely related clade A-1 genome.  
- **Output:** annotation.gff file
---

## Phase 4: RNA-Seq Analysis

This phase identifies the genomic response to human serum.

### Steps

- **Alignment:** Align trimmed RNA-seq reads against the newly assembled E745 genome using **BWA-MEM** the in put file is Serum and BH RNA-seq fastq.  
- **Quantification:** Use **featureCounts** to generate a count matrix of reads per gene.  
- **Differential Expression:** Perform analysis in **R** using **DESeq2**.  
- **Output:** bam/sam file, gene_counts, DE_results, GO_enrichment_results
### Thresholds

- `q < 0.001`  
- `|log2 Fold Change| ≥ 1`  

### Visualization

- Volcano plots  
- Heatmaps using **ggplot2**  

---

## Phase 5: Functional Integration & Enrichment

### Steps

- **GO Enrichment:** Use **rrvgo** to reduce redundancy in Gene Ontology terms and visualize enriched biological processes in put are Tn-seq fastq file.  
- **Pathway Mapping:** Map DEGs to **KEGG** pathways, focusing on:  
  - Purine metabolism  
  - Pyrimidine metabolism  
  - Carbohydrate PTS transporters  
- **Output:** Bam file, insertion_sites, essential_genes

## Project Timeline

### Phase 1 & 2 (April 18–19)

### Phase 3 (Before April 21)

### Phase 4 (April 22–24)

### Phase 5 (April 25–28)

---

## 4. Estimated Timeline and Computational Resources

| Task | Software | Estimated Time |
|------|----------|----------------|
| QC & Trimming | FastQC / Trimmomatic | 1 hour |
| PacBio Assembly | Canu  | 3–5 hours |
| Evaluation | QUAST / MUMmer | 30 mins |
| Annotation | Prokka | < 10 mins |
| RNA-Seq Mapping | BWA | ~30 mins |
| Feature Counting | featureCounts | 15 mins |
| DE Analysis | DESeq2 / rrvgo | 1–2 hours |

---

## 5. Software

| Category | Tool Name | 
|----------|--------------|
| Reads QC | FastQC |
| Preprocessing | Trimmomatic |
| Assembly | Canu |
| Evaluation | QUAST | 
| Annotation | Prokka |
| Alignment | BWA |
| Quantification | featureCounts |
| DE Analysis | DESeq2 |
| Visualization | IGV | 
---

## 6. Quality Control Measures

- **Plasmid Recovery:** Ensure all 6 plasmids are represented in the final assembly; verify circularization where possible using **Bandage**.  
- **Strand Orientation:** Ensure **BWA** and **featureCounts** settings respect the strand-specific nature of the library.  
- **Synteny Check:** Validate that the assembly does not contain major misassemblies by comparison with the reference strain using **D-Genies**.  

---