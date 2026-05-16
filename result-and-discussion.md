## Genome Assembly (Canu)

**Overview & Methods**
We used the **Canu** pipeline to *de novo* assemble long-read sequencing data. The data below covers the first two preparatory phases: **Correction** (generating high-accuracy consensus sequences from raw read overlaps) and **Trimming** (removing unsupported regions and splitting chimeras).

**Key Results**
* **Raw Input:** 100,836 reads (533.8 Mb, ~106.7x coverage).
* **After Correction:** 25,472 highly accurate reads (~40.0x coverage). The read N50 length improved from 7,019 bp to 7,803 bp.
* **After Trimming:** Low-quality ends and reads under 1,000 bp were discarded, resulting in a final polished dataset with **~35.8x coverage**. 
* **Quality Check:** The splitting phase detected **0 chimeric signals** and **0 spur signals**, confirming a very clean library prep.

**Discussion**
The Canu pipeline successfully distilled the raw ~106x coverage down to a highly accurate ~35.8x coverage dataset. The increased N50 length and complete absence of library artifacts confirm that the lowest-quality data has been purged, providing a reliable, optimized foundation for the final assembly phase.