#!/bin/bash
#SBATCH --partition=day
#SBATCH --job-name=hcp3_HBN
#SBATCH --ntasks=1 --nodes=1
#SBATCH --mem-per-cpu=15000
#SBATCH --time=23:59:00
#SBATCH --mail-type=ALL
#SBATCH --mail-user=sara.sanchez.alonso@yale.edu

${HBNCode}/ProcessingHBN.sh \
--path="${StudyFolder}" \
--subjects="${CASE}" \
--function="hcp3" \
--overwrite="${Overwrite}" \
--site="${Site}"
