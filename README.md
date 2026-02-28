# Brown-Genome_Assembly_Pipeline


# Tools Used

Bowtie2 – indexing the HCMV reference genome and mapping reads
SPAdes – assembling mapped reads into contigs
BLAST+ – comparing longest contigs against a Betaherpesvirinae reference database
Biopython – parsing FASTQ and FASTA files, extracting the longest contigs

# notes / credit 
used mostly class slides and panopto, with websites lke https://snakemake.readthedocs.io/en/stable/ to help with snakemake commands

I found the OS module looking on youtube trying to set this code and essencilal it allows you to interact with the operating system to handle files and run shell commands from python. i used this to run python commands from snakemake https://www.youtube.com/watch?v=Zg7380ZOGfM&t=26s&cue_points=0%3A39.355%2C1%3A0.224%2C2%3A0.754%2C3%3A15.323%2C4%3A18.105%2C5%3A25.001%2C6%3A34.680%2C7%3A36.442%2C8%3A36.797%2C9%3A38.448

# Betaherpesvirinae references 
I used : Roseolovirus humanbeta6a isolate AA-80, partial genome (PX645526.1)
Proboscivirus elephantidbeta1 isolate EEHV1B_AUP_01_2023, complete genome (PX651398.1)
Human herpesvirus 5 strain Merlin, complete genome (NC_006273.2)
i got them from NCBI
