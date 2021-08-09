#!/bin/bash
#SBATCH --partition=day
#SBATCH --job-name=dataOrganize_HBN
#SBATCH --ntasks=1 --nodes=1
#SBATCH --mem-per-cpu=8000
#SBATCH --time=4:00:00
#SBATCH --mail-type=ALL
#SBATCH --mail-user=sara.sanchez.alonso@yale.edu

${HBNCode}/ProcessingHBN.sh \
--path="${StudyFolder}" \
--subjects="${CASE}" \
--function="dataOrganize" \
--site="${Site}"


