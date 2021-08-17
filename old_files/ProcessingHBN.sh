#!/bin/bash
#
#~ND~FORMAT~MARKDOWN~
#~ND~START~
#
# ## COPYRIGHT NOTICE
#
# Copyright (C) 2018 Sara Sanchez Alonso
#
# ## PRODUCT
#
# * Script for HCP Pipeline Deployment
#
# ## LICENSE
#
# # --> Define license here
#
# ## Description:
#
# * This is a pipeline script for HBN image analysis
#
# ### Installed Software (Prerequisites)
#
# * HCP Pipelines & all dependencies
#
#~ND~END~
# 
#
# ------------------------------------------------------------------------------
#  Code starts here
# ------------------------------------------------------------------------------

# -- Define script name
scriptName=$(basename ${0})

redeho="echo -e \e[31mRed"
redeho='echo -e "Default \e[32mGreen"'
redeho='echo -e "Default \e[33mYellow"'
redeho='echo -e "Default \e[34mBlue"'
redeho='echo -e "Default \e[35mMagenta"'
redeho='echo -e "Default \e[36mCyan"'
redeho='echo -e "Default \e[37mLight gray"'
redeho='echo -e "Default \e[90mDark gray"'
redeho='echo -e "Default \e[91mLight red"'
redeho='echo -e "Default \e[92mLight green"'
redeho='echo -e "Default \e[93mLight yellow"'
redeho='echo -e "Default \e[94mLight blue"'
redeho='echo -e "Default \e[95mLight magenta"'
redeho='echo -e "Default \e[96mLight cyan"'
redeho='echo -e "Default \e[97mWhite"'

BLACK_F="\033[30m"; BLACK_B="\033[40m"
RED_F="\033[31m"; RED_B="\033[41m"
GREEN_F="\033[32m"; GREEN_B="\033[42m"
YELLOW_F="\033[33m"; YELLOW_B="\033[43m"
BLUE_F="\033[34m"; BLUE_B="\033[44m"
MAGENTA_F="\033[35m"; MAGENTA_B="\033[45m"
CYAN_F="\033[36m"; CYAN_B="\033[46m"
WHITE_F="\033[37m"; WHITE_B="\033[47m"

reho() {
    echo -e "$RED_F$1 \033[0m"
}

geho() {
    echo -e "$GREEN_F$1 \033[0m"
}

yeho() {
    echo -e "$YELLOW_F$1 \033[0m"
}

beho() {
    echo -e "$BLUE_F$1 \033[0m"
}

mageho() {
    echo -e "$MAGENTA_F$1 \033[0m"
}

 cyaneho() {
    echo -e "$CYAN_F$1 \033[0m"
}

weho() {
    echo -e "$WHITE_F$1 \033[0m"
}

#
# Description:
# 
#   parses the input command line for a specified command line option
#
# Input:
# 
#   The first parameter is the command line option to look for.
#   The remaining parameters are the full list of command line arguments
#
opts_GetOpt() {
sopt="$1"
shift 1
for fn in "$@" ; do
    if [ `echo $fn | grep -- "^${sopt}=" | wc -w` -gt 0 ]; then
        echo $fn | sed "s/^${sopt}=//"
        return 0
    fi
done
}

# ------------------------------------------------------------------------------
#  Usage Description Function
# ------------------------------------------------------------------------------
FunctionsList="createStudy, dataOrganize, hcp1, hcp2, hcp3, hcp4, hcp5, icafix"

show_usage() {
echo ""
echo "Usage: ProcessingCode.sh [mandatory inputs]"
echo ""
echo "  --path=<path>                    Path to study data folder (required)"
echo "                                   Used with --subject input to create full path to root"
echo "                                   directory for all outputs generated as path/subject"
echo "  --subjects=<subject>             Subject IDs (required)"
echo "  --overwrite=<yes/no>             Overwrite prior run (yes/no). Default is [no]."
echo "                                   Used with --path input to create full path to root"
echo "                                   directory for all outputs generated as path/subject"
echo "  --site=<study_site>              Which site to work on"
echo "  --bolds=<bold#s>                 Enter bold numbers"
echo "  --function=<function_to_run>     Which step to run"
echo "                                   List of functions: "
echo "                                   $FunctionsList"
echo "  --slurmrun=<yes/no>              Whether to run via SLURM (yes/no)"
echo "                                   Default [no]"
echo "  --slurmscript=<path_to_script>   Define script to run via SLURM"
echo "                                   Default []"
echo ""
echo "  PreFreeSurfer (hcp1) arguments"
echo ""
echo "                         "
echo " --seechospacing=<seconds>         Effective Echo Spacing of Spin Echo Field Map,"
echo "                                   (in seconds) or "NONE" if not used"
echo " --seunwarpdir={x, y, NONE}        Phase encoding direction of the spin echo "
echo "                                   field map. (Only applies when using a spin echo"
echo "                                   field map.)"
echo " --t1samplespacing=<seconds>       T1 image sample spacing, "NONE" if not used"
echo " --t2samplespacing=<seconds>       T2 image sample spacing, "NONE" if not used"
echo " --unwarpdir={x, y, z}             Readout direction of the T1w and T2w images"
echo "                                   (Used with either a gradient echo field map "
echo "                                    or a spin echo field map)"
echo ""
echo ""
echo "Example: ./ProcessingCode.sh --path='path_to_study' --subjects='subject_id' --function='function_name' "
exit 1
}

if [[ -z $1 ]] || [[ $1 == "--help" ]] || [[ $1 == "help" ]] || [[ $1 == "-help" ]] || [[ $1 == "--usage" ]]; then
    show_usage
fi

#  . /gpfs/loomis/home.grace/fas/aslin/ss2569/project/Studies/HBN/processing/ProcessingHBN.sh \
#   --path="/gpfs/loomis/home.grace/fas/aslin/ss2569/project/Studies/HBN" \
#   --subjects="NDARAY238DFL" \
#   --function="dataOrganize" \
#   --site="Site-SI" 

# ------------------------------------------------------------------------------
#  Parse Command Line Options
# ------------------------------------------------------------------------------

DefaultStudyFolder="/gpfs/loomis/home.grace/fas/aslin/ss2569/project/Studies/HBN"
StudyFolder=`opts_GetOpt "--path" $@`
if [ -z "${StudyFolder}" ]; then reho " -- Note: --path not defined. Setting default: $DefaultStudyFolder"; StudyFolder="$DefaultStudyFolder"; fi
CASES=`opts_GetOpt "--subjects" "$@" | sed 's/,/ /g;s/|/ /g'`; CASES=`echo "$CASES" | sed 's/,/ /g;s/|/ /g'`
if [ -z "${CASES}" ]; then reho " -- ERROR: --subjects not defined."; ex--it 1; fi
DataDrop="${StudyFolder}/DataDrop"
Overwrite=`opts_GetOpt "--overwrite" $@`
BOLDS=`opts_GetOpt "--bolds" "$@" | sed 's/,/ /g;s/|/ /g'`; BOLDS=`echo "$BOLDS" | sed 's/,/ /g;s/|/ /g'`
T1wInputImages=`opts_GetOpt "--t1" $@`
T2wInputImages=`opts_GetOpt "--t2" $@`
FunctionsToRun=`opts_GetOpt "--function" "$@" | sed 's/,/ /g;s/|/ /g'`; FunctionToRun=`echo "$FunctionToRun" | sed 's/,/ /g;s/|/ /g'`
SLURMRun=`opts_GetOpt "--slurmrun" $@`
SLURMScript=`opts_GetOpt "--slurmscript" $@`
DICOMPATH=`opts_GetOpt "--dicompath" $@`
Site=`opts_GetOpt "--site" $@`
if [ -z "${Site}" ]; then reho " -- Note: --site not defined. If you are running dataOrganize please define."
   if [[ ${FunctionToRun} == "dataOrganize" ]]; then
       reho " -- ERROR: --site not defined and you are attempting to run dataOrganize."; exit 1
   fi
fi
logdir="${StudyFolder}/logs"
mkdir ${logdir} &> /dev/null


if [[ ${Site} == "Site-SI" ]]; then SubjectsFolder="${StudyFolder}/subjects-SI"; fi
if [[ ${Site} == "Site-RU" ]]; then SubjectsFolder="${StudyFolder}/subjects-RU"; fi
if [[ ${Site} == "Site-CBIC" ]]; then SubjectsFolder="${StudyFolder}/subjects-CBIC"; fi

T1SampleSpacing=`opts_GetOpt "--t1samplespacing" $@`
T2SampleSpacing=`opts_GetOpt "--t2samplespacing" $@`
SEEchoSpacing=`opts_GetOpt "--seechospacing" $@`
SEUnwarpDir=`opts_GetOpt "--seunwarpdir" $@`
UnwarpDir=`opts_GetOpt "--unwarpdir" $@`


if [ -z "${SLURMRun}" ] || [ "${SLURMRun}" == "no" ]; then 
    echo ""; reho " -- Note: SLURM not used."; echo ""
fi
if [ "${SLURMRun}" == "yes" ]; then 
    if [ -z "${SLURMScript}" ]; then 
         echo ""; echo " -- Note: SLURM script not defined. Exiting..."; echo ""
         exit 1
    else
         echo ""; geho " -- Note: Using SLURM with the following script: ${SLURMScript}"; echo ""
    fi
fi

captureLog() {
unset TimeStamp
TimeStamp=`date +%Y-%m-%d_%H.%M.%10N`
OutputLog="${logdir}/log_${FunctionToRun}_${CASE}_${TimeStamp}.log"
dataOrganizeLog="${logdir}/log_${FunctionToRun}_AllCases_${TimeStamp}.log"
VolumeLog="${logdir}/log_${FunctionToRun}_AllCases_${TimeStamp}.log"
SurfaceLog="${logdir}/log_${FunctionToRun}_AllCases_${TimeStamp}.log"
IcafixLog="${logdir}/log_${FunctionToRun}_AllCases_${TimeStamp}.log"
RestingStateStatsLog="${logdir}/log_${FunctionToRun}_AllCases_${TimeStamp}.log"
}

if [ -z ${Overwrite} ]; then 
   Overwrite="no"
fi

# -- Report options
echo ""
geho "-- ${scriptName}: Specified Command-Line Options - Start --"
geho ""
geho "Function to run: ${FunctionToRun}"
geho "Use SLURM batch run: ${SLURMRun}"
geho "SLURM script to run: ${SLURMScript}"
geho "Subjects: ${CASES}"
geho "Overwrite: ${Overwrite}"
geho "Study folder: ${StudyFolder}"
geho "Subjects folder: ${SubjectsFolder}"
geho "DataDrop folder: ${DataDrop}"
geho "Site: ${Site}"
if [[ ! -z ${BOLDS} ]]; then
    geho "BOLDS: ${BOLDS}"
fi
geho
geho "-- ${scriptName}: Specified Command-Line Options - End --"
geho ""
geho "------------------------- Start of Turnkey Workflow --------------------------------"
geho ""

# ------------------------------------------------------------------------------
# Capture all cases per site
# ------------------------------------------------------------------------------

# ls -f ${StudyFolder}/DataDrop/Site-SI/*gz | awk '{print $1}' | xargs -n 1 basename | sed 's/sub-/ /g' | sed 's/.tar.gz/ /g' > CASES.txt; CASES=`cat CASES.txt`
# export ${CASES}

# ------------------------------------------------------------------------------
#  Execute scheduler SLURM job
# ------------------------------------------------------------------------------

SLURMRun() {
export StudyFolder
captureLog
echo "" 2>&1 | tee -a ${OutputLog}
cyaneho " ===> ~~~ RUNNING: $FunctionName ..." 2>&1 | tee -a ${OutputLog}
echo "" 2>&1 | tee -a ${OutputLog}
chmod 770 ${SLURMScript}
fbname=$(basename ${SLURMScript} .sh)
for CASE in ${CASES}; do
   export Study
   export CASE
   export Overwrite
   export Site
   echo " -- Running ${SLURMScript} on ${CASE}" 2>&1 | tee -a ${OutputLog}
   echo "" 2>&1 | tee -a ${OutputLog}
   sbatch ${SLURMScript} --output=slurm-${fbname}-${TimeStamp}.${CASE}.out 2>&1 | tee -a ${OutputLog}
done
echo "" 2>&1 | tee -a ${OutputLog}
cyaneho " ===> ~~~ FINISHED: $FunctionName ..." 2>&1 | tee -a ${OutputLog}
echo "" 2>&1 | tee -a ${OutputLog}
}

# ------------------------------------------------------------------------------
#  Unzip file and copy dicoms to a new folder to have a copy
# ------------------------------------------------------------------------------

createStudy() {
mkdir $StudyFolder
mkdir $StudyFolder/subjects
}

# ------------------------------------------------------------------------------
#  Unzip file and copy dicoms to a new folder to have a copy. Invert T1 if needed
# ------------------------------------------------------------------------------

dataOrganize() {
captureLog
echo "" 2>&1 | tee -a ${OutputLog}
cyaneho " ===> ~~~ RUNNING: $FunctionName ..." 2>&1 | tee -a ${OutputLog}
echo "" 2>&1 | tee -a ${OutputLog}

# -- Unzip
for CASE in ${CASES}; do
   echo " -- Working on $CASE" 2>&1 | tee -a ${OutputLog}
   echo "tar -xzf ${DataDrop}/${Site}/sub-${CASE}.tar.gz" 2>&1 | tee -a ${OutputLog}
   tar -xzf ${DataDrop}/${Site}/sub-${CASE}.tar.gz -C ${SubjectsFolder} 2>&1 | tee -a ${OutputLog}
   # -- Map data to HCP format
   CASE="sub-${CASE}"
   mkdir -p ${SubjectsFolder}/${CASE}/hcp/${CASE}/FieldMap_strc 2>&1 | tee -a ${OutputLog}
   mkdir -p ${SubjectsFolder}/${CASE}/hcp/${CASE}/SpinEchoFieldMap1_fncb 2>&1 | tee -a ${OutputLog}
   mkdir -p ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w 2>&1 | tee -a ${OutputLog}
   mkdir -p ${SubjectsFolder}/${CASE}/hcp/${CASE}/T2w 2>&1 | tee -a ${OutputLog}
   mkdir -p ${SubjectsFolder}/${CASE}/hcp/${CASE}/Diffusion 2>&1 | tee -a ${OutputLog}
   mkdir -p ${SubjectsFolder}/${CASE}/hcp/${CASE}/BOLD_1_fncb 2>&1 | tee -a ${OutputLog}
   mkdir -p ${SubjectsFolder}/${CASE}/hcp/${CASE}/BOLD_1_SBRef_fncb 2>&1 | tee -a ${OutputLog}

   # hard link the files for Site-SI
   echo "Working on ${Site}..." 2>&1 | tee -a ${OutputLog} 
   echo "" 2>&1 | tee -a ${OutputLog}
   if [[ ${Site} == "Site-SI" ]]; then
       ln -f ${SubjectsFolder}/${CASE}/fmap/${CASE}_dir-AP_acq-dwi_epi.nii.gz ${SubjectsFolder}/${CASE}/hcp/${CASE}/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_AP_SB_SE.nii.gz   2>&1 | tee -a ${OutputLog}
       ln -f ${SubjectsFolder}/${CASE}/fmap/${CASE}_dir-PA_acq-dwi_epi.nii.gz ${SubjectsFolder}/${CASE}/hcp/${CASE}/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_PA_SB_SE.nii.gz   2>&1 | tee -a ${OutputLog}
       ln -f ${SubjectsFolder}/${CASE}/anat/${CASE}_T1w.nii.gz                ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/${CASE}_strc_T1w_MPR1.nii.gz                           2>&1 | tee -a ${OutputLog}
       #ln -f ${SubjectsFolder}/${CASE}/dwi/${CASE}_acq-64dir_dwi.nii.gz       ${SubjectsFolder}/${CASE}/hcp/${CASE}/Diffusion/${CASE}_DWI_dir64_b12k_AP.nii.gz                 2>&1 | tee -a ${OutputLog}
       #ln -f ${SubjectsFolder}/${CASE}/dwi/${CASE}_acq-64dir_dwi.bvec         ${SubjectsFolder}/${CASE}/hcp/${CASE}/Diffusion/${CASE}_DWI_dir64_b12k_AP.bvec                   2>&1 | tee -a ${OutputLog}
       #ln -f ${SubjectsFolder}/${CASE}/dwi/${CASE}_acq-64dir_dwi.bval         ${SubjectsFolder}/${CASE}/hcp/${CASE}/Diffusion/${CASE}_DWI_dir64_b12k_AP.bval                   2>&1 | tee -a ${OutputLog}
       ln -f ${SubjectsFolder}/${CASE}/func/${CASE}_task-rest_bold.nii.gz      ${SubjectsFolder}/${CASE}/hcp/${CASE}/BOLD_1_fncb/${CASE}_fncb_BOLD_1.nii.gz                     2>&1 | tee -a ${OutputLog}
       echo "Generating SBRef from 1st BOLD volume: ${SubjectsFolder}/${CASE}/hcp/${CASE}/BOLD_1_SBRef_fncb/${CASE}_fncb_BOLD_1_SBRef.nii.gz ..." 2>&1 | tee -a ${OutputLog} 
       echo "" 2>&1 | tee -a ${OutputLog}
       fslroi ${SubjectsFolder}/${CASE}/hcp/${CASE}/BOLD_1_fncb/${CASE}_fncb_BOLD_1.nii.gz ${SubjectsFolder}/${CASE}/hcp/${CASE}/BOLD_1_SBRef_fncb/${CASE}_fncb_BOLD_1_SBRef.nii.gz 0 1 2>&1 | tee -a ${OutputLog}
       if [ `ls $SubjectsFolder/$CASE/hcp/$CASE/BOLD_1_SBRef_fncb/${CASE}_fncb_BOLD_1_SBRef.nii.gz 2> /dev/null` ]; then 
           echo "---"  2>&1 | tee -a ${OutputLog}
           geho "Mapping OK: $SubjectsFolder/$CASE/hcp/$CASE/BOLD_1_SBRef_fncb/${CASE}_fncb_BOLD_1_SBRef.nii.gz found!"  2>&1 | tee -a ${OutputLog}
           echo "---"  2>&1 | tee -a ${OutputLog}
           echo "---"  2>&1 | tee -a ${dataOrganizeLog}
           geho "Mapping OK: $SubjectsFolder/$CASE/hcp/$CASE/BOLD_1_SBRef_fncb/${CASE}_fncb_BOLD_1_SBRef.nii.gz found!"  2>&1 | tee -a ${dataOrganizeLog}
           echo "---"  2>&1 | tee -a ${dataOrganizeLog}
       else 
           echo "---"  2>&1 | tee -a ${OutputLog}
           reho "ERROR:$SubjectsFolder/$CASE/hcp/$CASE/BOLD_1_SBRef_fncb/${CASE}_fncb_BOLD_1_SBRef.nii.gz not found!" 2>&1 | tee -a ${OutputLog}
           echo "---"  2>&1 | tee -a ${OutputLog}
           echo "---"  2>&1 | tee -a ${dataOrganizeLog}
           reho "ERROR:$SubjectsFolder/$CASE/hcp/$CASE/BOLD_1_SBRef_fncb/${CASE}_fncb_BOLD_1_SBRef.nii.gz not found!" 2>&1 | tee -a ${dataOrganizeLog}
           echo "---"  2>&1 | tee -a ${dataOrganizeLog}
       fi     
   else
       # hard link the files for Site-CBIC and Site-RU
       BOLDS="2 3 4 5 6 7"
       for BOLD in ${BOLDS}; do   
           mkdir -p ${SubjectsFolder}/${CASE}/hcp/${CASE}/BOLD_${BOLD}_fncb 2>&1 | tee -a ${OutputLog}
           mkdir -p ${SubjectsFolder}/${CASE}/hcp/${CASE}/BOLD_${BOLD}_SBRef_fncb 2>&1 | tee -a ${OutputLog}
       done 
       # spin echos
       if [ -f ${SubjectsFolder}/${CASE}/fmap/${CASE}_dir-AP_acq-fMRI_epi.nii.gz ]; then
          ln -f ${SubjectsFolder}/${CASE}/fmap/${CASE}_dir-AP_acq-fMRI_epi.nii.gz       ${SubjectsFolder}/${CASE}/hcp/${CASE}/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_AP_SB_SE.nii.gz   2>&1 | tee -a ${OutputLog}
       elif [ -f ${SubjectsFolder}/${CASE}/fmap/${CASE}_acq-fMRI_run-01_fmriepi.nii.gz ]; then
          ln -f ${SubjectsFolder}/${CASE}/fmap/${CASE}_acq-fMRI_run-01_fmriepi.nii.gz   ${SubjectsFolder}/${CASE}/hcp/${CASE}/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_AP_SB_SE.nii.gz   2>&1 | tee -a ${OutputLog}
       elif [ -f ${SubjectsFolder}/${CASE}/fmap/${CASE}_acq-fMRI_run-01_epi.nii.gz ]; then
         ln -f ${SubjectsFolder}/${CASE}/fmap/${CASE}_acq-fMRI_run-01_epi.nii.gz        ${SubjectsFolder}/${CASE}/hcp/${CASE}/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_AP_SB_SE.nii.gz   2>&1 | tee -a ${OutputLog}
       else
          ln -f ${SubjectsFolder}/${CASE}/fmap/${CASE}_dir-AP_acq-dwi_epi.nii.gz        ${SubjectsFolder}/${CASE}/hcp/${CASE}/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_AP_SB_SE.nii.gz   2>&1 | tee -a ${OutputLog}
       fi
       if [ -f ${SubjectsFolder}/${CASE}/fmap/${CASE}_dir-PA_acq-fMRI_epi.nii.gz ]; then
          ln  -f ${SubjectsFolder}/${CASE}/fmap/${CASE}_dir-PA_acq-fMRI_epi.nii.gz       ${SubjectsFolder}/${CASE}/hcp/${CASE}/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_PA_SB_SE.nii.gz   2>&1 | tee -a ${OutputLog}
       elif [ -f ${SubjectsFolder}/${CASE}/fmap/${CASE}_acq-fMRI_run-02_epi.nii.gz ]; then
          ln  -f ${SubjectsFolder}/${CASE}/fmap/${CASE}_acq-fMRI_run-02_epi.nii.gz       ${SubjectsFolder}/${CASE}/hcp/${CASE}/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_PA_SB_SE.nii.gz   2>&1 | tee -a ${OutputLog}
       elif [ -f ${SubjectsFolder}/${CASE}/fmap/${CASE}_dir-PA_acq-dwi_epi.nii.gz ]; then
          ln  -f ${SubjectsFolder}/${CASE}/fmap/${CASE}_dir-PA_acq-dwi_epi.nii.gz        ${SubjectsFolder}/${CASE}/hcp/${CASE}/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_PA_SB_SE.nii.gz   2>&1 | tee -a ${OutputLog}
       else
          ln -f ${SubjectsFolder}/${CASE}/fmap/${CASE}_acq-fMRI_run-02_fmriepi.nii.gz    ${SubjectsFolder}/${CASE}/hcp/${CASE}/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_PA_SB_SE.nii.gz   2>&1 | tee -a ${OutputLog}
       fi
       # T1w and Tw2w
       if [ -f ${SubjectsFolder}/${CASE}/anat/${CASE}_acq-HCP_T1w.nii.gz ]; then
         ln -f ${SubjectsFolder}/${CASE}/anat/${CASE}_acq-HCP_T1w.nii.gz            ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/${CASE}_strc_T1w_MPR1.nii.gz                2>&1 | tee -a ${OutputLog}
       elif [ -f ${SubjectsFolder}/${CASE}/anat/${CASE}_acq-HCP_run-02_T1w.nii.gz ]; then
         ln -f ${SubjectsFolder}/${CASE}/anat/${CASE}_acq-HCP_run-02_T1w.nii.gz            ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/${CASE}_strc_T1w_MPR1.nii.gz        2>&1 | tee -a ${OutputLog}
       else
         ln -f ${SubjectsFolder}/${CASE}/anat/${CASE}_acq-VNavNorm_T1w.nii.gz       ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/${CASE}_strc_T1w_MPR1.nii.gz
       fi 
       ln -f ${SubjectsFolder}/${CASE}/anat/${CASE}_acq-HCP_T2w.nii.gz              ${SubjectsFolder}/${CASE}/hcp/${CASE}/T2w/${CASE}_strc_T2w_SPC1.nii.gz                           2>&1 | tee -a ${OutputLog}
       #ln -f ${SubjectsFolder}/${CASE}/dwi/${CASE}_acq-64dir_dwi.nii.gz            ${SubjectsFolder}/${CASE}/hcp/${CASE}/Diffusion/${CASE}_DWI_dir64_b12k_AP.nii.gz                 2>&1 | tee -a ${OutputLog}
       #ln -f ${SubjectsFolder}/${CASE}/dwi/${CASE}_acq-64dir_dwi.bvec              ${SubjectsFolder}/${CASE}/hcp/${CASE}/Diffusion/${CASE}_DWI_dir64_b12k_AP.bvec                   2>&1 | tee -a ${OutputLog}
       #ln -f ${SubjectsFolder}/${CASE}/dwi/${CASE}_acq-64dir_dwi.bval              ${SubjectsFolder}/${CASE}/hcp/${CASE}/Diffusion/${CASE}_DWI_dir64_b12k_AP.bval                   2>&1 | tee -a ${OutputLog}
       
       # bolds
       if  [ -f ${SubjectsFolder}/${CASE}/func/${CASE}_task-rest_run-1_bold.nii.gz ]; then
         ln -f ${SubjectsFolder}/${CASE}/func/${CASE}_task-rest_run-1_bold.nii.gz   ${SubjectsFolder}/${CASE}/hcp/${CASE}/BOLD_1_fncb/${CASE}_fncb_BOLD_1.nii.gz               2>&1 | tee -a ${OutputLog}
       else
         ln -f ${SubjectsFolder}/${CASE}/func/${CASE}_task-rest_bold.nii.gz         ${SubjectsFolder}/${CASE}/hcp/${CASE}/BOLD_1_fncb/${CASE}_fncb_BOLD_1.nii.gz               2>&1 | tee -a ${OutputLog}
       fi
       ln -f ${SubjectsFolder}/${CASE}/func/${CASE}_task-rest_run-2_bold.nii.gz     ${SubjectsFolder}/${CASE}/hcp/${CASE}/BOLD_2_fncb/${CASE}_fncb_BOLD_2.nii.gz                 2>&1 | tee -a ${OutputLog}
       ln -f ${SubjectsFolder}/${CASE}/func/${CASE}_task-peer_run-1_bold.nii.gz     ${SubjectsFolder}/${CASE}/hcp/${CASE}/BOLD_3_fncb/${CASE}_fncb_BOLD_3.nii.gz                 2>&1 | tee -a ${OutputLog}
       ln -f ${SubjectsFolder}/${CASE}/func/${CASE}_task-peer_run-2_bold.nii.gz     ${SubjectsFolder}/${CASE}/hcp/${CASE}/BOLD_4_fncb/${CASE}_fncb_BOLD_4.nii.gz                 2>&1 | tee -a ${OutputLog}
       if [ -f ${SubjectsFolder}/${CASE}/func/${CASE}_task-peer_run-3_bold.nii.gz ]; then
         ln -f ${SubjectsFolder}/${CASE}/func/${CASE}_task-peer_run-3_bold.nii.gz     ${SubjectsFolder}/${CASE}/hcp/${CASE}/BOLD_5_fncb/${CASE}_fncb_BOLD_5.nii.gz                 2>&1 | tee -a ${OutputLog}
       else
         ln -f ${SubjectsFolder}/${CASE}/func/${CASE}_task-peer_run-3_run-01_bold.nii.gz     ${SubjectsFolder}/${CASE}/hcp/${CASE}/BOLD_5_fncb/${CASE}_fncb_BOLD_5.nii.gz                 2>&1 | tee -a ${OutputLog}   
       fi
       ln -f ${SubjectsFolder}/${CASE}/func/${CASE}_task-movieTP_bold.nii.gz        ${SubjectsFolder}/${CASE}/hcp/${CASE}/BOLD_6_fncb/${CASE}_fncb_BOLD_6.nii.gz                 2>&1 | tee -a ${OutputLog}
       ln -f ${SubjectsFolder}/${CASE}/func/${CASE}_task-movieDM_bold.nii.gz        ${SubjectsFolder}/${CASE}/hcp/${CASE}/BOLD_7_fncb/${CASE}_fncb_BOLD_7.nii.gz                 2>&1 | tee -a ${OutputLog}
    
       BOLDS="1 2 3 4 5 6 7"
       for BOLD in ${BOLDS}; do
            echo "Generating SBRef from 1st BOLD volume: ${SubjectsFolder}/${CASE}/hcp/${CASE}/BOLD_${BOLD}_SBRef_fncb/${CASE}_fncb_BOLD_${BOLD}_SBRef.nii.gz ..." 2>&1 | tee -a ${OutputLog} 
            echo "" 2>&1 | tee -a ${OutputLog}
            fslroi ${SubjectsFolder}/${CASE}/hcp/${CASE}/BOLD_${BOLD}_fncb/${CASE}_fncb_BOLD_${BOLD}.nii.gz ${SubjectsFolder}/${CASE}/hcp/${CASE}/BOLD_${BOLD}_SBRef_fncb/${CASE}_fncb_BOLD_${BOLD}_SBRef.nii.gz 0 1 2>&1 | tee -a ${OutputLog}
            if [ `ls $SubjectsFolder/$CASE/hcp/$CASE/BOLD_${BOLD}_SBRef_fncb/${CASE}_fncb_BOLD_${BOLD}_SBRef.nii.gz 2> /dev/null` ]; then 
                echo "---"  2>&1 | tee -a ${OutputLog}
                geho "Mapping OK: $SubjectsFolder/$CASE/hcp/$CASE/BOLD_${BOLD}_SBRef_fncb/${CASE}_fncb_BOLD_${BOLD}_SBRef.nii.gz found!"  2>&1 | tee -a ${OutputLog}
                echo "---"  2>&1 | tee -a ${OutputLog}
                echo "---"  2>&1 | tee -a ${dataOrganizeLog}
                geho "Mapping OK: $SubjectsFolder/$CASE/hcp/$CASE/BOLD_${BOLD}_SBRef_fncb/${CASE}_fncb_BOLD_${BOLD}_SBRef.nii.gz found!"  2>&1 | tee -a ${dataOrganizeLog}
                echo "---"  2>&1 | tee -a ${dataOrganizeLog}
            else 
                echo "---"  2>&1 | tee -a ${OutputLog}
                reho "ERROR:$SubjectsFolder/$CASE/hcp/$CASE/BOLD_${BOLD}_SBRef_fncb/${CASE}_fncb_BOLD_${BOLD}_SBRef.nii.gz not found!" 2>&1 | tee -a ${OutputLog}
                echo "---"  2>&1 | tee -a ${OutputLog}
                echo "---"  2>&1 | tee -a ${dataOrganizeLog}
                reho "ERROR:$SubjectsFolder/$CASE/hcp/$CASE/BOLD_${BOLD}_SBRef_fncb/${CASE}_fncb_BOLD_${BOLD}_SBRef.nii.gz not found!" 2>&1 | tee -a ${dataOrganizeLog}
                echo "---"  2>&1 | tee -a ${dataOrganizeLog}
            fi
       done
   fi

   # Invert T1w if T2w folder is empty
   if [ ! -f $SubjectsFolder/$CASE/hcp/$CASE/T2w/sub-${CASE}_strc_T2w_SPC1.nii.gz ]; then
   echo "Creating a T2w placeholder from T1w for $CASE from $Site..." 2>&1 | tee -a ${OutputLog} 
       # invert t1 native space
       fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/${CASE}_strc_T1w_MPR1.nii.gz -mul -1 ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/${CASE}_strc_T2w_MPR1.nii.gz
       # find max of t1w
       T1wMax=`fslstats ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/${CASE}_strc_T1w_MPR1.nii.gz -r | awk '{print $2}'`
       # add max to rescale negative values in t2w
       fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/${CASE}_strc_T2w_MPR1.nii.gz -add ${T1wMax} ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/${CASE}_strc_T2w_MPR1.nii.gz
       # remove low values in t1w
       fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/${CASE}_strc_T1w_MPR1.nii.gz -thr 25 ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/${CASE}_strc_T1w_MPR1_Thr25.nii.gz
       # binarize cleaned t1w
       fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/${CASE}_strc_T1w_MPR1_Thr25.nii.gz -bin ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/${CASE}_strc_T1w_MPR1_Thr25_bin.nii.gz
       # invert mask
       fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/${CASE}_strc_T1w_MPR1_Thr25_bin.nii.gz -mul -1 -add 1 ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/${CASE}_strc_T1w_MPR1_Thr25_bin_inv.nii.gz
       # find clusters
       cluster -i ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/${CASE}_strc_T1w_MPR1_Thr25_bin_inv.nii.gz -t 0.5 -o ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/${CASE}_strc_T1w_MPR1_Thr25_bin_inv_clusters.nii.gz
       # find max cluster number
       maxind=`fslstats ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/${CASE}_strc_T1w_MPR1_Thr25_bin_inv_clusters.nii.gz -R | awk '{ print $2 }'`;
       # threshold to get rid of everything except the max cluster (the background) and then the inverse is the filled mask
       thresh=`echo $maxind - 0.5 | bc -l`
       fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/${CASE}_strc_T1w_MPR1_Thr25_bin_inv_clusters.nii.gz -thr $thresh -bin -mul -1 -add 1  ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/${CASE}_strc_T1w_MPR1_Thr25_bin_inv_clusters_filled.nii.gz
       # Threshold below zero
       fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/${CASE}_strc_T2w_MPR1.nii.gz -thr 0 ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/${CASE}_strc_T2w_MPR1.nii.gz
       # Add small value back into image
       fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/${CASE}_strc_T2w_MPR1.nii.gz -add 20 ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/${CASE}_strc_T2w_MPR1.nii.gz
       # multiply T2w by cleaned binarized t1w
       fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/${CASE}_strc_T2w_MPR1.nii.gz -mul ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/${CASE}_strc_T1w_MPR1_Thr25_bin_inv_clusters_filled.nii.gz ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/${CASE}_strc_T2w_MPR1.nii.gz
       # copy final image to T2w folder for PreFS run
       cp ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/${CASE}_strc_T2w_MPR1.nii.gz ${SubjectsFolder}/${CASE}/hcp/${CASE}/T2w/${CASE}_strc_T2w_SPC1.nii.gz
       echo "Finished creating a T2w placeholder from T1w..." 2>&1 | tee -a ${OutputLog} 
       echo  "" 2>&1 | tee -a ${OutputLog}
   fi

   # Final check of mapping completion for inputs to FreeSurfer
   if [ `ls $SubjectsFolder/$CASE/hcp/$CASE/T2w/${CASE}_strc_T2w_SPC1.nii.gz 2> /dev/null` ]; then 
       echo "---"  2>&1 | tee -a ${OutputLog}
       geho "Mapping OK: $SubjectsFolder/$CASE/hcp/$CASE/T2w/${CASE}_strc_T2w_SPC1.nii.gz image found for $CASE"  2>&1 | tee -a ${OutputLog}
       echo "---"  2>&1 | tee -a ${OutputLog}
        echo "---"  2>&1 | tee -a ${dataOrganizeLog}
       geho "Mapping OK: $SubjectsFolder/$CASE/hcp/$CASE/T2w/${CASE}_strc_T2w_SPC1.nii.gz image found for $CASE"  2>&1 | tee -a ${dataOrganizeLog}
       echo "---"  2>&1 | tee -a ${dataOrganizeLog}
   else 
       echo "---"  2>&1 | tee -a ${OutputLog}
       reho "ERROR: $SubjectsFolder/$CASE/hcp/$CASE/T2w/${CASE}_strc_T2w_SPC1.nii.gz image not found for $CASE" 2>&1 | tee -a ${OutputLog}
       echo "---"  2>&1 | tee -a ${OutputLog}
        echo "---"  2>&1 | tee -a ${dataOrganizeLog}
       reho "ERROR: $SubjectsFolder/$CASE/hcp/$CASE/T2w/${CASE}_strc_T2w_SPC1.nii.gz image not found for $CASE" 2>&1 | tee -a ${dataOrganizeLog}
       echo "---"  2>&1 | tee -a ${dataOrganizeLog}
   fi
   if [ `ls $SubjectsFolder/$CASE/hcp/$CASE/T1w/${CASE}_strc_T1w_MPR1.nii.gz 2> /dev/null` ]; then 
       echo "---"  2>&1 | tee -a ${OutputLog}
       geho "Mapping OK: $SubjectsFolder/$CASE/hcp/$CASE/T1w/${CASE}_strc_T1w_MPR1.nii.gz image found for $CASE"  2>&1 | tee -a ${OutputLog}
       echo "---"  2>&1 | tee -a ${OutputLog}
       echo "---"  2>&1 | tee -a ${dataOrganizeLog}
       geho "Mapping OK: $SubjectsFolder/$CASE/hcp/$CASE/T1w/${CASE}_strc_T1w_MPR1.nii.gz image found for $CASE"  2>&1 | tee -a ${dataOrganizeLog}
       echo "---"  2>&1 | tee -a ${dataOrganizeLog}
   else 
       echo "---"  2>&1 | tee -a ${OutputLog}
       reho "ERROR: $SubjectsFolder/$CASE/hcp/$CASE/T1w/${CASE}_strc_T1w_MPR1.nii.gz image not found for $CASE" 2>&1 | tee -a ${OutputLog}
       echo "---"  2>&1 | tee -a ${OutputLog}
       echo "---"  2>&1 | tee -a ${dataOrganizeLog}
       reho "ERROR: $SubjectsFolder/$CASE/hcp/$CASE/T1w/${CASE}_strc_T1w_MPR1.nii.gz image not found for $CASE" 2>&1 | tee -a ${dataOrganizeLog}
       echo "---"  2>&1 | tee -a ${dataOrganizeLog}    
   fi
   if [ `ls $SubjectsFolder/$CASE/hcp/$CASE/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_AP_SB_SE.nii.gz 2> /dev/null` ]; then 
       echo "---"  2>&1 | tee -a ${OutputLog}
       geho "Mapping OK: $SubjectsFolder/$CASE/hcp/$CASE/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_AP_SB_SE.nii.gz image found for $CASE"  2>&1 | tee -a ${OutputLog}
       echo "---"  2>&1 | tee -a ${OutputLog}
       echo "---"  2>&1 | tee -a ${dataOrganizeLog}
       geho "Mapping OK: $SubjectsFolder/$CASE/hcp/$CASE/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_AP_SB_SE.nii.gz image found for $CASE"  2>&1 | tee -a ${dataOrganizeLog}
       echo "---"  2>&1 | tee -a ${dataOrganizeLog}    
   else 
       echo "---"  2>&1 | tee -a ${OutputLog}
       reho "ERROR: $SubjectsFolder/$CASE/hcp/$CASE/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_AP_SB_SE.nii.gz image not found for $CASE" 2>&1 | tee -a ${OutputLog}
       echo "---"  2>&1 | tee -a ${OutputLog}
       echo "---"  2>&1 | tee -a ${dataOrganizeLog}
       reho "ERROR: $SubjectsFolder/$CASE/hcp/$CASE/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_AP_SB_SE.nii.gz image not found for $CASE" 2>&1 | tee -a ${dataOrganizeLog}
       echo "---"  2>&1 | tee -a ${dataOrganizeLog}
   fi   
   if [ `ls $SubjectsFolder/$CASE/hcp/$CASE/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_PA_SB_SE.nii.gz 2> /dev/null` ]; then 
       echo "---"  2>&1 | tee -a ${OutputLog}
       geho "Mapping OK: $SubjectsFolder/$CASE/hcp/$CASE/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_PA_SB_SE.nii.gz image found for $CASE"  2>&1 | tee -a ${OutputLog}
       echo "---"  2>&1 | tee -a ${OutputLog}
       echo "---"  2>&1 | tee -a ${dataOrganizeLog}
       geho "Mapping OK: $SubjectsFolder/$CASE/hcp/$CASE/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_PA_SB_SE.nii.gz image found for $CASE"  2>&1 | tee -a ${dataOrganizeLog}
       echo "---"  2>&1 | tee -a ${dataOrganizeLog}
   else 
       echo "---"  2>&1 | tee -a ${OutputLog}
       reho "ERROR: $SubjectsFolder/$CASE/hcp/$CASE/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_PA_SB_SE.nii.gz image not found for $CASE" 2>&1 | tee -a ${OutputLog}
       echo "---"  2>&1 | tee -a ${OutputLog}
       echo "---"  2>&1 | tee -a ${dataOrganizeLog}
       reho "ERROR: $SubjectsFolder/$CASE/hcp/$CASE/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_PA_SB_SE.nii.gz image not found for $CASE" 2>&1 | tee -a ${dataOrganizeLog}
       echo "---"  2>&1 | tee -a ${dataOrganizeLog}
   fi

done

cyaneho " ===> ~~~ FINISHED: $FunctionName ..." 2>&1 | tee -a ${OutputLog}
echo "" 2>&1 | tee -a ${OutputLog}

}

# ------------------------------------------------------------------------------
#  HCP PreFreeSurfer
# ------------------------------------------------------------------------------
# ==> Variable definitions
     # SpinEchoFieldMapPE1="${CASE}_fncb_BOLD_PA_SB_SE.nii.gz"
     # SpinEchoFieldMapPE2="${CASE}_fncb_BOLD_PA_SB_SE.nii.gz"
     # T1wImage="${CASE}_strc_T1w_MPR1.nii.gz"
     # T2wImage="${CASE}_strc_T2w_SPC1.nii.gz"
# Variables not included:
     # FieldMapPhase="${CASE}_strc_FieldMap_Phase.nii.gz"
     # FieldMapMagnitude="${CASE}strc_FieldMap_Magnitude.nii.gz"
     
hcp1() {
captureLog

echo "" 2>&1 | tee -a ${OutputLog}
cyaneho " ===> ~~~ RUNNING: $FunctionName ..." 2>&1 | tee -a ${OutputLog}
echo "" 2>&1 | tee -a ${OutputLog}

if [[ ${Site} == "Site-SI" ]]; then T1SampleSpacing="0.000003" T2SampleSpacing="0.000003" SEEchoSpacing="0.00071998" SEUnwarpDir="y" UnwarpDir="z"; fi
if [[ ${Site} == "Site-RU" ]]; then T1SampleSpacing="0.000012" T2SampleSpacing="0.0000021" SEEchoSpacing="0.000550001" SEUnwarpDir="y" UnwarpDir="z"; fi
if [[ ${Site} == "Site-CBIC" ]]; then T1SampleSpacing="0.000012" T2SampleSpacing="0.0000021" SEEchoSpacing="0.00049999" SEUnwarpDir="y" UnwarpDir="z"; fi

# T1SampleSpacing take it from Dwell Time in anat folder T1w.json file, 
# Take SEEchoSpacing from "EffectiveEchoSpacing in fmap folder acq-fMRI_run-01_epi.json

for CASE in $CASES; do
   CASE="sub-${CASE}"
   echo "" 2>&1 | tee -a ${OutputLog}
    # Define the command
    RunCommand="${HCPPIPEDIR}/PreFreeSurfer/PreFreeSurferPipeline.sh \
    --path='${SubjectsFolder}/${CASE}/hcp' \
    --subject='${CASE}' \
    --t1='${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/${CASE}_strc_T1w_MPR1.nii.gz' \
    --t2='${SubjectsFolder}/${CASE}/hcp/${CASE}/T2w/${CASE}_strc_T2w_SPC1.nii.gz' \
    --t1template='${HCPPIPEDIR}/global/templates/MNI152_T1_0.7mm.nii.gz' \
    --t1templatebrain='${HCPPIPEDIR}/global/templates/MNI152_T1_0.7mm_brain.nii.gz' \
    --t1template2mm='${HCPPIPEDIR}/global/templates/MNI152_T1_2mm.nii.gz' \
    --t2template='${HCPPIPEDIR}/global/templates/MNI152_T2_0.7mm.nii.gz' \
    --t2templatebrain='${HCPPIPEDIR}/global/templates/MNI152_T2_0.7mm_brain.nii.gz' \
    --t2template2mm='${HCPPIPEDIR}/global/templates/MNI152_T2_2mm.nii.gz' \
    --templatemask='${HCPPIPEDIR}/global/templates/MNI152_T1_0.7mm_brain_mask.nii.gz' \
    --template2mmmask='${HCPPIPEDIR}/global/templates/MNI152_T1_2mm_brain_mask_dil.nii.gz' \
    --brainsize='150' \
    --fnirtconfig='${HCPPIPEDIR}/global/config/T1_2_MNI152_2mm.cnf' \
    --SEPhaseNeg='${SubjectsFolder}/${CASE}/hcp/${CASE}/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_AP_SB_SE.nii.gz' \
    --SEPhasePos='${SubjectsFolder}/${CASE}/hcp/${CASE}/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_PA_SB_SE.nii.gz' \
    --seechospacing='${SEEchoSpacing}' \
    --seunwarpdir='${SEUnwarpDir}' \
    --t1samplespacing='${T1SampleSpacing}' \
    --t2samplespacing='${T2SampleSpacing}' \
    --unwarpdir='${UnwarpDir}' \
    --gdcoeffs='NONE' \
    --avgrdcmethod='TOPUP' \
    --topupconfig='${HCPPIPEDIR}/global/config/b02b0.cnf' \
    --bfsigma=''"
    # Echo and eval the command
    echo "${RunCommand}" 2>&1 | tee -a ${OutputLog}
    echo "" 2>&1 | tee -a ${OutputLog}
    eval "${RunCommand}" 2>&1 | tee -a ${OutputLog}
    echo "" 2>&1 | tee -a ${OutputLog}

    # Check for completion: native volume space images & MNI space images
    if [ `ls ${SubjectsFolder}/$CASE/hcp/$CASE/MNINonLinear/T1w_restore_brain.nii.gz 2> /dev/null` ]; then 
        echo "---"  2>&1 | tee -a ${OutputLog}
        geho "Completed: ${SubjectsFolder}/$CASE/hcp/$CASE/MNINonLinear/T1w_restore_brain.nii.gz"  2>&1 | tee -a ${OutputLog}
        echo "---"  2>&1 | tee -a ${OutputLog}
         echo "---"  2>&1 | tee -a ${hcp1Log}
        geho "Completed: ${SubjectsFolder}/$CASE/hcp/$CASE/MNINonLinear/T1w_restore_brain.nii.gz"  2>&1 | tee -a ${hcp1Log}
        echo "---"  2>&1 | tee -a ${hcp1Log}
    else 
        echo "---"  2>&1 | tee -a ${OutputLog}
        reho "---------> ERROR: ${SubjectsFolder}/$CASE/hcp/$CASE/MNINonLinear/T1w_restore_brain.nii.gz not found!" 2>&1 | tee -a ${OutputLog}
        echo "---"  2>&1 | tee -a ${OutputLog}
        echo "---"  2>&1 | tee -a ${hcp1Log}
        reho "---------> ERROR: ${SubjectsFolder}/$CASE/hcp/$CASE/MNINonLinear/T1w_restore_brain.nii.gz not found!" 2>&1 | tee -a ${hcp1Log}
        echo "---"  2>&1 | tee -a ${hcp1Log}
    fi
done
cyaneho " ===> ~~~ FINISHED: $FunctionName ..." 2>&1 | tee -a ${OutputLog}
echo "" 2>&1 | tee -a ${OutputLog}
}


# ------------------------------------------------------------------------------
#  HCP FreeSurfer
# ------------------------------------------------------------------------------

hcp2() {
captureLog

echo "" 2>&1 | tee -a ${OutputLog}
cyaneho " ===> ~~~ RUNNING: $FunctionName ..." 2>&1 | tee -a ${OutputLog}
echo "" 2>&1 | tee -a ${OutputLog}

for CASE in $CASES; do
    CASE="sub-${CASE}"
    
    if [[ ${Site} == "Site-SI" ]]; then
	# -- Invert T1 if subject is missing T2w for Site-SI
	     if [ ! -f ${SubjectsFolder}/${CASE}/anat/sub-${CASE}_T2w.nii.gz ]; then
	     echo "Creating a T2w placeholder from T1w for $CASE from $Site..." 2>&1 | tee -a ${OutputLog} 
	        # invert t1 native space
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore.nii.gz -mul -1 ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore.nii.gz
	        # find max of t1w
	        T1wMax=`fslstats ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore.nii.gz -r | awk '{print $2}'`
	        # add max to rescale negative values in t2w
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore.nii.gz -add ${T1wMax} ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore.nii.gz
	        # remove low values in t1w
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore.nii.gz -thr 25 ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_Thr25.nii.gz
	        # binarize cleaned t1w
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_Thr25.nii.gz -bin ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_Thr25_bin.nii.gz
	        # invert mask
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_Thr25_bin.nii.gz -mul -1 -add 1 ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_Thr25_bin_inv.nii.gz
	        # find clusters
	        cluster -i ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_Thr25_bin_inv.nii.gz -t 0.5 -o ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_Thr25_bin_inv_clusters.nii.gz
	        # find max cluster number
	        maxind=`fslstats ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_Thr25_bin_inv_clusters.nii.gz -R | awk '{ print $2 }'`;
	        # threshold to get rid of everything except the max cluster (the background) and then the inverse is the filled mask
	        thresh=`echo $maxind - 0.5 | bc -l`
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_Thr25_bin_inv_clusters.nii.gz -thr $thresh -bin -mul -1 -add 1 ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_Thr25_bin_inv_clusters_filled.nii.gz
	        # Threshold below zero
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore.nii.gz -thr 0 ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore.nii.gz
	        # Add small value back into image
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore.nii.gz -add 20 ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore.nii.gz
	        # multiply T2w by cleaned binarized t1w
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w//T2w_acpc_dc_restore.nii.gz -mul ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_Thr25_bin_inv_clusters_filled.nii.gz ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore.nii.gz
	        
	        # invert t1 brain MNINonLinear
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_brain.nii.gz -mul -1 ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore_brain.nii.gz
	        # find max of t1w
	        T1wMax=`fslstats ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_brain.nii.gz -r | awk '{print $2}'`;
	        # add max to rescale negative values in t2w
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore_brain.nii.gz -add ${T1wMax} ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore_brain.nii.gz
	        # binarize T1w brain
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_brain.nii.gz -bin ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_brain_mask.nii.gz
	        # threshold below zero
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore_brain.nii.gz -thr 0 ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore_brain.nii.gz
	        # Add small value back into image
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore_brain.nii.gz -add 20 ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore_brain.nii.gz
	        # mask w/brain mask
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore_brain.nii.gz -mul${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_brain_mask.nii.gz ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore_brain.nii.gz
	        
	         
	        # invert t1 MNINonLinear
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore.nii.gz -mul -1 ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore.nii.gz
	        # find max of t1w
	        T1wMax=`fslstats ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore.nii.gz -r | awk '{print $2}'`;
	        # add max to rescale negative values in t2w
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore.nii.gz -add ${T1wMax} ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore.nii.gz
	        # remove low values in t1w
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore.nii.gz -thr 25 ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_Thr25.nii.gz
	        # binarize cleaned t1w
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_Thr25.nii.gz -bin ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_Thr25_bin.nii.gz
	        # invert mask
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_Thr25_bin.nii.gz -mul -1 -add 1 ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_Thr25_bin_inv.nii.gz
	        # find clusters
	        cluster -i ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_Thr25_bin_inv.nii.gz -t 0.5 -o ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_Thr25_bin_inv_clusters.nii.gz
	        # find max cluster number
	        maxind=`fslstats ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_Thr25_bin_inv_clusters.nii.gz -R | awk '{ print $2 }'`;
	        # threshold to get rid of everything except the max cluster (the background) and then the inverse is the filled mask
	        thresh=`echo $maxind - 0.5 | bc -l`
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_Thr25_bin_inv_clusters.nii.gz -thr $thresh -bin -mul -1 -add 1 ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_Thr25_bin_inv_clusters_filled.nii.gz
	        # Threshold below zero
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore.nii.gz -thr 0 ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore.nii.gz
	        # Add small value back into image
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore.nii.gz -add 20 ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore.nii.gz
	        # multiply T2w by cleaned binarized t1w
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear//T2w_restore.nii.gz -mul ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_Thr25_bin_inv_clusters_filled.nii.gz ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore.nii.gz
	        # invert t1 brain MNINonLinear
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_brain.nii.gz -mul -1 ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore_brain.nii.gz
	        # find max of t1w
	        T1wMax=`fslstats ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_brain.nii.gz -r | awk '{print $2}'`
	        # add max to rescale negative values in t2w
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore_brain.nii.gz -add ${T1wMax} ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore_brain.nii.gz
	        # binarize T1w brain
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_brain.nii.gz -bin ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_brain_mask.nii.gz
	        # threshold below zero
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore_brain.nii.gz -thr 0 ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore_brain.nii.gz
	        # Add small value back into image
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore_brain.nii.gz -add 20 ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore_brain.nii.gz
	        # mask w/brain mask
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore_brain.nii.gz -mul ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_brain_mask.nii.gz ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore_brain.nii.gz
	   
	        # copy back to T2w for FS run
	        cp ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore.nii.gz ${SubjectsFolder}/${CASE}/hcp/${CASE}/T2w/T2w_acpc_dc_restore.nii.gz
	        cp ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore_brain.nii.gz  ${SubjectsFolder}/${CASE}/hcp/${CASE}/T2w/T2w_acpc_dc_restore_brain.nii.gz
	
	        echo "Finished creating a T2w placeholder from T1w..." 2>&1 | tee -a ${OutputLog} 
	        echo  "" 2>&1 | tee -a ${OutputLog} 
	    fi
	    # -- Invert T1 if subject is missing T2w for Site-RU and Site-CBIC
	else
	    if [ ! -f ${SubjectsFolder}/${CASE}/anat/${CASE}_acq-HCP_T2w.nii.gz ]; then
	       echo "Creating a T2w placeholder from T1w for $CASE from $Site..." 2>&1 | tee -a ${OutputLog} 
	       # invert t1 native space
	       fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore.nii.gz -mul -1 ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore.nii.gz
	       # find max of t1w
	       T1wMax=`fslstats ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore.nii.gz -r | awk '{print $2}'`
	       # add max to rescale negative values in t2w
	       fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore.nii.gz -add ${T1wMax} ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore.nii.gz
	       # remove low values in t1w
	       fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore.nii.gz -thr 25 ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_Thr25.nii.gz
	       # binarize cleaned t1w
	       fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_Thr25.nii.gz -bin ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_Thr25_bin.nii.gz
	       # invert mask
	       fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_Thr25_bin.nii.gz -mul -1 -add 1 ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_Thr25_bin_inv.nii.gz
	       # find clusters
	       cluster -i ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_Thr25_bin_inv.nii.gz -t 0.5 -o ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_Thr25_bin_inv_clusters.nii.gz
	       # find max cluster number
	       maxind=`fslstats ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_Thr25_bin_inv_clusters.nii.gz -R | awk '{ print $2 }'`;
	       # threshold to get rid of everything except the max cluster (the background) and then the inverse is the filled mask
	       thresh=`echo $maxind - 0.5 | bc -l`
	       fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_Thr25_bin_inv_clusters.nii.gz -thr $thresh -bin -mul -1 -add 1 ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_Thr25_bin_inv_clusters_filled.nii.gz
	       # Threshold below zero
	       fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore.nii.gz -thr 0 ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore.nii.gz
	       # Add small value back into image
	       fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore.nii.gz -add 20 ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore.nii.gz
	       # multiply T2w by cleaned binarized t1w
	       fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w//T2w_acpc_dc_restore.nii.gz -mul ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_Thr25_bin_inv_clusters_filled.nii.gz ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore.nii.gz
	       
	        # invert t1 brain MNINonLinear
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_brain.nii.gz -mul -1 ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore_brain.nii.gz
	        # find max of t1w
	        T1wMax=`fslstats ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_brain.nii.gz -r | awk '{print $2}'`
	        # add max to rescale negative values in t2w
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore_brain.nii.gz -add ${T1wMax} ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore_brain.nii.gz
	        # binarize T1w brain
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_brain.nii.gz -bin ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_brain_mask.nii.gz
	        # threshold below zero
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore_brain.nii.gz -thr 0 ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore_brain.nii.gz
	        # Add small value back into image
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore_brain.nii.gz -add 20 ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore_brain.nii.gz
	        # mask w/brain mask
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore_brain.nii.gz -mul${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_brain_mask.nii.gz ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore_brain.nii.gz
	        
	        # invert t1 MNINonLinear
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore.nii.gz -mul -1 ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore.nii.gz
	        # find max of t1w
	        T1wMax=`fslstats ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore.nii.gz -r | awk '{print $2}'`
	        # add max to rescale negative values in t2w
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore.nii.gz -add ${T1wMax} ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore.nii.gz
	        # remove low values in t1w
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore.nii.gz -thr 25 ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_Thr25.nii.gz
	        # binarize cleaned t1w
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_Thr25.nii.gz -bin ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_Thr25_bin.nii.gz
	        # invert mask
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_Thr25_bin.nii.gz -mul -1 -add 1 ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_Thr25_bin_inv.nii.gz
	        # find clusters
	        cluster -i ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_Thr25_bin_inv.nii.gz -t 0.5 -o ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_Thr25_bin_inv_clusters.nii.gz
	        # find max cluster number
	        maxind=`fslstats ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_Thr25_bin_inv_clusters.nii.gz -R | awk '{ print $2 }'`;
	        # threshold to get rid of everything except the max cluster (the background) and then the inverse is the filled mask
	        thresh=`echo $maxind - 0.5 | bc -l`
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_Thr25_bin_inv_clusters.nii.gz -thr $thresh -bin -mul -1 -add 1 ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_Thr25_bin_inv_clusters_filled.nii.gz
	        # Threshold below zero
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore.nii.gz -thr 0 ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore.nii.gz
	        # Add small value back into image
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore.nii.gz -add 20 ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore.nii.gz
	        # multiply T2w by cleaned binarized t1w
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear//T2w_restore.nii.gz -mul ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_Thr25_bin_inv_clusters_filled.nii.gz ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore.nii.gz
	        # invert t1 brain MNINonLinear
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_brain.nii.gz -mul -1 ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore_brain.nii.gz
	        # find max of t1w
	        T1wMax=`fslstats ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_brain.nii.gz -r | awk '{print $2}'`
	        # add max to rescale negative values in t2w
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore_brain.nii.gz -add ${T1wMax} ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore_brain.nii.gz
	        # binarize T1w brain
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_brain.nii.gz -bin ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_brain_mask.nii.gz
	        # threshold below zero
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore_brain.nii.gz -thr 0 ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore_brain.nii.gz
	        # Add small value back into image
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore_brain.nii.gz -add 20 ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore_brain.nii.gz
	        # mask w/brain mask
	        fslmaths ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore_brain.nii.gz -mul ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T1w_restore_brain_mask.nii.gz ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/T2w_restore_brain.nii.gz
	        
	        # copy back to T2w for FS run
	        cp ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore.nii.gz ${SubjectsFolder}/${CASE}/hcp/${CASE}/T2w/T2w_acpc_dc_restore.nii.gz
	        cp ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T2w_acpc_dc_restore_brain.nii.gz  ${SubjectsFolder}/${CASE}/hcp/${CASE}/T2w/T2w_acpc_dc_restore_brain.nii.gz
	
	        echo "Finished creating a T2w placeholder from T1w..." 2>&1 | tee -a ${OutputLog} 
	        echo  "" 2>&1 | tee -a ${OutputLog}   
	   fi       
	fi
	      
    # Overwrite prior hcp2 run if requested 
    if [[ ${Overwrite} == "yes" ]]; then
        reho "Overwrite set to: $Overwrite"
        reho "Deleting --> ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/${CASE}" 2>&1 | tee -a ${OutputLog} 
        echo  "" 2>&1 | tee -a ${OutputLog} 
        rm -rf ${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/${CASE} 2> /dev/null
    fi
    
    echo "Executing hcp2..." 2>&1 | tee -a ${OutputLog} 
    
    # Define the command
    RunCommand="${HCPPIPEDIR}/FreeSurfer/FreeSurferPipeline.sh \
    --subjectDIR='${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/' \
    --subject='${CASE}' \
    --t1='${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore.nii.gz' \
    --t1brain='${SubjectsFolder}/${CASE}/hcp/${CASE}/T1w/T1w_acpc_dc_restore_brain.nii.gz' \
    --t2='${SubjectsFolder}/${CASE}/hcp/${CASE}/T2w/T2w_acpc_dc_restore.nii.gz'"
    
    # Echo and eval the command
    echo "${RunCommand}" 2>&1 | tee -a ${OutputLog}
    echo "" 2>&1 | tee -a ${OutputLog}
    eval "${RunCommand}" 2>&1 | tee -a ${OutputLog}
    echo "" 2>&1 | tee -a ${OutputLog}
done

cyaneho " ===> ~~~ FINISHED: $FunctionName ..." 2>&1 | tee -a ${OutputLog}
echo "" 2>&1 | tee -a ${OutputLog}

}
# ------------------------------------------------------------------------------
#  HCP PostFreeSurfer
# ------------------------------------------------------------------------------

# ==> Input variables
# StudyFolder=`opts_GetOpt1 "--path" $@`
# Subject=`opts_GetOpt1 "--subject" $@`
# SurfaceAtlasDIR=`opts_GetOpt1 "--surfatlasdir" $@`
# GrayordinatesSpaceDIR=`opts_GetOpt1 "--grayordinatesdir" $@`
# GrayordinatesResolutions=`opts_GetOpt1 "--grayordinatesres" $@`
# HighResMesh=`opts_GetOpt1 "--hiresmesh" $@`
# LowResMeshes=`opts_GetOpt1 "--lowresmesh" $@`
# SubcorticalGrayLabels=`opts_GetOpt1 "--subcortgraylabels" $@`
# FreeSurferLabels=`opts_GetOpt1 "--freesurferlabels" $@`
# ReferenceMyelinMaps=`opts_GetOpt1 "--refmyelinmaps" $@`
# CorrectionSigma=`opts_GetOpt1 "--mcsigma" $@`
# RegName=`opts_GetOpt1 "--regname" $@`
# InflateExtraScale=`opts_GetOpt1 "--inflatescale" $@`

hcp3() {
captureLog

echo "" 2>&1 | tee -a ${OutputLog}
cyaneho " ===> ~~~ RUNNING: $FunctionName ..." 2>&1 | tee -a ${OutputLog}
echo "" 2>&1 | tee -a ${OutputLog}

for CASE in $CASES; do
    CASE="sub-${CASE}"

    RunCommand="${HCPPIPEDIR}/PostFreeSurfer/PostFreeSurferPipeline.sh \
    --path='${SubjectsFolder}/${CASE}/hcp' \
    --subject='${CASE}' \
    --surfatlasdir='${HCPPIPEDIR}/global/templates/standard_mesh_atlases' \
    --grayordinatesdir='${HCPPIPEDIR}/global/templates/91282_Greyordinates' \
    --grayordinatesres='2' \
    --hiresmesh='164' \
    --lowresmesh='32' \
    --subcortgraylabels='${HCPPIPEDIR}/global/config/FreeSurferSubcorticalLabelTableLut.txt' \
    --freesurferlabels='${HCPPIPEDIR}/global/config/FreeSurferAllLut.txt' \
    --refmyelinmaps='${HCPPIPEDIR}/global/templates/standard_mesh_atlases/Conte69.MyelinMap_BC.164k_fs_LR.dscalar.nii' \
    --regname='FS' "

    # Echo and eval the command
    echo "${RunCommand}" 2>&1 | tee -a ${OutputLog}
    echo "" 2>&1 | tee -a ${OutputLog}
    eval "${RunCommand}" 2>&1 | tee -a ${OutputLog}
    echo "" 2>&1 | tee -a ${OutputLog}
    
    # echo "${RunCommand}" 2>&1 | tee -a ${hcp3Log}
    # echo "" 2>&1 | tee -a ${hcp3Log}
    # eval "${RunCommand}" 2>&1 | tee -a ${hcp3Log}
    # echo "" 2>&1 | tee -a ${hcp3Log}
done

cyaneho " ===> ~~~ FINISHED: $FunctionName ..." 2>&1 | tee -a ${OutputLog}
echo "" 2>&1 | tee -a ${OutputLog}

}

# ------------------------------------------------------------------------------
#  HCP fMRIVolume
# ------------------------------------------------------------------------------
# Remember to change the BOLD number in BOLDS= before the loop
hcp4() {
captureLog

echo "" 2>&1 | tee -a ${OutputLog}
cyaneho " ===> ~~~ RUNNING: $FunctionName ..." 2>&1 | tee -a ${OutputLog}
echo "" 2>&1 | tee -a ${OutputLog}

if [[ ${Site} == "Site-SI" ]]; then SEEchoSpacing="0.00071998"; SEUnwarpDir="-y"; fi
if [[ ${Site} == "Site-RU" ]]; then SEEchoSpacing="0.000550001"; SEUnwarpDir="-y"; fi
if [[ ${Site} == "Site-CBIC" ]]; then SEEchoSpacing="0.00049999"; SEUnwarpDir="-y"; fi

BOLDS="2"
for CASE in $CASES; do
    CASE="sub-${CASE}"
        for BOLD in ${BOLDS}; do

         # Fix Site-SI geometry for spin echos to match BOLD
         if [[ ${Site} == "Site-SI" ]]; then
             # Fix PA map
             cp ${SubjectsFolder}/${CASE}/hcp/${CASE}/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_AP_SB_SE.nii.gz ${SubjectsFolder}/${CASE}/hcp/${CASE}/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_AP_SB_SE_Original.nii.gz 
             fsl_rigid_register -r ${SubjectsFolder}/${CASE}/hcp/${CASE}/BOLD_1_SBRef_fncb/${CASE}_fncb_BOLD_1_SBRef.nii.gz \
             -i ${SubjectsFolder}/${CASE}/hcp/${CASE}/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_AP_SB_SE_Original.nii.gz \
             -o ${SubjectsFolder}/${CASE}/hcp/${CASE}/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_AP_SB_SE.nii.gz \
             -interp nearestneighbour
             # Fix AP map
             cp ${SubjectsFolder}/${CASE}/hcp/${CASE}/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_PA_SB_SE.nii.gz ${SubjectsFolder}/${CASE}/hcp/${CASE}/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_PA_SB_SE_Original.nii.gz 
             fsl_rigid_register -r ${SubjectsFolder}/${CASE}/hcp/${CASE}/BOLD_1_SBRef_fncb/${CASE}_fncb_BOLD_1_SBRef.nii.gz \
             -i ${SubjectsFolder}/${CASE}/hcp/${CASE}/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_PA_SB_SE_Original.nii.gz \
             -o ${SubjectsFolder}/${CASE}/hcp/${CASE}/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_PA_SB_SE.nii.gz \
             -interp nearestneighbour
         fi
         
          echo ""
          geho " -- Working on $BOLD" 2>&1 | tee -a ${OutputLog}
          echo ""
          
             RunCommand="${HCPPIPEDIR}/fMRIVolume/GenericfMRIVolumeProcessingPipeline.sh \
             --path='${SubjectsFolder}/${CASE}/hcp' \
             --subject='${CASE}' \
             --fmriname='${BOLD}' \
             --fmritcs='${SubjectsFolder}/${CASE}/hcp/${CASE}/BOLD_${BOLD}_fncb/${CASE}_fncb_BOLD_${BOLD}.nii.gz' \
             --fmriscout='${SubjectsFolder}/${CASE}/hcp/${CASE}/BOLD_${BOLD}_SBRef_fncb/${CASE}_fncb_BOLD_${BOLD}_SBRef.nii.gz' \
             --SEPhaseNeg='${SubjectsFolder}/${CASE}/hcp/${CASE}/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_AP_SB_SE.nii.gz' \
             --SEPhasePos='${SubjectsFolder}/${CASE}/hcp/${CASE}/SpinEchoFieldMap1_fncb/${CASE}_fncb_BOLD_PA_SB_SE.nii.gz' \
             --echospacing='${SEEchoSpacing}' \
             --unwarpdir='${SEUnwarpDir}' \
             --fmrires='2' \
             --dcmethod='TOPUP' \
             --topupconfig='${HCPPIPEDIR}/global/config/b02b0.cnf' \
             --usejacobian='true' \
             --biascorrection='SEBASED'"
             
          echo ""
          echo "$RunCommand"
          echo ""

          echo ""
          geho " -- Working on $BOLD" 2>&1 | tee -a ${OutputLog}
          echo ""
        done       
                     
    # --fmapmag='NONE' \
    # --fmapphase='NONE' \
    # --fmapgeneralelectric='NONE' \
    # --echodiff='NONE' \
    # --gdcoeffs='NONE' \
    # --dof='NONE' \
    # --printcom='NONE' \
    # --mctype= 'NONE'"

    # Echo and eval the command
    echo "${RunCommand}" 2>&1 | tee -a ${OutputLog}
    echo "" 2>&1 | tee -a ${OutputLog}
    eval "${RunCommand}" 2>&1 | tee -a ${OutputLog}
    echo "" 2>&1 | tee -a ${OutputLog}
    
    # echo "${RunCommand}" 2>&1 | tee -a ${VolumeLog}
    # echo "" 2>&1 | tee -a ${VolumeLog}
    # eval "${RunCommand}" 2>&1 | tee -a ${VolumeLog}
    # echo "" 2>&1 | tee -a ${VolumeLog}
done

cyaneho " ===> ~~~ FINISHED: $FunctionName ..." 2>&1 | tee -a ${OutputLog}
echo "" 2>&1 | tee -a ${OutputLog}

}
 
# ------------------------------------------------------------------------------
#  HCP fMRISurface
# ------------------------------------------------------------------------------
# ==> Input variables
# Path=`opts_GetOpt1 "--path" $@`  # "$1"
# Subject=`opts_GetOpt1 "--subject" $@`  # "$2"
# NameOffMRI=`opts_GetOpt1 "--fmriname" $@`  # "$6"
# LowResMesh=`opts_GetOpt1 "--lowresmesh" $@`  # "$6"
# FinalfMRIResolution=`opts_GetOpt1 "--fmrires" $@`  # "${14}"
# SmoothingFWHM=`opts_GetOpt1 "--smoothingFWHM" $@`  # "${14}"
# GrayordinatesResolution=`opts_GetOpt1 "--grayordinatesres" $@`  # "${14}"
# RegName=`opts_GetOpt1 "--regname" $@`
# REMEMBER TO CHANGE THE NUMBER OF fmriname FOR EACH BOLD

hcp5() {
captureLog

echo "" 2>&1 | tee -a ${OutputLog}
cyaneho " ===> ~~~ RUNNING: $FunctionName ..." 2>&1 | tee -a ${OutputLog}
echo "" 2>&1 | tee -a ${OutputLog}

for CASE in $CASES; do
    CASE="sub-${CASE}"
    RunCommand="${HCPPIPEDIR}/fMRISurface/GenericfMRISurfaceProcessingPipeline.sh \
    --path='${SubjectsFolder}/${CASE}/hcp' \
    --subject='${CASE}' \
    --fmriname='6' \
    --lowresmesh='32' \
    --fmrires='2' \
    --smoothingFWHM='2' \
    --grayordinatesres='2' \
    --regname='FS' "
    
    # Echo and eval the command
    echo "${RunCommand}" 2>&1 | tee -a ${OutputLog}
    echo "" 2>&1 | tee -a ${OutputLog}
    eval "${RunCommand}" 2>&1 | tee -a ${OutputLog}
    echo "" 2>&1 | tee -a ${OutputLog}
    
    # echo "${RunCommand}" 2>&1 | tee -a ${SurfaceLog}
    # echo "" 2>&1 | tee -a ${SurfaceLog}
    # eval "${RunCommand}" 2>&1 | tee -a ${SurfaceLog}
    # echo "" 2>&1 | tee -a ${SurfaceLog}
done


cyaneho " ===> ~~~ FINISHED: $FunctionName ..." 2>&1 | tee -a ${OutputLog}
echo "" 2>&1 | tee -a ${OutputLog}

}



# ------------------------------------------------------------------------------
# ICA Decomposition & FIX (ICAFIX)
# ------------------------------------------------------------------------------
icafix() {
captureLog

echo "" 2>&1 | tee -a ${OutputLog}
cyaneho " ===> ~~~ RUNNING: $FunctionName ..." 2>&1 | tee -a ${OutputLog}
echo "" 2>&1 | tee -a ${OutputLog}

# -- Set R dependencies fully
module load Apps/R/3.5.1-generic 
Rscript ${HBNCode}/FIXICA_dependencies.R 2>&1 | tee -a ${OutputLog}

BOLDS="1"
for CASE in $CASES; do
    CASE="sub-${CASE}"
    echo "  ${CASE}"
        for BOLD in ${BOLDS}; do
            # Define input parameters
            Filter=2000
            MovCorr="TRUE"
            RunCommand="${HCPPIPEDIR}/ICAFIX/hcp_fix ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/Results/${BOLD}/${BOLD}.nii.gz ${Filter} ${MovCorr}"
            echo "About to run ${RunCommand}"; echo "";
            rm -r ${SubjectsFolder}/${CASE}/hcp/${CASE}/MNINonLinear/Results/${BOLD}/${BOLD}*_hp2000* &> /dev/null
            # Echo and eval the command
            echo "${RunCommand}" 2>&1 | tee -a ${OutputLog}
            echo "" 2>&1 | tee -a ${OutputLog}
            eval "${RunCommand}" 2>&1 | tee -a ${OutputLog}
            echo "" 2>&1 | tee -a ${OutputLog}
        done
done

cyaneho " ===> ~~~ FINISHED: $FunctionName ..." 2>&1 | tee -a ${OutputLog}
echo "" 2>&1 | tee -a ${OutputLog}

}

# ------------------------------------------------------------------------------
# POSTFIX
# ------------------------------------------------------------------------------

postfix() {
captureLog

echo "" 2>&1 | tee -a ${OutputLog}
cyaneho " ===> ~~~ RUNNING: $FunctionName ..." 2>&1 | tee -a ${OutputLog}
echo "" 2>&1 | tee -a ${OutputLog}

BOLDS="1"
Filter="2000"
ReUseHighPass="NO" # Use YES if using multi-run ICA-FIX, otherwise use NO
DualScene="${HCPPIPEDIR}/PostFix/PostFixScenes/ICA_Classification_DualScreenTemplate.scene"
SingleScene="${HCPPIPEDIR}/PostFix/PostFixScenes/ICA_Classification_SingleScreenTemplate.scene"
MatlabMode="1" #Mode=0 compiled Matlab, Mode=1 interpreted Matlab

for CASE in $CASES ; do
  for BOLD in ${BOLDS} ; do
      echo "    ${Subject}"
      echo "About to run ${HCPPIPEDIR}/PostFix/PostFix.sh"
       RunCommand="${HCPPIPEDIR}/PostFix/PostFix.sh \
        --study-folder=${StudyFolder} \
        --subject=${CASE} \
        --fmri-name=${BOLD} \
        --high-pass=${Filter} \
        --template-scene-dual-screen=${DualScene} \
        --template-scene-single-screen=${SingleScene} \
        --reuse-high-pass=${ReUseHighPass} \
        --matlab-run-mode=${MatlabMode} "
        
        echo "${RunCommand}" 2>&1 | tee -a ${OutputLog}
        echo "" 2>&1 | tee -a ${OutputLog}
        eval "${RunCommand}" 2>&1 | tee -a ${OutputLog}
        echo "" 2>&1 | tee -a ${OutputLog}
  done
done

cyaneho " ===> ~~~ FINISHED: $FunctionName ..." 2>&1 | tee -a ${OutputLog}
echo "" 2>&1 | tee -a ${OutputLog}

}

# ------------------------------------------------------------------------------
# RestingStateStats
# ------------------------------------------------------------------------------

# usage() {
# 	echo ""
# 	echo "  Compute Resting State Statistics"
# 	echo ""
# 	echo "  Usage: ${g_script_name} <options>"
# 	echo ""
# 	echo "  Options: [ ] = optional; < > = user supplied value"
# 	echo ""
# 	echo "   [--help] : show usage information and exit"
# 	echo "    --path=<path to study folder> OR --study-folder=<path to study folder>"
# 	echo "    --subject=<subject ID>"
# 	echo "    --fmri-name=<fMRI name>"
# 	echo "    --high-pass=<high pass>"
# 	echo "   [--reg-name=<registration name> (e.g. NONE or MSMSulc)] defaults to NONE if not specified"
# 	echo "    --low-res-mesh=<low resolution mesh size> (in thousands, e.g. 32 --> 32k)"
# 	echo "    --final-fmri-res=<final fMRI resolution> (in millimeters)"
# 	echo "    --brain-ordinates-res=<brain ordinates resolution> (in millimeters)"
# 	echo "    --smoothing-fwhm=<smoothing full width at half max>"
# 	echo "    --output-proc-string=<output processing string>"
# 	echo "   [--dlabel-file=<dlabel file>] defaults to NONE if not specified"
# 	echo "   [--matlab-run-mode={0, 1, 2}] defaults to 0 (Compiled Matlab)"
# 	echo "     0 = Use compiled Matlab"
# 	echo "     1 = Use Matlab"
# 	echo "     2 = Use Octave"
# 	echo "   [--bc-mode={REVERT,NONE,CORRECT}] defaults to REVERT"
# 	echo "     REVERT = Revert minimal preprocessing pipelines bias field correction"
# 	echo "     NONE = Do not change bias field correction"
# 	echo "     CORRECT = Revert and apply corrected bias field correction, requires ${ResultsFolder}/${fMRIName}_Atlas[${RegName}]_real_bias.dscalar.nii"
# 	echo "   [--out-string=<out-string> defaults to 'stats'"
# 	echo "   [--wm=<NONE | FreeSurfer Label Config File>]"
# 	echo "   [--csf=<NONE | FreeSurfer Label Config File>]"
# 	echo ""
# }
# 
# RestingStateStats() {
# captureLog
# 
# echo "" 2>&1 | tee -a ${OutputLog}
# cyaneho " ===> ~~~ RUNNING: $FunctionName ..." 2>&1 | tee -a ${OutputLog}
# echo "" 2>&1 | tee -a ${OutputLog}
# 
# BOLDS="1"
# for CASE in $CASES; do
#     CASE="sub-${CASE}"
#     echo "  ${CASE}"
#         for BOLD in ${BOLDS}; do
#         echo "  ${BOLD}"
#         
#         echo "About to run ${HCPPIPEDIR}/RestingStateStats/RestingStateStats "
#     
#        RunCommand="{HCPPIPEDIR}/RestingStateStats/RestingStateStats \
#         --path='${SubjectsFolder}/${CASE}/hcp' \
#         --subject='${CASE}' \
#         --fmri-name='1' \
#         --high-pass='2000' \
#         --low-res-mesh='32' \
#         --final-fmri-res='2' \
#         --brain-ordinates-res='2' \
#         --smoothing-fwhm='2' \
#         --output-proc-string='RSS' "
#         
#          # Echo and eval the command
#          echo "${RunCommand}" 2>&1 | tee -a ${OutputLog}
#          echo "" 2>&1 | tee -a ${OutputLog}
#          eval "${RunCommand}" 2>&1 | tee -a ${OutputLog}
#          echo "" 2>&1 | tee -a ${OutputLog}
#          
#          echo "${RunCommand}" 2>&1 | tee -a ${RestingStateStatsLog}
#          echo "" 2>&1 | tee -a ${RestingStateStatsLog}
#          eval "${RunCommand}" 2>&1 | tee -a ${RestingStateStatsLog}
#          echo "" 2>&1 | tee -a ${RestingStateStatsLog}
#   done
# done
# 
# cyaneho " ===> ~~~ FINISHED: $FunctionName ..." 2>&1 | tee -a ${OutputLog}
# echo "" 2>&1 | tee -a ${OutputLog}
# 
# }

# ------------------------------------------------------------------------------
# Parcellate and Generate FC Matrixes
# ------------------------------------------------------------------------------

# ------------------------------------------------------------------------------
#  Run function
# ------------------------------------------------------------------------------

for FunctionToRun in ${FunctionsToRun}; do
    echo ""
    echo "===> Starting up: $FunctionToRun"
    echo ""
    
    $FunctionToRun
    
    echo ""
    echo "===> Finished with: $FunctionToRun"
    echo ""
done