# Genome Assembly and Annotation (Phases 1-3)

This page documents the upstream bioinformatics pipeline for the *de novo* genome assembly, evaluation, and annotation of the *Enterococcus faecium* E745 strain using PacBio long reads.

---

## 1. Genome Assembly & Polishing (`Assembly.sh`)

[cite_start]The *de novo* assembly was performed using `Canu`, a tool specifically designed for long-read sequencing technologies[cite: 645]. Following the initial draft assembly, a polishing step was executed mapping the reads back to the draft using `minimap2`, followed by variant calling with `bcftools` to generate a high-quality consensus sequence. 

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

GENOME_SIZE="5m"  # [MODIFY] Replace this with the accurate genome size for your bacteria
THREADS=4         # As per the manual, Canu requires 4 cores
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

# ==========================================
# Step 2: Polishing (using Minimap2 + Samtools + BCFtools)
# ==========================================
echo "Starting Polishing steps..."

# 2.1 Mapping reads to draft assembly
echo "Mapping reads to draft assembly using minimap2..."
minimap2 -ax map-pb -t ${THREADS} ${DRAFT_FASTA} ${INPUT_READS} > draft_alignment.sam

# 2.2 Convert and sort (combined command to reduce intermediate large files, per manual suggestion)
echo "Sorting and indexing BAM file..."
samtools view -S -b -@ ${THREADS} draft_alignment.sam | samtools sort -@ ${THREADS} -o draft_alignment.sorted.bam
samtools index draft_alignment.sorted.bam

# 2.3 Variant calling
echo "Calling variants using BCFtools..."
bcftools mpileup -Ou -f ${DRAFT_FASTA} draft_alignment.sorted.bam | \
bcftools call -mv -Oz -o variants_calls.vcf.gz
bcftools index variants_calls.vcf.gz

# 2.4 Generate final consensus sequence
echo "Applying corrections to generate final polished assembly..."
bcftools consensus -f ${DRAFT_FASTA} variants_calls.vcf.gz > ${OUTPUT_DIR}/${PREFIX}_polished_assembly.fasta

# ==========================================
# Clean up intermediate large files
# ==========================================
echo "Cleaning up intermediate sam file..."
rm draft_alignment.sam

echo "Phase 2 Pipeline successfully completed!"

#!/bin/bash -l
#SBATCH -A uppmax2026-1-61
#SBATCH -p pelle
#SBATCH -c 2
#SBATCH -t 02:00:00
#SBATCH -J eval_canu_assembly
#SBATCH --mail-type=ALL
#SBATCH --output=%x.%j.out

# Load specified software modules
module load QUAST/5.3.0-gfbf-2024a
module load MUMmer/4.0.1-GCCcore-13.3.0
module load BUSCO/5.8.2-gfbf-2024a

# Switch to the analysis working directory
cd /gorilla/home/tozh3226/E745_analysis_results/

# Your Canu assembly result file
CANU_DIR="/gorilla/home/tozh3226/E745_analysis_results/bacteria_canu_out"
ASSEMBLY_FILE="/gorilla/home/tozh3226/E745_analysis_results/bacteria_canu_out/bacteria.contigs.fasta" # Remember to modify this to your actual prefix

# Core modification: Define dual reference genomes
# 1. Official E745 genome for accurate assembly error rate calculation
REFERENCE_QUAST="/gorilla/home/tozh3226/wiki/Pacbio/reference/E745/E745_official_reference.fasta"
# 2. Closely related Aus0004 genome for synteny and evolutionary variation comparison
REFERENCE_MUMMER="/gorilla/home/tozh3226/wiki/Pacbio/reference/Aus0004/Aus0004_reference.fasta"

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

#!/bin/bash -l
#SBATCH -A uppmax2026-1-61
#SBATCH -p pelle
#SBATCH -c 2
#SBATCH -t 01:00:00
#SBATCH -J prokka_annotation
#SBATCH --output=%x.%j.out

# Load modules
module load prokka/1.14.5-gompi-2024a

# Define paths
# Your Canu assembly result file
ASSEMBLY="/gorilla/home/tozh3226/E745_analysis_results/bacteria_canu_out/bacteria.contigs.fasta"
# The downloaded reference genome (as annotation reference)
REFERENCE="/gorilla/home/tozh3226/wiki/Pacbio/reference/Aus0004/Aus0004_reference.fasta"
# Output directory
OUTDIR="prokka_annotation_E745"

# Run Prokka
# Note: For Enterococcus faecium, we specify genus and species to improve accuracy
prokka --outdir $OUTDIR \
       --prefix E745_ann \
       --kingdom Bacteria \
       --genus Enterococcus \
       --species faecium \
       --proteins $REFERENCE \
       $ASSEMBLY

echo "Annotation complete! Output file: $OUTDIR/E745_ann.gff"

#!/bin/bash

#SBATCH -A uppmax2026-1-61
#SBATCH -p pelle
#SBATCH -n 2
#SBATCH -t 14:00:00
#SBATCH -J E745_eggNOG
#SBATCH --mail-type=ALL
#SBATCH --output=%x.%j.out
#SBATCH --error=%x.%j.err

module purge
module load eggnog-mapper/2.1.12-foss-2024a

# Input files
PROKKA_DIR="/home/tozh3226/wiki/Pacbio/prokka_annotation_E745"
PROTEIN_FASTA="${PROKKA_DIR}/E745_ann.faa"

# Output directory
OUT_DIR="${PWD}/eggnog_output"
mkdir -p "${OUT_DIR}"

OUT_PREFIX="E745_eggNOG"

# Correct database directory
EGGNOG_DATA_DIR="/gorilla/dataset/eggNOG_data/5.0.0/rackham"

echo "Checking database..."

if [ ! -f "${EGGNOG_DATA_DIR}/eggnog_proteins.dmnd" ]; then
    echo "ERROR: eggnog_proteins.dmnd not found"
    exit 1
fi

echo "Start eggNOG-mapper..."

emapper.py \
    -i "${PROTEIN_FASTA}" \
    -m diamond \
    --itype proteins \
    --data_dir "${EGGNOG_DATA_DIR}" \
    --output "${OUT_PREFIX}" \
    --output_dir "${OUT_DIR}" \
    --cpu 2 \
    --tax_scope bacteria \
    --go_evidence non-electronic \
    --override

echo "eggNOG-mapper finished"

#!/bin/bash -l

#SBATCH -A uppmax2026-1-61
#SBATCH -p pelle
#SBATCH -c 2
#SBATCH -t 14:00:00
#SBATCH -J E745_eggNOG_MUMmer
#SBATCH --mail-type=ALL
#SBATCH --output=%x.%j.out

# Load modules
module load eggnog-mapper/2.1.12-foss-2024a
module load MUMmer/4.0.1-GCCcore-13.3.0

# ---------------------------------------------------------
# 1. Set file path variables
# ---------------------------------------------------------
# Prokka result directory and assembly file (from your input)
PROKKA_DIR="/gorilla/home/tozh3226/wiki/Pacbio/prokka_annotation_E745"
ASSEMBLY="/gorilla/home/tozh3226/E745_analysis_results/bacteria_canu_out/bacteria.contigs.fasta"

# Automatically find the protein sequence file (.faa) generated by Prokka
PROTEIN_FASTA=$(ls ${PROKKA_DIR}/*.faa | head -n 1)

# [Needs manual modification] Specify the path to the Clade A-1 reference genome
REF_GENOME="/gorilla/home/tozh3226/wiki/Pacbio/reference/E745/E745_official_reference.fasta"

# Output directory setting (recommended to output to current working directory)
OUT_DIR=$(pwd)

# ---------------------------------------------------------
# 2. Run eggNOG-mapper for functional enrichment annotation
# ---------------------------------------------------------
echo "Starting eggNOG-mapper analysis..."
emapper.py -i ${PROTEIN_FASTA} \
           --output E745_eggNOG \
           --output_dir ${OUT_DIR} \
           --cpu 2 \
           --itype proteins
echo "eggNOG-mapper finished."

# ---------------------------------------------------------
# 3. Run MUMmer for synteny analysis
# ---------------------------------------------------------
echo "Starting MUMmer synteny analysis..."

# Use nucmer for whole-genome alignment
nucmer --prefix=${OUT_DIR}/E745_vs_ref ${REF_GENOME} ${ASSEMBLY}

# Generate coordinates table (convenient for later viewing specific alignment positions)
show-coords -r -c -l ${OUT_DIR}/E745_vs_ref.delta > ${OUT_DIR}/E745_vs_ref.coords

# Use -R and -Q to generate mummerplot according to the manual
mummerplot -R ${REF_GENOME} -Q ${ASSEMBLY} \
           --prefix=${OUT_DIR}/E745_vs_ref \
           --png \
           ${OUT_DIR}/E745_vs_ref.delta
echo "MUMmer analysis finished."
