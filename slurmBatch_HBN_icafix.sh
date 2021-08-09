#!/bin/bash
#SBATCH --partition=day
#SBATCH --job-name=icafix_HBN
#SBATCH --ntasks=1 --nodes=1
#SBATCH --mem-per-cpu=15000
#SBATCH --time=23:59:00
#SBATCH --mail-type=ALL
#SBATCH --mail-user=sara.sanchez.alonso@yale.edu

# -- Setup Matlab
MATLABPATH="/gpfs/apps/hpc.rhel6/Apps/Matlab/R2014a" 
export MATLABPATH
PATH=${MATLABPATH}:${PATH}
MATLABBIN="/gpfs/apps/hpc.rhel6/Apps/Matlab/R2014a/bin"
export MATLABBIN
PATH=${MATLABBIN}:${PATH}

# -- Setup FSL FIX ICA path
FSL_FIXDIR=/home/fas/aslin/ss2569/software/fslv5011/fix1.067
export FSL_FIXDIR
PATH=${FSL_FIXDIR}:${PATH}
MATLABPATH=$FSL_FIXDIR:$MATLABPATH
export MATLABPATH
export PATH

# -- Setup HCP Pipelines global matlab path
HCPDIRMATLAB=$HCPPIPEDIR/global/matlab/
export HCPDIRMATLAB
PATH=${HCPDIRMATLAB}:${PATH}
MATLABPATH=$HCPDIRMATLAB:$MATLABPATH
export MATLABPATH
export PATH

${HBNCode}/ProcessingHBN.sh \
--path="${StudyFolder}" \
--subjects="${CASE}" \
--function="icafix" \
--site="${Site}"