# ------- presetup -------
samples = ["SRR5660030", "SRR5660033", "SRR5660044", "SRR5660045"]
read_dir = "data"
ref_dir = "data/reference"
results_dir = "results"

# ------- final target -------
rule all:
    input:
        results_dir + "/PipelineReport.txt"  # final output report combining all stats and blast

# ------- question 2a download genome -------
rule download_genome:
    output:
        genome = ref_dir + "/hcmv_genome.fasta"
    shell:
        "mkdir -p {ref_dir} && "
        "wget -O {ref_dir}/hcmv_genome.fasta.gz "
        "https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/000/845/245/"
        "GCF_000845245.1_ViralProj14559/GCF_000845245.1_ViralProj14559_genomic.fna.gz && "
        "gunzip -c {ref_dir}/hcmv_genome.fasta.gz > {output.genome}"

# ------- question 2b build bowtie2 index -------
rule build_bowtie2_index:
    input:
        genome = ref_dir + "/hcmv_genome.fasta"
    output:
        ref_dir + "/hcmv_index.1.bt2"
    shell:
        "bowtie2-build {input.genome} {ref_dir}/hcmv_index"

# ------- question 2c map reads -------
rule bowtie2_map:
    input:
        r1 = read_dir + "/{sample}_1_sample.fastq",
        r2 = read_dir + "/{sample}_2_sample.fastq",
        index = ref_dir + "/hcmv_index.1.bt2"
    output:
        bam = results_dir + "/bowtie2/{sample}.bam"
    shell:
        "mkdir -p {results_dir}/bowtie2 && "
        "bowtie2 -x {ref_dir}/hcmv_index "
        "-1 {input.r1} -2 {input.r2} | samtools view -bS - > {output.bam}"

# ------- question 2d extract mapped reads -------
rule extract_mapped_reads:
    input:
        bam = results_dir + "/bowtie2/{sample}.bam"
    output:
        r1 = results_dir + "/mapped_fastq/{sample}_1.fastq",
        r2 = results_dir + "/mapped_fastq/{sample}_2.fastq"
    shell:
        "mkdir -p {results_dir}/mapped_fastq && "
        "samtools fastq -1 {output.r1} -2 {output.r2} {input.bam}"

# ------- question 3 spades assembly -------
rule spades_assembly:
    input:
        r1 = results_dir + "/mapped_fastq/{sample}_1.fastq",
        r2 = results_dir + "/mapped_fastq/{sample}_2.fastq"
    output:
        contigs = results_dir + "/spades/{sample}/contigs.fasta"
    shell:
        "mkdir -p {results_dir}/spades/{wildcards.sample} && "
        "spades.py -1 {input.r1} -2 {input.r2} --only-assembler -k 99 "
        "-o {results_dir}/spades/{wildcards.sample}"

# ------- question 4 contig stats -------
rule contig_stats:
    input:
        contigs = results_dir + "/spades/{sample}/contigs.fasta"
    output:
        stats = results_dir + "/stats/{sample}_stats.txt"
    shell:
        "mkdir -p {results_dir}/stats && "
        "python scripts/contig_stats.py {input.contigs} {output.stats}"

# ------- question 5 blast (fixed) -------
rule blast_longest_contig:
    input:
        contigs = results_dir + "/spades/{sample}/contigs.fasta"
    output:
        blast = results_dir + "/blast/{sample}_blast.txt"
    shell:
        "mkdir -p {results_dir}/blast && "
        "python scripts/get_longest_contig.py {input.contigs} longest_contig.fasta && "
        "blastn -query longest_contig.fasta "
        "-db data/blast_db/Betaherpesvirinae_db "
        "-outfmt '6 sacc pident length qstart qend sstart send bitscore evalue stitle' "
        "-max_target_seqs 5 > {output.blast} && "
        "sed -i '1i {wildcards.sample}:' {output.blast} && "
        "sed -i '2i sacc\\tpident\\tlength\\tqstart\\tqend\\tsstart\\tsend\\tbitscore\\tevalue\\tstitle' {output.blast}"

# ------- generate report -------
rule generate_report:
    input:
        stats = expand(results_dir + "/stats/{sample}_stats.txt", sample=samples),
        blast = expand(results_dir + "/blast/{sample}_blast.txt", sample=samples)
    output:
        report = results_dir + "/PipelineReport.txt"
    shell:
        "cat {input.stats} {input.blast} > {output.report}"