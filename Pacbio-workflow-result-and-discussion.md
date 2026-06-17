## Genome Assembly

**Overview & Methods**
We used the **Canu** pipeline to *de novo* assemble long-read sequencing data. The data below covers the first two preparatory phases: **Correction** (generating high-accuracy consensus sequences from raw read overlaps) and **Trimming** (removing unsupported regions and splitting chimeras).

**Key Results**
* **Raw Input:** 100,836 reads (533.8 Mb, ~106.7x coverage).
* **After Correction:** 25,472 highly accurate reads (~40.0x coverage). The read N50 length improved from 7,019 bp to 7,803 bp.
* **After Trimming:** Low-quality ends and reads under 1,000 bp were discarded, resulting in a final polished dataset with **~35.8x coverage**. 
* **Quality Check:** The splitting phase detected **0 chimeric signals** and **0 spur signals**, confirming a very clean library prep.

**Discussion**
The Canu pipeline successfully distilled the raw ~106x coverage down to a highly accurate ~35.8x coverage dataset. The increased N50 length and complete absence of library artifacts confirm that the lowest-quality data has been purged, providing a reliable, optimized foundation for the final assembly phase.

##code

```bash
#!/bin/bash -l
#SBATCH -A uppmax2026-1-61
#SBATCH -p pelle
#SBATCH -c 4
#SBATCH -t 05:00:00
#SBATCH -J pacbio_assembly_polishing
#SBATCH --mail-type=ALL
#SBATCH --output=%x.%j.out

# ==========================================
# Step 0: Load necessary environment (Modules)
# ==========================================
module load canu/2.3-GCCcore-13.3.0-Java-17
module load minimap2/2.30-GCCcore-13.3.0
module load SAMtools/1.22.1-GCC-13.3.0
module load BCFtools/1.22.1-GCC-13.3.0

# ==========================================
# Path and environment variable settings
# ==========================================
INPUT_DIR="/crex/proj/uppmax2026-1-61/Genome_Analysis/1_Zhang_2017/genomics_data/PacBio"
OUTPUT_DIR="/gorilla/home/tozh3226/E745_analysis_results"

mkdir -p ${OUTPUT_DIR}
cd ${OUTPUT_DIR}

GENOME_SIZE="5m" 
THREADS=4        
PREFIX="bacteria"
INPUT_READS="${INPUT_DIR}/*.subreads.fastq.gz"

# ==========================================
# Step 1: Genome Assembly (using Canu)
# ==========================================
echo "Starting Canu Assembly..."

# Added useGrid=false and maxThreads=4 as required by the manual
canu \
    -p ${PREFIX} \
    -d ${OUTPUT_DIR}/${PREFIX}_canu_out \
    genomeSize=${GENOME_SIZE} \
    useGrid=false \
    maxThreads=${THREADS} \
    -pacbio ${INPUT_READS}

echo "Canu Assembly phase finished."

DRAFT_FASTA="${OUTPUT_DIR}/${PREFIX}_canu_out/${PREFIX}.contigs.fasta"
if [ ! -f "$DRAFT_FASTA" ]; then
    echo "Error: Draft assembly not found at ${DRAFT_FASTA}. Exiting."
    exit 1
fi
```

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
Using `nucmer`, we aligned our assembled contigs against the reference genome. The resulting `.delta` file revealed **31 distinct alignment groups** between our 12 contigs and the reference's multiple sequences (main chromosome + plasmids). 

* **Main Chromosome Alignment:** The largest assembled contig mapped almost entirely and contiguously to the primary reference chromosome. The dot plot displays a prominent, continuous diagonal line for this sequence, indicating excellent synteny and a single large collinear block.
* **Plasmid/Element Alignments:** The remaining smaller contigs successfully mapped to various secondary reference sequences. This indicates that these shorter assembled sequences likely represent distinct plasmids or mobile genetic elements associated with the genome.
* A visual dot plot was generated via `mummerplot` to map these collinear blocks graphically, confirming both the primary genomic structure and the presence of accessory elements.
<img width="800" height="800" alt="E745_vs_ref" src="https://github.com/user-attachments/assets/72eb3e0b-9ddf-4d1b-800e-6e81b4891534" />

#### D. Dot Plot Interpretation
This figure compares the *de novo* PacBio genome assembly against a reference genome to assess structural consistency and overall assembly quality.

* **Axes** The X-axis represents reference genome segments, while the Y-axis displays the newly assembled contigs, utilizing default nomenclature typical of long-read assemblers like Canu or Flye.
* **Purple Diagonal Alignments:** These signify primary, high-confidence regions of synteny. The presence of a long, unbroken continuous diagonal indicates that a single contig successfully captures almost the entirety of the main reference chromosome, demonstrating excellent assembly continuity. The smaller purple clusters in the corner correspond to additional replicons, such as plasmids.
* **Light Blue Scattered Dots:** These represent secondary, multi-mapping alignments. They indicate widespread repetitive elements that map to multiple genomic locations.

**Conclusion:** The assembly demonstrates high quality and continuity, characterized by strong structural collinearity and minimal fragmentation. Furthermore, the mapping of highly repetitive regions underscores the distinct advantage of utilizing long-read PacBio sequencing to successfully resolve and scaffold these complex genomic structures.

##code
```
module load QUAST/5.3.0-gfbf-2024a
module load MUMmer/4.0.1-GCCcore-13.3.0
module load BUSCO/5.8.2-gfbf-2024a

cd /gorilla/home/tozh3226/E745_analysis_results/
CANU_DIR="/gorilla/home/tozh3226/E745_analysis_results/bacteria_canu_out"
ASSEMBLY_FILE="/gorilla/home/tozh3226/E745_analysis_results/bacteria_canu_out/bacteria.contigs.fasta" 

# ==========================================
# 1. QUAST Evaluation (verify assembly accuracy using E745 official reference)
# ==========================================
quast.py $ASSEMBLY_FILE -r $REFERENCE_QUAST -o quast_results -t 2

# ==========================================
# 2. BUSCO Evaluation
# ==========================================
busco -i $ASSEMBLY_FILE -l bacteria_odb10 -o busco_results -m genome -c 2

# ==========================================
# 3. MUMmerplot Evaluation (synteny comparison using Aus0004 reference)
# ==========================================
nucmer --prefix=mummer_aln $REFERENCE_MUMMER $ASSEMBLY_FILE
mummerplot --png -R $REFERENCE_MUMMER -Q $ASSEMBLY_FILE --prefix=mummer_plot mummer_aln.delta

```
---
