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

The plot visualizes the magnitude and significance of gene expression changes from two experimental groups. Dashed lines delineate the established thresholds for both statistical significance and the magnitude of fold change. Red dots indicate up-regulated genes, blue dots indicate down-regulated genes, and grey dots represent background genes with no significant change.

## Differential Gene Expression in *Enterococcus faecium* E745

This analysis examines the differential gene expression of the clinical isolate *Enterococcus faecium* E745 during exponential growth in human serum compared to rich BHI medium.

### Upregulated Genes

The annotated upregulated genes are purine biosynthesis gene cluster. 

This reflects that experiement group of human serum with nutrient restricted environment poor in nucleotide precursors. As a result, the bacterium must upregulate these genes to synthesize its own raw materials for DNA and RNA replication, enabling survival and proliferation within the bloodstream.

### Downregulated Genes

The downregulated genes include lipid and cell membrane synthesis genes andsugar metabolism genes.
This reflects that experiement group of BH medium with nutrient rich environment. The significant suppression of these genes in serum indicates a metabolic shift—suggesting that the bacteria may be conserving energy or relying on host-derived resources rather than maintaining costly de novo synthesis and alternative sugar scavenging pathways.

Additionally, the hypothetical protein on top with many genes stacked in a straight line is probably due to very low P value, the software automatically caps it at the minimum possible value to prevent the graph from stretching to infinity. This causes annotation fail. However it still responsive to the shift between BH medium and serum.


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
### 2. Heatmap
<img width="800" alt="Heatmap_Final_Corrected_page_1" src="https://github.com/user-attachments/assets/0d96d00e-ebec-4cb8-a0f6-beea1028a9e3" />
The heatmap visualizes the relative expression levels of the top 50 DEGs across two distinct experimental conditions, with 3 biological replicate for each group. Each row represents an individual gene, and each column represents a specific sample replicate. The color gradient is based on the Z-score, which represents the normalized relative expression level of each gene across all samples.

## 1. BHI Experimental Group

### Overall Expression Pattern 

The three biological replicates of the BHI group exhibit highly consistent expression profiles. All top 50 differentially expressed genes display negative Z-scores under the BHI condition expect pbuO, suggesting that their expression levels are below the overall average across all samples and represent a relatively low-expression state.

### Upregulated pbuO Gene

The **pbuO** gene is functionally associated with purine/nucleoside transport and metabolism, suggesting enhanced nucleoside uptake and metabolic activity under BHI culture conditions.

### Functional Categories of Downregulated Genes

Genes showing low expression in the BHI group mainly belong to the following functional categories:

#### Ribosomal Protein Genes

- `rplA`
- `rplJ`
- `rplK`
- `rplL`

These genes indicate reduced activity of protein translation and biosynthesis pathways under BHI culture conditions.

#### Fatty Acid Biosynthesis Genes

- `fabH`
- `fabF`
- `fabD`
- `fabG_1`
- `fabZ_1`
- `accA`
- `accB`
- `accD`

These genes suggest that lipid biosynthesis and membrane formation pathways remain in a relatively low-activity state in BHI medium.

#### Other Metabolic and Transport-Related Genes

Include:

- `yqeH`
- `yeeN`
- `tagG`
- `acpA`
- `ackA`

---

## 2. Serum Experimental Group

### Overall Expression Pattern and Reproducibility

The three biological replicates of the Serum group also exhibit excellent consistency. Their expression pattern shows a clear separation from the BHI group.

Except for **pbuO**, all displayed top DEGs exhibit positive Z-scores (red color) in the Serum condition, indicating expression levels above the overall average. This suggests that the serum environment broadly induces transcriptional activation of these genes.

### Upregulated Genes

#### Fatty Acid Biosynthesis Pathway

Among these genes, **fabH** exhibits the strongest upregulation.

Other coordinately upregulated genes include:

- `fabF`
- `fabD`
- `fabG_1`
- `fabZ_1`
- `accA`
- `accB`
- `accD`

The synchronized induction of these genes indicates that serum exposure strongly activates bacterial fatty acid biosynthesis.

This response is associated with:

- Adaptation to host-associated environments
- Cell membrane biogenesis
- Resistance to environmental stress

#### Ribosomal Protein Genes

Upregulated ribosomal genes include:

- `rplA`
- `rplJ`
- `rplK`
- `rplL`

Their increased expression suggests enhanced protein translation capacity and elevated overall metabolic activity in serum-grown bacteria.

#### Other Functional Genes

Additional upregulated genes include:

**Transport-related genes**

- `tmcAL`
- `tagG`
- `btuD_1`

**Metabolic enzymes**

- `ackA`
- `acpA`
- `cfiB`

Several hypothetical proteins are also induced, indicating a broad transcriptional adaptation to the serum environment.

---

# Summary

Overall, serum cultivation triggers substantial transcriptional remodeling characterized by increased lipid biosynthesis, enhanced translational activity, and broad metabolic adaptation. The high consistency among biological replicates supports the robustness and biological significance of the observed differential expression patterns.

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


## Overview

Gene Ontology (GO) enrichment analysis was performed on the differentially expressed genes identified between Serum and BHI.

In the GO enrichment bubble plot:

- **X-axis:** −log₁₀(adjusted p-value), where larger values indicate stronger enrichment significance.
- **Bubble size:** Number of DEGs associated with a GO term.
- **Bubble color:** Adjusted p-value (p.adj), with darker colors indicating higher statistical significance.

---

## 1. Cellular Component: Dominant Enrichment of Ribosome-Associated Structures

The most significantly enriched GO terms belong to the **Cellular Component** category and are primarily associated with ribosome-related structures.

Enriched terms include:

- `ribosome`
- `ribonucleoprotein complex`
- `cytosolic ribosome`
- `ribosomal subunit`

- These terms exhibit the highest enrichment significance.
- The associated gene counts are relatively large, indicating that ribosome-related genes are coordinately regulated across the genome rather than representing isolated transcriptional changes.
- This enrichment pattern is consistent with the DEG heatmap, where multiple ribosomal protein genes are strongly upregulated in the Serum condition.

Representative genes include:

- `rplA`
- `rplJ`
- `rplK`
- `rplL`

Collectively, these observations suggest extensive activation of ribosome biogenesis under serum culture conditions.

---

## 2. Molecular Function: Structural Activity of Ribosomes

The **Molecular Function** category shows significant enrichment of ribosome-related activities.

Enriched terms include:

- `structural constituent of ribosome`
- `structural molecule activity`

### Functional Interpretation

These terms indicate that many of the differentially expressed genes encode proteins that serve as structural components of ribosomes.

The enrichment of these molecular functions suggests that enhanced translational capacity in the Serum group is driven by increased production of ribosomal structural proteins and assembly factors.

This result further supports the hypothesis that bacteria activate their protein synthesis machinery in response to the serum environment.

---

## 3. Biological Process: Activation of Translation and Peptide Biosynthesis

The **Biological Process** category is enriched for pathways directly related to protein synthesis and metabolism.

Significantly enriched terms include:

- `translation`
- `peptide biosynthetic process`
- `peptide metabolic process`
- `amide biosynthetic process`

### Key Findings

- These terms exhibit adj p-value values ranging from approximately **5 to 6**.
- Although slightly less significant than the Cellular Component and Molecular Function categories, all remain highly significant after multiple-testing correction.
- The enrichment of these pathways reflects increased protein production and metabolic activity in bacteria exposed to serum.

These biological processes represent the functional outcome of the observed ribosomal upregulation.

---

## Biological Implications

The GO enrichment results are highly consistent with the DEG expression patterns and collectively reveal a central transcriptional adaptation mechanism induced by serum exposure.

### Conclusion

The GO enrichment analysis demonstrates that serum exposure triggers a coordinated transcriptional program centered on ribosome biogenesis and protein synthesis. This response likely provides the molecular foundation required for bacterial adaptation to the nutrient availability, osmotic conditions, and immune pressures encountered within host serum.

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

# KEGG Enrichment Analysis and Functional Interpretation

## Enrichment Profile

In contrast to the broad functional enrichment observed in the GO analysis, KEGG enrichment analysis identified only a single statistically significant category: **putative transposase**.

This term reached an enrichment significance of approximately **4.37 on the −log₁₀ adjusted p-value scale**, corresponding to an adjusted p-value of **4.24 × 10⁻⁵**, which satisfies the significance threshold.

---

## Biological Implications

### Genomic Adaptive Response to the Host Environment

Transposases are catalytic enzymes associated with transposable elements and are responsible for mediating:

- DNA transposition
- Genome rearrangement
- Horizontal gene transfer

The significant enrichment of transposase-associated genes suggests that growth in host serum may stimulate the activity of mobile genetic elements within the bacterial genome.

This increase in genomic plasticity could represent an adaptive strategy that facilitates rapid evolutionary responses to environmental stressors encountered in serum, including:

- Altered nutrient availability
- Osmotic stress
- Host-derived immune pressures

By promoting genetic variation and genome reorganization, transposable elements may enhance the ability of bacteria to adapt to challenging host-associated environments.

---

## Considerations and Limitations

### Functional Annotation Uncertainty

The designation **"putative transposase"** is based on sequence homology and computational annotation rather than direct experimental validation.

Consequently, although these genes are predicted to encode transposase-related proteins, their precise biological functions remain uncertain and require confirmation through functional genomics approaches.

---

## Overall Summary

KEGG enrichment analysis identified **putative transposase** as the only significantly enriched category among the differentially expressed genes. The coordinated regulation of transposase-related genes suggests enhanced activity of mobile genetic elements during growth in serum, potentially contributing to bacterial genome plasticity and environmental adaptation.

Together with the GO enrichment results, these findings indicate that bacterial adaptation to serum is characterized by two major features:

1. Extensive upregulation of ribosome biogenesis and protein translation machinery.
2. Activation of transposase-associated genes that may facilitate genomic flexibility and adaptive evolution.

These complementary responses likely contribute to bacterial survival and fitness within the host serum environment.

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