## Raw Data Processing (QC & Trimming)

**Overview & Methods**
We evaluated raw read quality and performed adapter trimming using **FastQC** and **fastp**. Sample `ERR1797970` is used below as a representative dataset.

**Results(Sample: ERR1797970)**
* **Raw Quality (FastQC):** 53M reads. Base quality Phred > 30, but Illumina adapters were detected.
* **reads filteration and Trimming (fastp):** * **Retained Reads:** 46M total reads.
  * **Quality Metrics:** Q20 rate reached **99.30%**, and Q30 reached **97.63%**. 
  * **Discarded:** Only ~0.23% of reads were dropped .


**Discussion**
The raw RNA-seq data was natively of very high quality. The `fastp` filtering was highly effective, successfully removing residual Illumina adapters while retaining over 86% of the original reads. This polished dataset is clean, robust, and fully optimized for downstream reference mapping.

---

## RNA-Seq Mapping & Quantification (BWA/featureCounts)

**Overview & Methods**
Following quality control, we aligned the trimmed reads to the reference genome using **BWA** (since bacteria lack introns, splice-aware aligners like STAR are unnecessary). After alignment, we utilized **featureCounts** alongside the genome annotation file (GFF/GTF) to quantify gene expression levels.

**Key Results**
The table below summarizes the alignment and assignment status for the 6 samples (rows with zero values across all samples have been hidden for clarity):

| Status | ERR...969 | ERR...970 | ERR...971 | ERR...972 | ERR...973 | ERR...974 |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Assigned (Mapped to Gene)** | 26,248,926 | 27,742,857 | 26,866,326 | 39,543,128 | 36,010,758 | 34,347,096 |
| **Unmapped** | 503,567 | 486,348 | 473,730 | 398,674 | 379,633 | 334,845 |
| **NoFeatures (Outside Genes)** | 16,995,523 | 16,715,327 | 17,963,244 | 4,354,208 | 3,908,816 | 3,763,196 |
| **Ambiguity (Overlapping)** | 1,083,793 | 1,154,034 | 1,091,354 | 1,803,173 | 1,709,779 | 1,609,154 |

**Data Interpretation**

* **Mapping Rate:** The number of unmapped reads is remarkably low (<500k per sample), confirming that the reference genome is highly accurate and closely matches the sequenced samples.
* **Sequencing Depth:** Every sample has between **26 million and 39 million** successfully assigned reads. This extremely deep coverage provides massive statistical power for downstream Differential Expression (DE) analysis.
* **The "NoFeatures" Anomaly:** Reads that mapped to the genome but did *not* land inside annotated genes show a severe polarization:
  * **Group 1 (969-971):** Generated ~17 million unassigned reads.
  * **Group 2 (972-974):** Generated only ~4 million unassigned reads.
  * *Analysis:* This stark difference strongly implies biological variation between the groups or a technical artifact .
* **Normal Ambiguity:** Roughly 1M to 1.8M reads per sample were dropped because they mapped to regions where two or more genes overlap. This is a standard and expected phenomenon in dense bacterial genomes .

**Conclusion**
Overall, the mapping and quantification phases were successful. We have generated a high-quality, high-depth count matrix that is fully prepared for downstream differential expression analysis using tools DESeq2.

---

## Downstream Analysis

### 1. Volcano Plot: Differential Expression
<img width="800" alt="Volcano_Plot_Labeled" src="https://github.com/user-attachments/assets/31d22402-e2aa-43c9-9cf4-62e943744f11" />

The plot visualizes the magnitude and significance of gene expression changes between the two experimental groups. It clearly separates significantly upregulated and downregulated genes. The specifically labeled data points represent the core driver genes responsible for the bacterial response to the environmental change.

## Differential Gene Expression in *Enterococcus faecium* E745

This analysis examines the differential gene expression of the clinical isolate *Enterococcus faecium* E745 during exponential growth in human serum compared to rich BHI medium.

### Upregulated Genes (Red Dots)

The upregulated genes are primarily composed of the core *de novo* purine biosynthesis gene cluster, including:

- **purN**
- **purH**
- **purM**
- **purD**
- **purF**
- **purC**
- **purS**
- **purL**
- **purQ**

This reflects that human serum is a nutrient-restricted environment poor in nucleotide precursors. As a result, the bacterium must drastically upregulate these genes to synthesize its own raw materials for DNA and RNA replication, enabling survival and proliferation within the bloodstream.

This functional importance was validated by transposon knockout experiments, which demonstrated that mutants of these purine genes (e.g., **purD**, **purH**, **purL**, **purQ**, and **purC**) exhibit severe growth impairments specifically in serum.

### Downregulated Genes (Blue Dots)

The downregulated genes include:

- Lipid and cell membrane synthesis genes:
  - **fab family**
  - **acpA**
- Alternative sugar metabolism genes:
  - **fruA_5**
  - **lacC_1**
  - **lacS**

This downregulation is attributed to the bacterium experiencing a much lower growth rate in serum compared to rich BHI broth. Consequently, it reduces energy expenditure by turning off costly membrane construction and remodeling pathways.

Additionally, since free glucose is the primary carbohydrate available in human serum, the bacterium deactivates transport and metabolic systems for alternative sugars such as fructose (**fru**) and lactose (**lac**), which are absent in this environment. This metabolic adjustment allows the organism to optimize resource allocation toward glucose-specific uptake and utilization.

### 2. Heatmap: Sample Clustering and Expression Patterns
<img width="800" alt="Heatmap_Final_Corrected_page_1" src="https://github.com/user-attachments/assets/0d96d00e-ebec-4cb8-a0f6-beea1028a9e3" />

The genes are clearly divided into distinct expression modules that flip between the two conditions, highlighting a massive transcriptional rewiring.
## 1. High in BHI / Low in Serum  
*(Red in BHI, Blue in Serum)*

### Corresponding Gene
- **pbuO** (Purine Utilization / Permease Transporter)

### Significance for BHI vs. Serum

- **In BHI Medium:**  
  BHI is an ultra-rich broth abundant in free organic nutrients, including salvageable purine bases. *E. faecium* highly expresses **pbuO** to actively import external purines from the environment, conserving energy by utilizing the salvage pathway.

- **In Human Serum:**  
  Free nucleotide precursors are scarce in human serum. Consequently, the salvage transporter **pbuO** is downregulated. Instead, the bacterium switches to the energy-intensive *de novo* purine biosynthesis pathway (the **pur** gene cluster highlighted in the volcano plot) to synthesize its own DNA/RNA building blocks.

---

## 2. High in Serum / Low in BHI  
*(Red in Serum, Blue in BHI)*

### Corresponding Genes

#### Fatty Acid & Lipid Biosynthesis
- **accA**
- **accB**
- **accD**
- **acpA**
- **fabD**
- **fabF**
- **fabG_1**
- **fabH**
- **fabZ_1**

#### Ribosomal Proteins & Translation
- **rplA**
- **rplJ**
- **rplK**
- **rplL**
- **rsfS**

#### Metabolism & Transport
- **ackA**
- **btuD_1**
- **cfiB**
- **COQ5_1**
- **tagG**
- **tmcAL**
- **ybiT_1**
- **yeeN**
- **yqeH**
- **hypothetical protein**

### Membrane Remodeling & Envelope Stress

The strong upregulation of acetyl-CoA carboxylase subunits (**acc**) and fatty acid synthase components (**fab**) in serum indicates active membrane remodeling. Alterations in cell wall and cytoplasmic membrane biosynthesis pathways are critical homeostatic adaptations when the pathogen transitions into a nutrient-poor and stressful physiological environment such as human serum. These changes help maintain cellular integrity and functionality under stress conditions.
### 3. GO Enrichment: Functional Categorization
<img width="800" alt="GO_named_page_1" src="https://github.com/user-attachments/assets/0e44fe42-55dd-468c-8c05-3b1aec6cb3f5" />

The differentially expressed genes are significantly enriched in fundamental biological processes such as transmembrane transport, metabolic processing, and stress response. Structurally and molecularly, these changes are heavily concentrated in the cell wall, cell membrane, and transporter activity. This indicates a direct physical and metabolic adaptation.

### 4. KEGG Enrichment: Metabolic Pathway Remodeling
<img width="800" alt="KEGG_dotplot_page_1" src="https://github.com/user-attachments/assets/0b54f967-68fb-4dd7-8454-fd79bf78aab7" />

The pathway analysis reveals a profound reorganization of biochemical networks. The most prominent changes occur within ABC transporters and carbohydrate metabolism like the PTS system. This demonstrates how the bacteria aggressively adjust nutrient uptake and energy allocation under stress.

### 5. Conclusion

Integrating these charts with the provided literature reveals a cohesive biological narrative. The experimental treatment triggers a severe transcriptional reprogramming where the bacteria actively modify their surface structures and energy transport networks. These coordinated biochemical adjustments directly align with the stress survival and resistance mechanisms detailed in the reference study.