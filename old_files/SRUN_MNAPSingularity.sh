#!/bin/bash
CDIR=`pwd`
TimeStamp=`date +%Y-%m-%d-%H-%M-%S`
logs="/gpfs/loomis/home.grace/fas/aslin/ss2569/scratch60/Studies/HBN/logs"
sbatch --output=${logs}/slurm-mnap-singularity-denoising-${TimeStamp}.out --export=TimeStamp=${TimeStamp},logs=${logs} ${CDIR}/SBATCH_MNAPSingularity.sh