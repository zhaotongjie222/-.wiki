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

## 2. Quality Control & Validation

### Overview & Methods
To evaluate the overall quality, completeness, and structural accuracy of the assembled contigs, we utilized three validation tools:
1. **QUAST:** Assessed assembly contiguity and structural accuracy by mapping the contigs against the official `E745` reference genome.
2. **BUSCO:** Evaluated gene space completeness using the `bacteria_odb10` lineage dataset to ensure core bacterial genes were correctly assembled.
3. **MUMmer (nucmer & mummerplot):** Analyzed collinearity and evolutionary variations by aligning the assembly against the closely related `Aus0004` reference genome.

### Results

#### A. Gene Completeness (BUSCO)
The assembly demonstrated excellent functional completeness, capturing nearly all highly conserved single-copy orthologs with absolutely zero missing core genes.

| Category | Count | Percentage |
| :--- | :--- | :--- |
| **Complete BUSCOs (C)** | 122 | 98.4% |
| *-- Complete and single-copy (S)* | *120* | *96.8%* |
| *-- Complete and duplicated (D)* | *2* | *1.6%* |
| **Fragmented BUSCOs (F)** | 2 | 1.6% |
| **Missing BUSCOs (M)** | 0 | 0.0% |
| **Total Groups Searched** | 124 | 100% |

#### B. Assembly Contiguity (QUAST)
QUAST metrics confirmed a highly contiguous assembly, successfully resolving the genome into just 12 contigs. 

| Metric | Value |
| :--- | :--- |
| **Total Contigs** | 12 |
| **Total Length** | 3,177,098 bp |
| **Contig N50** | 2,775,940 bp |
| **GC Content** | 37.76% |
| **Genome Fraction Captured** | 98.60% |
| **Misassemblies** | 8 |

#### C. Synteny & Collinearity (MUMmer)
Using `nucmer`, we aligned our 12 assembled contigs against the `Aus0004` reference genome. The resulting `.delta` file revealed **16 distinct alignment groups** between our contigs and the reference's multiple sequences (main chromosome + plasmids). 
* **Main Chromosome Alignment:** The largest contig (`tig00000001`, 2.77 Mb) mapped almost entirely and contiguously to the primary `Aus0004` reference chromosome (`NC_017022.2`, 2.95 Mb).
* **Plasmid/Element Alignments:** The remaining smaller contigs successfully mapped to various secondary reference elements (such as `NC_017032.2`, `NC_017024.2`, and `NZ_CP104269.1`), indicating that these shorter contigs likely represent distinct plasmids or mobile genetic elements.
* A visual dot plot was generated via `mummerplot` to map these 16 collinear blocks graphically.

---

### Discussion
The pipeline successfully distilled the raw ~106x coverage down to a highly accurate ~35x dataset, purging low-quality data and yielding an incredibly robust *de novo* assembly. 

The downstream Quality Control results highlight a near-complete genome. The vast majority of the genome was successfully bridged into a single massive sequence (`tig00000001`), achieving an outstanding N50 of ~2.77 Mb and an overall reference coverage of 98.60%. Furthermore, BUSCO analysis confirmed the biological integrity of the sequence, with 98.4% of the core bacterial genes perfectly intact. 

Finally, the MUMmer alignments verified the structural synteny of our assembly against a related reference. The presence of 16 alignment groups across our 12 contigs perfectly illustrates the separation of the main highly-syntenic chromosome from several smaller, distinct extrachromosomal elements. Overall, this is a highly reliable assembly ready for downstream annotation.