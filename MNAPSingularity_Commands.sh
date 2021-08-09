#!/bin/bash
export MATLABBIN="/gpfs/apps/hpc.rhel6/Apps/Matlab/R2014a/bin"
export PATH=${MATLABBIN}:${PATH}
source /opt/mnaptools/library/environment/mnap_environment.sh
TimeStamp=`date +%Y-%m-%d-%H-%M-%S`

# -- Study paths for RU
StudyFolder="/home/fas/aslin/ss2569/scratch60/Studies/HBN"

### -- Steps for BOLD de-noising
Sites="RU CBIC"
Subjects="NDARLJ334YD0 NDARNF994TPA NDARTK691PJJ NDARUX886JLM NDARVV174JHW NDARXY938XY7 NDARZA694WHF NDARZN277NR6 NDARAW179AYF NDARFB908HVX NDAREC964CRA NDARGE946RCB NDARKN509RP9 NDARKP815KPZ NDARMN302YAV NDARNR773DL4"

for Site in ${Sites}; do

   SubjectsFolder="${StudyFolder}/subjects-${Site}"
   ParamFile="batch_parameters_${Site}.txt"

   SubjectsFolder="/home/fas/aslin/ss2569/scratch60/Studies/HBN/subjects-RU"
   StudyFolder="/home/fas/aslin/ss2569/scratch60/Studies/HBN"
   
   mnap mapHCPData --subjectsfolder="${SubjectsFolder}" \
   --subjects="${StudyFolder}/processing/${ParamFile}" \
   --overwrite="no"
   --subjid="${Subjects}"
   
   mnap createBOLDBrainMasks --subjectsfolder="${SubjectsFolder}" \
   --subjects="${StudyFolder}/processing/${ParamFile}" \
   --overwrite="no"
   --subjid="${Subjects}"

   mnap computeBOLDStats --subjectsfolder="${SubjectsFolder}" \
   --subjects="${StudyFolder}/processing/${ParamFile}" \
   --overwrite="no"
   --subjid="${Subjects}"

   mnap extractNuisanceSignal --subjectsfolder="${SubjectsFolder}" \
   --subjects="${StudyFolder}/processing/${ParamFile}" \
   --overwrite="no"
   --subjid="${Subjects}"

   mnap preprocessBold --subjectsfolder="${SubjectsFolder}" \
   --subjects="${StudyFolder}/processing/${ParamFile}" \
   --overwrite="no"
   --subjid="${Subjects}"
   
   bash $MNAPPATH/connector/mnap.sh BOLDParcellation \
   --subjectsfolder="${SubjectsFolder}" \
   --subjects="${StudyFolder}/processing/${ParamFile}" \
   --function='BOLDParcellation' \
   --inputfile='bold1_Atlas_g7_hpss_res-mVWMWB' \
   --subjects='' \
   --inputpath='images/functional' \
   --inputdatatype='dtseries' \
   --parcellationfile='/home/fas/aslin/ss2569/software/ColeAnticevicNetPartition/CortexSubcortex_ColeAnticevic_NetPartition_wSubcorGSR_parcels_LR.dlabel.nii' \
   --overwrite='no' \
   --outname='CAB-NP' \
   --outpath='images/functional/' \
   --useweights='no' \
   --extractdata='yes' \
   --computepconn='yes'

done