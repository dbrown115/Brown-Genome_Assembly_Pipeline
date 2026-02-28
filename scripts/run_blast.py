# scripts/run_blast.py
import sys
import os

# input: longest contig fasta
query_file = sys.argv[1]
# output: blast text
output_file = sys.argv[2]

# extract sample name from path
sample = os.path.basename(os.path.dirname(query_file))

# run BLAST using the local Betaherpesvirinae database
os.system(
    f"blastn -query {query_file} "
    f"-db data/blast_db/Betaherpesvirinae_db "
    "-outfmt '6 sacc pident length qstart qend sstart send bitscore evalue stitle' "
    f"-max_target_seqs 5 > {output_file}"
)

# read BLAST results
with open(output_file, "r") as f:
    blast_lines = f.readlines()

# rewrite with headers: sample + column names
with open(output_file, "w") as f:
    f.write(f"{sample}:\n")  # sample header
    f.write("sacc\tpident\tlength\tqstart\tqend\tsstart\tsend\tbitscore\tevalue\tstitle\n")
    f.writelines(blast_lines)