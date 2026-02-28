# scripts/get_longest_contig.py
from Bio import SeqIO
import sys

contigs_file = sys.argv[1]  # SPAdes contigs fasta
output_file = sys.argv[2]   # longest contig fasta

longest = None
max_len = 0

for record in SeqIO.parse(contigs_file, "fasta"):
    if len(record.seq) > max_len:
        max_len = len(record.seq)
        longest = record

with open(output_file, "w") as out:
    SeqIO.write(longest, out, "fasta")