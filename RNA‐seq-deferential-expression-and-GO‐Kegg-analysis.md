## Raw Data Processing (QC & Trimming)

**Overview & Methods**
We evaluated raw read quality and performed adapter trimming using **FastQC** and **fastp**. Sample `ERR1797970` is used below as a representative dataset.

**Results(Sample: ERR1797970)**
* **Raw Quality (FastQC):** 2.6 Gbp reads. Base quality Phred > 30, but Illumina adapters were detected.
* **reads filteration and Trimming (fastp):** * **Retained Reads:** 12,187,414 total reads (~99.77% survival rate).
  * **Quality Metrics:** Q20 rate reached **99.30%**, and Q30 reached **97.63%**. 
  * **Discarded:** Only ~0.23% of reads were dropped .
  * **Total Reads and Reads length after** 2 Gbp reads without adapter


**Discussion**
The raw RNA-seq data was natively of very high quality. The `fastp` filtering was highly effective, successfully removing residual Illumina adapters while retaining over 99.7% of the original reads. This polished dataset is clean, robust, and fully optimized for downstream reference mapping.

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
* **The "NoFeatures" Anomaly:** Reads that mapped perfectly to the genome but did *not* land inside annotated genes show a severe polarization:
  * **Group 1 (969-971):** Generated ~17 million unassigned reads.
  * **Group 2 (972-974):** Generated only ~4 million unassigned reads.
  * *Analysis:* This stark difference strongly implies biological variation between the groups or a technical artifact .
* **Normal Ambiguity:** Roughly 1M to 1.8M reads per sample were dropped because they mapped to regions where two or more genes overlap. This is a standard and expected phenomenon in dense bacterial genomes .

**Conclusion**
Overall, the mapping and quantification phases were successful. We have generated a high-quality, high-depth count matrix that is fully prepared for downstream differential expression analysis using tools DESeq2.