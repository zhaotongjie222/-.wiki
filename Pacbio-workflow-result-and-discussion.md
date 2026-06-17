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
Using `nucmer`, we aligned our assembled contigs against the reference genome. The resulting `.delta` file revealed **12 distinct alignment groups** . 
<img width="800" height="800" alt="E745_vs_ref" src="https://github.com/user-attachments/assets/ab837c84-ab59-46f2-9448-45f92263d7c1" />

grep "^>" "/gorilla/home/tozh3226/wiki/RNA/Code/Pacbio/E745_vs_ref_filtered.delta"
>NZ_CP014529.1 tig00000001 2765010 2775940
>NZ_CP014535.1 tig00000001 65558 2775940
>NZ_CP014530.1 tig00000002 223688 218560
>NZ_CP014534.1 tig00000002 55167 218560
>NZ_CP014534.1 tig00000003 55167 30565
>NZ_CP014534.1 tig00000004 55167 14566
>NZ_CP014530.1 tig00000004 223688 14566
>NZ_CP014531.1 tig00000005 32423 40013
>NZ_CP014534.1 tig00000006 55167 15219
>NZ_CP014535.1 tig00000007 65558 25326
>NZ_CP014533.1 tig00000008 17254 15966
>NZ_CP014535.1 tig00000010 65558 7497
>NZ_CP014530.1 tig00000011 223688 10953
>NZ_CP014532.1 tig00000012 9310 15452
>NZ_CP014532.1 tig00000013 9310 7041


## Reference and Query Genome Overview

The MUMmer (NUCmer) dot plot compares the PacBio de novo assembly against the reference genome.

**Reference genome (REF, x-axis)**

- Consists of **7 replicons**, including:
  - 1 main chromosome
  - 6 plasmids
- Replicons are ordered from largest to smallest along the x-axis.

**Query genome (QRY, y-axis)**

- Consists of **12 contigs** generated from PacBio sequencing.
- Contigs are ordered from largest to smallest along the y-axis.

The final two numerical columns in the alignment summary represent the total sequence length (bp) of the corresponding reference and query sequences.

---

## Chromosome-Level Assembly: tig00000001

The largest assembled contig, **tig00000001**, has a length of **2,775,940 bp**, which closely matches the reference chromosome **NZ_CP014529.1**, differing by only approximately **10.9 kb**.

In the dot plot, this contig corresponds to the longest diagonal alignment spanning nearly the entire chromosome. Indicate strong collinearity between assembly and reference with no large-scale inversions, translocations and substantial chromosomal rearrangements.

These results indicate that the primary chromosome has been assembled into a single highly contiguous contig with excellent structural accuracy.

In addition to chromosome alignment, tig00000001 exhibits secondary alignments to plasmid **NZ_CP014535.1**. This suggests the presence of homologous sequences shared between the chromosome and plasmid.

---

## tig00000002

The second-largest contig, **tig00000002** aligns primarily to plasmid **NZ_CP014530.1**.

The close agreement in sequence length indicates that this contig represents a nearly complete reconstruction of the corresponding plasmid.

Additional alignments are observed between tig00000002 and plasmid **NZ_CP014534.1**.

These shared alignments likely reflect homologous regions conserved among plasmids.

The overall alignment pattern supports a high-quality assembly of the major plasmid replicon.

---

## Small Contigs and Plasmid Replicons

The remaining contigs (**tig00000003 – tig00000013**) range from approximately **7 kb to 40 kb** and primarily align to the smaller reference plasmids:

- NZ_CP014531.1
- NZ_CP014532.1
- NZ_CP014533.1
- NZ_CP014534.1
- NZ_CP014535.1

Several contigs, including **tig00000008** and **tig00000012**, exhibit lengths similar to their corresponding reference plasmids, suggesting near-complete plasmid assemblies.

However, many smaller contigs are shorter than the full length of their reference plasmids, indicating either:

- Fragmented plasmid assembly,
- Partial plasmid recovery,
- Or unresolved repetitive regions preventing complete circularization.

A common feature observed in the alignment is that individual contigs frequently align to multiple plasmids.

Consequently, these cross-alignments should not be interpreted as evidence of assembly errors but rather as reflections of genuine sequence homology among plasmid replicons.

---

Overall, the assembly exhibits high contiguity, strong structural accuracy, and reliable representation of both chromosomal and plasmid components, making it suitable for downstream comparative genomics and functional analyses.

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
