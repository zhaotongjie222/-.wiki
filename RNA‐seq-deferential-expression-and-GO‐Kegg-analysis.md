## Raw Data Processing (QC & Trimming)

**Overview & Methods**
We evaluated raw read quality and performed adapter trimming using **FastQC** and **fastp**. Sample `ERR1797970` is used below as a representative dataset.

**Key Results (Sample: ERR1797970)**
* **Raw Quality (FastQC):** 6,108,011 paired-end reads (151 bp). Base quality was excellent (Phred > 30), but Illumina adapters were detected.
* **Trimming (fastp):** * **Retained Reads:** 12,187,414 total reads (~99.77% survival rate).
  * **Quality Metrics:** Q20 rate reached **99.30%**, and Q30 reached **97.63%**. 
  * **Discarded:** Only ~0.23% of reads were dropped (primarily due to being too short after adapter removal).

**Discussion**
The raw RNA-seq data was natively of very high quality. The `fastp` filtering was highly effective, successfully removing residual Illumina adapters while retaining over 99.7% of the original reads. This polished dataset is clean, robust, and fully optimized for downstream reference mapping.