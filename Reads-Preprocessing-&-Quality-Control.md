# RNA-Seq Upstream Analysis (Phase 4)

This page details the upstream processing of the RNA-Seq data for *Enterococcus faecium* E745. The goal of this phase is to quantify gene expression under two conditions: human serum and Brain Heart Infusion (BH) rich medium.

All scripts used for quality control, mapping, and read counting are documented below.

---

## 1. Reads Preprocessing & Quality Control

The raw Illumina RNA-seq reads must be processed to remove adapters and low-quality bases before alignment. `fastp` was utilized in this pipeline for its speed and integrated quality reporting.

### Serum Samples QC Script (`QC_trimming.sh`)
This script processes the serum samples (ERR1797969 - ERR1797971).

```bash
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

echo "Pipeline complete for Serum samples!"

#!/bin/bash -l

#SBATCH -A uppmax2026-1-61
#SBATCH -p pelle
#SBATCH -c 2
# Request enough time to run 3 samples
#SBATCH -t 06:00:00
#SBATCH -J rnaseq_qc_fastp_bh
#SBATCH --mail-type=ALL
#SBATCH --output=%x.%j.out

# Load fastp module
module load fastp/1.0.1-GCC-13.3.0

# Define base directory for input data
BASE_DIR="/crex/proj/uppmax2026-1-61/Genome_Analysis/1_Zhang_2017/transcriptomics_data"
BH_DIR="${BASE_DIR}/RNA-Seq_BH"

# Output directory
OUT_BASE="/proj/uppmax2026-1-61/nobackup/work/tozh3226/Phase1_RNA"

# Create subdirectories
mkdir -p ${OUT_BASE}/Trimmed_reads
mkdir -p ${OUT_BASE}/fastp_reports

# Define sample prefixes (BH)
BH_SAMPLES=("ERR1797972" "ERR1797973" "ERR1797974")

echo "Starting fastp pipeline for bh samples..."

# Process BH samples
for SAMPLE in "${BH_SAMPLES[@]}"; do
    echo "Processing $SAMPLE..."
    
    # Raw file paths
    RAW_R1="${BH_DIR}/raw/${SAMPLE}_1.fastq.gz"
    RAW_R2="${BH_DIR}/raw/${SAMPLE}_2.fastq.gz"
    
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

echo "Pipeline complete for bh samples!"

#!/bin/bash -l

#SBATCH -A uppmax2026-1-61
#SBATCH -p pelle
#SBATCH -c 4
#SBATCH -t 04:00:00
#SBATCH -J bwamem2_rna_mapping
#SBATCH --mail-type=ALL
#SBATCH --output=%x.%j.out

# Load modules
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

echo "All mapping jobs completed successfully!"
#!/bin/bash -l
#SBATCH -A uppmax2026-1-61
#SBATCH -p pelle
#SBATCH -c 2
#SBATCH -t 01:00:00
#SBATCH -J featureCounts
#SBATCH --mail-type=ALL
#SBATCH --output=%x.%j.out

# Load the required modules
module load R-bundle-Bioconductor/3.20-foss-2024a-R-4.4.2
module load Subread/2.1.1-GCC-13.3.0

# Define working directory
WORKDIR="/crex/proj/uppmax2026-1-61/nobackup/work/tozh3226/Phase1_RNA/Mapping"
cd $WORKDIR

# Define annotation file
ANNOTATION="/gorilla/home/tozh3226/wiki/Pacbio/prokka_annotation_E745/E745_ann_rmovedd.gff"

# Run featureCounts
featureCounts -T 2 -p -t CDS -g locus_tag -a $ANNOTATION -o read_counts_matrix.txt ERR1797969.sorted.bam ERR1797970.sorted.bam ERR1797971.sorted.bam ERR1797972.sorted.bam ERR1797973.sorted.bam ERR1797974.sorted.bam