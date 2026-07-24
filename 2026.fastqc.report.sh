#!/bin/bash
#SBATCH --job-name=fastqc_raw
#SBATCH --output=/blue/jdellis/krdeutsch/2026.RNASeq/logs/fastqc.log/%x_%j.log
#SBATCH --mail-user=krdeutsch@ufl.edu
#SBATCH --mail-type=FAIL,END
#SBATCH --mem-per-cpu=10gb
#SBATCH --time=96:00:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=24

module load fastqc
module load multiqc

indir=/orange/jdellis/krdeutsch/Be-eRNA_Bioinformatics/2026.full.RNASeq/GE-8944-CJack/2026.raw.fastq
outdir=/blue/jdellis/krdeutsch/2026.RNASeq/raw.fastqc

for file in "$indir"/*.fastq.gz; do
    base=$(basename "$file" .fastq.gz)
    fastqc_zip="${outdir}/${base}_fastqc.zip"
    fastqc_html="${outdir}/${base}_fastqc.html"

    if [[ -f "$fastqc_zip" || -f "$fastqc_html" ]]; then
        echo "Skipping $file — FastQC output already exists"
    else
        echo "Running FastQC on $file"
        fastqc -t "$SLURM_CPUS_PER_TASK" -o "$outdir" "$file"
    fi
done

multiqc "$outdir" -o "$outdir"
