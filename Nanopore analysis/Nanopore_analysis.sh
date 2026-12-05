#!/bin/bash

# Configuration (edit the values below before running)
# Example: for the NC-3'UTR group in barcode09, set Nanopore_FASTQ_folder to ".../fastq_pass/barcode09" and Sample_name to "NC-3UTR".
Nanopore_FASTQ_folder="/path/to/fastq_pass/barcodeXX"   # folder containing the .fastq.gz files of one barcode
Sample_name="sample_name"                                # prefix for all output files
merged_FASTQ_folder="/path/to/merged_fastq"              # folder for the merged .fq.gz file
template_BSD_file="/path/to/BSD-mCMV_noPolyA.fa"         # BSD-mCMV template sequence (FASTA)
output_folder="/path/to/output"                          # folder for the .sam output files

# The Oxford Nanopore Technologies sequencing results comes as mutiple .fastq.gz files in a folder. Therefore, we should fuse them into a single file for convenience.
cat "${Nanopore_FASTQ_folder}"/*.fastq.gz > "${merged_FASTQ_folder}/${Sample_name}_pass_merged.fq.gz"

# Minimap2 are used for mapping the long reads from Nanopore sequencing. 
minimap2 -p 0.8 -ax map-ont -t 24 "${template_BSD_file}" "${merged_FASTQ_folder}/${Sample_name}_pass_merged.fq.gz" > "${output_folder}/${Sample_name}_pass_merged_p0.8_BSD.sam"

# The reads that successfully map to the BSD template are extracted by using the template file name.
grep -v "^@" "${output_folder}/${Sample_name}_pass_merged_p0.8_BSD.sam" | grep -P "\tBSD-mCMV\t" > "${output_folder}/${Sample_name}_chimeric_read.sam"

#Finally, the reads in the .sam file are analyzed manually using BLAT.
