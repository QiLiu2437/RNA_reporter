#!/bin/bash

#################################################################
# This file is used for map RP2 sequence to the BSD.
#################################################################

#Set config
input_bowtie_idx="$1"
input_trimmed_fasta="$2"
output_bowtie_out="$3"
input_BSD_fasta="${4:-$(dirname "$input_bowtie_idx")/BSD_noPolyA.fa}"

#input_bowtie_idx = "${template_folder}/BSD_noPolyA_idx"
#input_trimmed_fasta = "${output_folder}/${SAMPLENAME}_R2_trimmed.fa"
#output_bowtie_out = "${output_folder}/${SAMPLENAME}_BSD_noPolyA_R2_trimmed.bowtie.out"
#input_BSD_fasta = "${template_folder}/BSD_noPolyA.fa"


# use bowtie to map RP2 to BSD (allow two mismatches in seed region)
# bowtie aligns end to end, so the query may not be longer than the reference it is
# aligned to. Short RP2 reads are therefore mapped against the BSD index directly,
# while long RP2 reads are used as the index and the BSD sequence becomes the query.
# Both runs produce the same alignments, only with the two columns swapped.

R2_length=$(awk '!/^>/ {if (length($0) > max) max = length($0)} END {print max+0}' "$input_trimmed_fasta")
BSD_length=$(awk '/^>BSD_noPolyA_trim5_18/ {keep = 1; next} /^>/ {keep = 0} keep {len += length($0)} END {print len+0}' "$input_BSD_fasta")
echo "longest trimmed RP2 read: ${R2_length} bp; BSD_noPolyA_trim5_18 reference: ${BSD_length} bp"

if [ "$R2_length" -le "$BSD_length" ]; then
  echo "RP2 reads are the query, BSD is the reference"
  bowtie -p 8 -a -n 2 -f -x "$input_bowtie_idx" "$input_trimmed_fasta" "$output_bowtie_out"
else
  echo "RP2 reads are longer than the BSD reference: BSD is the query, RP2 reads are the reference"
  bowtie-build --threads 8 -q "$input_trimmed_fasta" "${output_bowtie_out}_RP2_idx"
  bowtie -p 8 -a -n 2 -f -x "${output_bowtie_out}_RP2_idx" "$input_BSD_fasta" "$output_bowtie_out"
  # the RP2 index is only needed for this one alignment, so it is removed again
  rm -f "${output_bowtie_out}_RP2_idx".*.ebwt
fi
