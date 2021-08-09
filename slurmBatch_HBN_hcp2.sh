#!/bin/bash
#SBATCH --partition=week
#SBATCH --job-name=hcp2_HBN_Site-SI
#SBATCH --ntasks=1 --nodes=1
#SBATCH --mem-per-cpu=15000
#SBATCH --time=23:59:00
#SBATCH --mail-type=ALL
#SBATCH --mail-user=sara.sanchez.alonso@yale.edu

export Site
${HBNCode}/ProcessingHBN.sh \
--path="${StudyFolder}" \
--subjects="${CASE}" \
--function="hcp2" \
--overwrite="${Overwrite}" \
--site="${Site}"




