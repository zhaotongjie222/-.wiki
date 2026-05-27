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

##code
```
#!/bin/bash -l

#SBATCH -A uppmax2026-1-61
#SBATCH -p pelle
#SBATCH -c 2
# Request enough time to run 3 samples
#SBATCH -t 06:00:00
#SBATCH -J rnaseq_qc_fastp_serum
#SBATCH --mail-type=ALL
#SBATCH --output=%x.%j.out

# Load fastp module
module load fastp/1.0.1-GCC-13.3.0

# Define base directory for input data
BASE_DIR="/crex/proj/uppmax2026-1-61/Genome_Analysis/1_Zhang_2017/transcriptomics_data"
SERUM_DIR="${BASE_DIR}/RNA-Seq_Serum"

# Output directory
OUT_BASE="/proj/uppmax2026-1-61/nobackup/work/tozh3226/Phase1_RNA"

# Create subdirectories
mkdir -p ${OUT_BASE}/Trimmed_reads
mkdir -p ${OUT_BASE}/fastp_reports

# Define sample prefixes (Serum)
SERUM_SAMPLES=("ERR1797969" "ERR1797970" "ERR1797971")

echo "Starting fastp pipeline for Serum samples..."

# Process Serum samples
for SAMPLE in "${SERUM_SAMPLES[@]}"; do
    echo "Processing $SAMPLE..."
    
    # Raw file paths
    RAW_R1="${SERUM_DIR}/raw/${SAMPLE}_1.fastq.gz"
    RAW_R2="${SERUM_DIR}/raw/${SAMPLE}_2.fastq.gz"
    
    # Trimmed output paths
    TRIM_R1_P="${OUT_BASE}/Trimmed_reads/${SAMPLE}_1.paired.fastq.gz"
    TRIM_R2_P="${OUT_BASE}/Trimmed_reads/${SAMPLE}_2.paired.fastq.gz"
    
    # Report output paths
    HTML_REPORT="${OUT_BASE}/fastp_reports/${SAMPLE}_fastp.html"
    JSON_REPORT="${OUT_BASE}/fastp_reports/${SAMPLE}_fastp.json"

    # Run fastp
    fastp --thread 2 \
        -i $RAW_R1 -I $RAW_R2 \
        -o $TRIM_R1_P -O $TRIM_R2_P \
        --detect_adapter_for_pe \
        --cut_front --cut_tail \
        --cut_window_size 4 \
        --cut_mean_quality 20 \
        --length_required 50 \
        -h $HTML_REPORT \
        -j $JSON_REPORT

done
```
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

##code
```
module load bwa-mem2/2.3-GCC-13.3.0
module load SAMtools/1.22.1-GCC-13.3.0

# Define directories
TRIM_DIR="/crex/proj/uppmax2026-1-61/nobackup/work/tozh3226/Phase1_RNA/Trimmed_reads"
OUT_DIR="/crex/proj/uppmax2026-1-61/nobackup/work/tozh3226/Phase1_RNA/Mapping"

# Reference genome
REFERENCE="/gorilla/home/tozh3226/E745_analysis_results/bacteria_canu_out/bacteria.contigs.fasta"

# Create output directory
mkdir -p ${OUT_DIR}

echo "Starting bwa-mem2 Mapping Pipeline..."

# 1. Index reference genome
echo "Indexing reference genome..."
bwa-mem2 index ${REFERENCE}

# Sample array
SAMPLES=("ERR1797969" "ERR1797970" "ERR1797971" "ERR1797972" "ERR1797973" "ERR1797974")

# 2. Process each sample
for SAMPLE in "${SAMPLES[@]}"; do
    echo "Processing sample: ${SAMPLE}..."
    
    # Paired reads
    R1="${TRIM_DIR}/${SAMPLE}_1.paired.fastq.gz"
    R2="${TRIM_DIR}/${SAMPLE}_2.paired.fastq.gz"
    BAM_OUT="${OUT_DIR}/${SAMPLE}.sorted.bam"
    
    # bwa-mem2 mapping piped to samtools sort
    bwa-mem2 mem -t 2 ${REFERENCE} ${R1} ${R2} | samtools sort -@ 2 -o ${BAM_OUT} -
    
    # Index the BAM file
    samtools index ${BAM_OUT}
    
    echo "Finished mapping for ${SAMPLE}. Output: ${BAM_OUT}"
done
```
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

##code
```
module load R-bundle-Bioconductor/3.20-foss-2024a-R-4.4.2
module load Subread/2.1.1-GCC-13.3.0

# Define working directory
WORKDIR="/crex/proj/uppmax2026-1-61/nobackup/work/tozh3226/Phase1_RNA/Mapping"
cd $WORKDIR

# Define annotation file
ANNOTATION="/gorilla/home/tozh3226/wiki/Pacbio/prokka_annotation_E745/E745_ann_rmovedd.gff"

# Run featureCounts
featureCounts -T 2 -p -t CDS -g locus_tag -a $ANNOTATION -o read_counts_matrix.txt ERR1797969.sorted.bam ERR1797970.sorted.bam ERR1797971.sorted.bam ERR1797972.sorted.bam ERR1797973.sorted.bam ERR1797974.sorted.bam

library(DESeq2)

# 1. Load and clean the count matrix
# featureCounts output contains metadata in the first 5 columns, sample counts start at column 6
raw_counts <- read.table("read_counts_matrix.txt", header=TRUE, row.names=1, comment.char="#")
count_matrix <- raw_counts[, 6:ncol(raw_counts)]

# Rename columns to match sample names
colnames(count_matrix) <- c("Serum_1", "Serum_2", "Serum_3", "BH_1", "BH_2", "BH_3")

# 2. Create experimental design metadata
condition <- factor(c(rep("Serum", 3), rep("BH", 3)))
colData <- data.frame(row.names = colnames(count_matrix), condition = condition)

# 3. Construct DESeqDataSet and set reference level
dds <- DESeqDataSetFromMatrix(countData = count_matrix, 
                              colData = colData, 
                              design = ~ condition)
# Set BH as the control group
dds$condition <- relevel(dds$condition, ref = "BH")

# 4. Run DESeq2 pipeline
dds <- DESeq(dds)
res <- results(dds)

# 5. Export results
write.csv(as.data.frame(res), file="DESeq2_Serum_vs_BH_results.csv")

# Load DESeq2 results
res_df <- read.csv("DESeq2_Serum_vs_BH_results.csv", row.names=1)

# ==========================================
# 1. Volcano Plot
# ==========================================
# Define significance thresholds based on the project plan
res_df$Significance <- "Not Sig"
res_df$Significance[which(res_df$padj < 0.001 & res_df$log2FoldChange >= 1)] <- "Upregulated"
res_df$Significance[which(res_df$padj < 0.001 & res_df$log2FoldChange <= -1)] <- "Downregulated"

# Generate plot
ggplot(res_df, aes(x=log2FoldChange, y=-log10(padj), color=Significance)) +
  geom_point(alpha=0.8, size=1.5) +
  scale_color_manual(values=c("blue", "grey", "red")) +
  theme_minimal() +
  labs(title="Volcano Plot: Serum vs BH", x="log2(Fold Change)", y="-log10(padj)") +
  geom_vline(xintercept=c(-1, 1), linetype="dashed", color="black") +
  geom_hline(yintercept=-log10(0.001), linetype="dashed", color="black")

ggsave("Volcano_Plot.png", width=8, height=6, dpi=300)

```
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

##code
```
vsd <- vst(dds, blind=FALSE)

# Extract top 50 significant genes sorted by adjusted p-value
top50_genes <- rownames(res_df[order(res_df$padj), ])[1:50]
mat <- assay(vsd)[top50_genes, ]

# Scale matrix by rows (z-score) for better visualization
mat <- mat - rowMeans(mat)

# Generate Heatmap
pheatmap(mat, 
         annotation_col=colData, 
         show_rownames=FALSE, 
         cluster_cols=TRUE,
         filename="Heatmap_Top50.png", 
         width=7, height=9)
```
### 3. GO Enrichment: Functional Categorization
<img width="800" alt="GO_named_page_1" src="https://github.com/user-attachments/assets/0e44fe42-55dd-468c-8c05-3b1aec6cb3f5" />

The differentially expressed genes are significantly enriched in fundamental biological processes such as transmembrane transport, metabolic processing, and stress response. Structurally and molecularly, these changes are heavily concentrated in the cell wall, cell membrane, and transporter activity. This indicates a direct physical and metabolic adaptation.

##code
```
library(clusterProfiler)
library(ggplot2)
library(rrvgo)

# 1. Prepare DEG list
# Extract upregulated genes in Serum
up_genes <- rownames(subset(res_df, padj < 0.001 & log2FoldChange >= 1))

# 2. Load eggNOG annotations (gene to GO / KEGG mapping)
# Assuming you have extracted gene2go and gene2ko lists from eggNOG output
gene2go <- read.table("../Pacbio/eggnog_output/gene2go.txt", header=FALSE, col.names=c("Gene", "GO"))
gene2ko <- read.table("../Pacbio/eggnog_output/gene2ko.txt", header=FALSE, col.names=c("Gene", "KO"))

# 3. GO Enrichment Analysis
go_results <- enricher(up_genes, TERM2GENE=gene2go, pvalueCutoff=0.05)

# Visualizing GO terms
barplot(go_results, showCategory=15, title="GO Enrichment: Upregulated in Serum")
ggsave("GO_named.pdf", width=10, height=8)
```
### 4. KEGG Enrichment: Metabolic Pathway Remodeling
<img width="800" alt="KEGG_dotplot_page_1" src="https://github.com/user-attachments/assets/0b54f967-68fb-4dd7-8454-fd79bf78aab7" />

The pathway analysis reveals a profound reorganization of biochemical networks. The most prominent changes occur within ABC transporters and carbohydrate metabolism like the PTS system. This demonstrates how the bacteria aggressively adjust nutrient uptake and energy allocation under stress.

### 5. Conclusion

Integrating these charts with the provided literature reveals a cohesive biological narrative. The experimental treatment triggers a severe transcriptional reprogramming where the bacteria actively modify their surface structures and energy transport networks. These coordinated biochemical adjustments directly align with the stress survival and resistance mechanisms detailed in the reference study.

##code
```
# 4. KEGG Pathway Enrichment Analysis
kegg_results <- enricher(up_genes, TERM2GENE=gene2ko, pvalueCutoff=0.05)

# Visualizing KEGG pathways (Dotplot)
dotplot(kegg_results, showCategory=15, title="KEGG Enrichment: Upregulated in Serum")
ggsave("KEGG_dotplot.pdf", width=10, height=8)
```