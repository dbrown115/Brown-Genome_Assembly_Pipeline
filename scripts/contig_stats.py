# scripts/contig_stats.py
import sys
from Bio import SeqIO

contigs_file = sys.argv[1]
output_file = sys.argv[2]

# get sample name from file path
# assumes path like results/spades/SRR5660030/contigs.fasta
sample = contigs_file.split("/")[-2]

# calculate contig stats
num_contigs = 0
total_bp = 0

for record in SeqIO.parse(contigs_file, "fasta"):
    if len(record.seq) > 1000:
        num_contigs += 1
        total_bp += len(record.seq)

# write stats to output
with open(output_file, "w") as out:
    out.write(f"In the assembly of sample {sample}, there are {num_contigs} contigs > 1000 bp and {total_bp} total bp\n")