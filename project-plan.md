# Project Plan: Adaptive Mechanisms of *Enterococcus faecium* E7451

## 1. Project Overview & Objectives

This project aims to replicate the findings of Zhang et al. (2017) regarding the fitness of vancomycin-resistant *E. faecium* E745 in human serum. Unlike the original study's reliance on a reference genome, this plan prioritizes a **de novo assembly** approach using PacBio long reads, followed by a robust RNA-seq differential expression analysis.

### Core Objectives

- **De Novo Assembly:** Generate a high-quality assembly of the E745 genome using PacBio reads.  
- **Genome Annotation:** Perform structural and functional annotation to identify metabolic pathways and resistance genes.  
- **Comparative Genomics:** Conduct synteny analysis with closely related *E. faecium* strains to assess genomic architecture.  
- **Transcriptomic Profiling:** Identify genes significantly differentially expressed in heat-inactivated human serum vs. BHI medium.  

---

## 2. Methodology & Workflow

## Phase 1: Reads Preprocessing & Quality Control

### Steps

- **Quality Assessment:** Use **FastQC** to evaluate raw Illumina and PacBio reads.  
- **Trimming:** Use **Trimmomatic** for Illumina reads to remove adapters and filter by quality.  
---

## Phase 2: Genome Assembly & Evaluation

### Steps

- **Assembly:** Use **Flye** for the initial PacBio assembly.  
- **Polishing:** Use **BCFtools** to correct small indels and SNPs in the long-read consensus.  
- **Evaluation:**  
  - Use **QUAST** to generate assembly statistics.  
  - Use **MUMmerplot** to visualize assembly consistency.  
  - Check completeness using **BUSCO**.  

---

## Phase 3: Annotation & Synteny

### Steps

- **Annotation:** Run **Prokka** for rapid prokaryotic annotation.  
- **Functional Enrichment:** Supplement Prokka with **eggNOG-mapper** for detailed COG/KEGG assignments.  
- **Synteny Analysis:** Use **D-Genies** or **MUMmer** to compare the E745 assembly against a closely related clade A-1 genome (e.g., *E. faecium* Aus0004).  

---

## Phase 4: RNA-Seq Analysis

This phase identifies the genomic response to human serum.

### Steps

- **Alignment:** Align trimmed RNA-seq reads against the newly assembled E745 genome using **BWA-MEM** .  
- **Quantification:** Use **featureCounts** to generate a count matrix of reads per gene.  
- **Differential Expression:** Perform analysis in **R** using **DESeq2**.  

### Thresholds

- `q < 0.001`  
- `|log2 Fold Change| ≥ 1`  

### Visualization

- Volcano plots  
- Heatmaps using **ggplot2**  

---

## Phase 5: Functional Integration & Enrichment

### Steps

- **GO Enrichment:** Use **rrvgo** to reduce redundancy in Gene Ontology terms and visualize enriched biological processes.  
- **Pathway Mapping:** Map DEGs to **KEGG** pathways, focusing on:  
  - Purine metabolism  
  - Pyrimidine metabolism  
  - Carbohydrate PTS transporters  

---

## 3. Estimated Timeline & Computational Resources (UPPMAX)

| Task | Software | Estimated Time |
|------|----------|----------------|
| QC & Trimming | FastQC / Trimmomatic | 1 hour |
| PacBio Assembly | Canu / Flye | 3–5 hours |
| Assembly Polishing | BCFtools | 1.5 hours | 
| Evaluation | QUAST / MUMmer | 30 mins |
| Annotation | Prokka | < 10 mins |
| RNA-Seq Mapping | BWA | ~30 mins |
| Feature Counting | featureCounts | 15 mins |
| DE Analysis | DESeq2 / rrvgo | 1–2 hours |

---

## 4. Software Toolchain Summary

| Category | Tool Name | 
|----------|--------------|
| Reads QC | FastQC |
| Preprocessing | Trimmomatic |
| Assembly | Canu / Flye |
| Evaluation | QUAST | 
| Annotation | Prokka |
| Alignment | BWA |
| Quantification | featureCounts |
| DE Analysis | DESeq2 |
| Visualization | IGV | 
---

## 5. Quality Control Measures

- **Plasmid Recovery:** Ensure all 6 plasmids are represented in the final assembly; verify circularization where possible using **Bandage**.  
- **Strand Orientation:** Ensure **BWA** and **featureCounts** settings respect the strand-specific nature of the library.  
- **Synteny Check:** Validate that the assembly does not contain major misassemblies by comparison with the reference strain using **D-Genies**.  

---