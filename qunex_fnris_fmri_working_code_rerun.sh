
# ------------------------------------
# ----- MISCELLANEOUS COMMANDS -------
# ------------------------------------

# Day node
sshcpuday
sshcpuweek
ssh transfer


# Git commands:
git add ./*; git commit -m "added hbnasd working code"; git push 


# Help command on QuNex
qx <command name>

#To access QuNex on the shell and run commands interactively
sshcpuday
qrun
    
# To check partitions in use
squeue -u ss2569
    

# ------------------------------------
# ----------- QUNEX COMMANDS ----------
# ------------------------------------

# -- Steps to set up QuNex environment the FIRST TIME you use it
# -- Go to your HOME FOLDER
cd $HOME

# -- Create the qunex subfolder
mkdir qunex

# -- Go into the newly created folder
cd qunex

# -- Login into the Docker repository for QuNex. Where you replace <username> with your username. You can get it, or change it at https://gitlab.qunex.yale.edu/-/profile/ account. 
docker login gitlab.qunex.yale.edu:5002 -u sara.sanchez.alonso@yale.edu




# This is how you would manually create a new study off the singularity shell (not to be confused with the singularity container that can be scheduled through the scheduler flag)
export STUDY_NAME="fMRI_fNIRS_rerun" 
export WORK_DIR="${HOME}/project/Studies"
cd $WORK_DIR
ls
qunex create_study $STUDY_NAME

# List of functions to be run with QuNex
create_study  # Setup study and create folder structure. It should be done only once at the start of the study
map_raw_data  # This function creates a subject folders under sessions and  transfers zip dicoms into an inbox folder 
import_dicom  # Onboard DICOM data. It may take up to one hour
create_session_info  # Prepare data for HCP pipelines
setup_hcp  # Prepare data for HCP pipelines
create_batch  # # Prepare data for HCP pipelines. It needs batch file
hcp_pre_freesurfer  # HCP preprocessing
hcp_freesurfer # HCP preprocessing, takes about 24 hrs
hcp_post_freesurfer  # HCP preprocessing
hcp_fmri_volume  # HCP preprocessing
hcp_fmri_surface  # HCP preprocessing
run_qc_t1w # Qualitative QC of T1
run_qc_t2w  # Qualitative QC of T2
run_qc_bold  # Qualitative QC of BOLD runs
map_hcp_data
create_bold_brain_masks #  Quantitative QC
compute_bold_stats  # Quantitative QC, note that here you will have to include the name of the bold run in the turnkey command
create_stats_report #  Quantitative QC, note that here you will have to include the name of the bold run in the turnkey command (all names together separated by a pipe |)
extract_nuisance_signal #  Quantitative QC
'----> Perform visual QC of structural and functional images before proceeding'
'----> Generate event (fidl) and summary (conc) files before proceeding. They are stored in sessions/inbox. These files are created manually. Check code.'
preprocess_bold #  first level single-subject GLM
preprocess_conc #  first level single-subject GLM
'----> Generate list files before proceeding. This file has to be created manually.'
general_extract_glm_volumes  # Extract whole-brain effects of interest
run_palm  # Perform group level CIFTI or volume-based analyses via PALM
mask_map, join_maps # Threshold,  combine and prepare maps for visualization
general_find_peaks  # Identify cluster peaks and get their information


# -- MAPPING FILE: Note that the mapping files will have to be creating for each subject individually if the name of the runs in XNAT is not the same across participants. Be very careful when entering the input mapping file to make sure you are using the correct mapping file. the command create_session_info will use the information in the file session.txt and from there the mapping file will be created for each subject. The session txt file is created when running the import_dicom function 

# -- BATCH FILE: A new batch file is created by default when running the function create_batch. Some parameters will have to be set manually before running the pipelines. For example, if there is no Sbref available, this will have to be specified in the batch file. 

# -- CONC and FIDL FILES: Which BOLD images and in what order they were acquired during task performance. This information is provided using .conc files. The second piece of information is the exact timing and duration of events that are to be modeled in the task GLM analysis. This information is provided in .fidl files. .conc and .fidl files have to be created manually and for each session separately. For the specific format of both files see the specification of fidl and conc files.

# -- LIST FILES:A .list file should contain information on the session id for each session included in the analysis, followed by the directory to the file with GLM estimates for that session. List files (*.list) are similar to conc files in that they list the files that are related to a single analysis. Whereas conc files list only one type of image files that are to be concatenated, list files enumerate different types of files necessary for a specific analysis grouped by sessions (or subjects). To ease generation of .list files, a create_list QuNex command is available. The command can be called with a set of parameters that allow flexible generation of .list files for a specific set of sessions and the desired set of files

# -- The following commands (commented out), only need to be run once to make the file executable
# -- Add to path # To run this commands, you do not need to be on a day/week node because you are using the scheduler
# PATH=${HOME}/qunex:${PATH}

# -- Make executable
# chmod a+x ${HOME}/qunex/qunex_container  #  /gpfs/loomis/project/aslin/ss2569/Studies

# -- For Singularity define an absolute path to the image
# export QUNEX_CONTAINER=${HOME}/software/Singularity/qunex_suite-0.90.10.sif


# -- After running create_study, make sure that the following curl calls are executed to populate the raw data folder: 
# Transferring data from XNAT: On XNAT, add the MR Sessions tab. Edit columns such that you have the following columns: MR ID, Date, Subject, Session (i.e., Subject Accession Number). Use several tmux windows to speed up the process
# tmux
# ssh transfer
# cd /home/ss2569/project/Studies/fMRI_fNIRS/sessions/inbox/MR
# curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01521/scans/ALL/files\?format=zip --output CF4DF134TASK.zip
# curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01974/scans/ALL/files\?format=zip --output 2D4F1A3FTASK.zip
# curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02020/scans/ALL/files\?format=zip --output 0CD703D8MOV.zip
# curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01843/scans/ALL/files\?format=zip --output 2D4F1A3FMOV.zip
# curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01791/scans/ALL/files\?format=zip --output 4F240048TASK.zip




# ------------------------------------
# ----------- DATA ANALYSIS ----------
# ------------------------------------

# -- Set the name of the study
export STUDY_NAME="fMRI_fNIRS_rerun"
#export STUDY_NAME="HBN_BBRF_rerun"

# -- Set your working directory
export WORK_DIR="/gpfs/gibbs/pi/aslin/ss2569/Studies"

 
# -- Location of previously prepared data
export RAW_DATA="${WORK_DIR}/${STUDY_NAME}/sessions/inbox/MR"


# -- Batch parameters file         
# -- This file needs to be added after create_study is executed and after the study_name variable is used in QuNex to generate the folder structure using create_study 
export INPUT_BATCH_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_batch_rerun.txt"

# -- Mapping file  
# -- This required special attention to ensure that the correct T1w file is referenced from the sessions.txt 
# -- This file needs to be added after create_study is executed and after the study_name variable is used in QuNex to generate the folder structure using create_study
#export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_2D4F1A3FTASK_rerun.txt"

# -- Sessions to run
#export SESSIONS="2D4F1A3FTASK, 4F240048TASK, CF4DF134TASK, 0CD703D8MOV, 2D4F1A3FMOV"
export SESSIONS="4F240048TASK"


# -- You will run everything locally
export RUNTURNKEY_TYPE="local"

# -- List the processing steps (QuNex commands) you want to run
# -- The sequence below first prepares the data 
# -- and then executes the whole HCP minimal preprocessing pipeline
#export RUNTURNKEY_STEPS="create_study,map_raw_data,import_dicom,create_session_info,setup_hcp,create_batch,hcp_pre_freesurfer,hcp_freesurfer,hcp_post_freesurfer,hcp_fmri_volume,hcp_fmri_surface"
                     #"create_study map_raw_data import_dicom create_session_info setup_hcp create_batch export_hcp hcp_pre_freesurfer hcp_freesurfer hcp_post_freesurfer 
                     #run_qc_t1w run_qc_t2w run_qc_myelin hcp_fmri_volume hcp_fmri_surface run_qc_bold hcpd run_qc_dwi dwi_legacy run_qc_dwi_legacy dwi_eddy_qc run_qc_dwi_eddy 
                     #dwi_dtifit run_qc_dwi_dtifit dwi_bedpostx_gpu run_qc_dwi_process run_qc_dwi_bedpostx dwi_pre_tractography dwi_parcellate 
                     #dwi_seed_tractography_dense run_qc_custom map_hcp_data create_bold_brain_masks compute_bold_stats create_stats_report 
                     #extract_nuisance_signal preprocess_bold preprocess_conc general_plot_bold_timeseries bold_parcellation parcellate_bold 
                     #compute_bold_fc_seed compute_bold_fc_gbc run_qc_bold_fc 

#export RUNTURNKEY_STEPS="create_study"   # This is the first run_turnkey step that needs to be executed prior to continuing. After this step is done, the XNAT raw data needs to be populated and the mapping file and the batch file need to be prepared prior to continuing with map_raw_data

export RUNTURNKEY_STEPS="compute_bold_stats"
# This step can be executed after create_study has been run, data has been transferred from XNAT into the appropriate raw data location and the input batch and mapping files were staged. In  other words, map_raw_data cannot be executed if there is no data inside the study folder location. This step has to be completed manually as commented in lines 33 and 34 above.


# -- Note to self: This step can follow a run_turnkey command that uses create_study, either directly from the command line (see top of code) or through the contained via the scheduler flag. 
#   --sessions="${SESSIONS}" \  # A list of sessions to manually input and to run locally on the file, which will bypass the batch 
#   --sessionids="${SESSIONS}" \ # A list of sessions to select from the batch explicitly 
#   --sessionsfoldername="sessions" \ # flag not presentin run_turnkey because it is a generic qunex command that the entire suite reads irrespective of any one command
#   --container="${QUNEX_CONTAINER}" \ # flag not present in run_turnkey because it is a generic qunex command that the entire suite reads irrespective of any one command


qunex_container run_turnkey \
  --rawdatainput="${RAW_DATA}" \
  --batchfile="${INPUT_BATCH_FILE}" \
  --mappingfile="${INPUT_MAPPING_FILE}" \
  --workingdir="${WORK_DIR}" \
  --projectname="${STUDY_NAME}" \
  --path="${WORK_DIR}/${STUDY_NAME}" \
  --sessions="${SESSIONS}" \
  --sessionids="${SESSIONS}" \
  --sessionsfolder="sessions" \
  --turnkeytype="${RUNTURNKEY_TYPE}" \
  --container="${QUNEX_CONTAINER}" \
  --bolds="langmath|checkerboard|rest|movieDM|movieTP" \
  --overwrite="yes" \
  --turnkeysteps="${RUNTURNKEY_STEPS}" \
  --parsessions="1" \
  --scheduler="SLURM,time=23:59:00,ntasks=1,cpus-per-task=1,mem-per-cpu=8000,partition=day"
  
#   qunex_container v0.1.0
#
#   qunexContaiiner is a self-standing command that can run QuNex commands 
#   against a Singularity or a Docker QuNex container. To run an QuNex command 
#   against a container the basic call is::
#
#       qunex_container <qunex command> [parameters]         --container="<a path to the Singularity image or a Docker container name>" [additional options]
#   
#   `qunex command` is any command supported by QuNex. `parameters` are any
#   parameters that should be passed to the qunex command. This part is the same
#   as running::
#
#       qunex <qunex command> [parameters]
#
#   from within a container or on a self-standing QuNex installation. For list 
#   of commands and 
#
# ------------------------------------
# ----------- HCP PIPELINES ----------
# ------------------------------------
# Code to run all HCP functions
# -- Set the name of the study
export STUDY_NAME="fMRI_fNIRS_rerun"
#export STUDY_NAME="HBN_BBRF_rerun"

# -- Set your working directory
export WORK_DIR="/gpfs/gibbs/pi/aslin/ss2569/Studies"

 
# -- Location of previously prepared data
export RAW_DATA="${WORK_DIR}/${STUDY_NAME}/sessions/inbox/MR"


# -- Batch parameters file         
# -- This file needs to be added after create_study is executed and after the study_name variable is used in QuNex to generate the folder structure using create_study 
export INPUT_BATCH_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_batch_rerun.txt"

# -- Mapping file  
# -- This required special attention to ensure that the correct T1w file is referenced from the sessions.txt 
# -- This file needs to be added after create_study is executed and after the study_name variable is used in QuNex to generate the folder structure using create_study
#export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_2D4F1A3FTASK_rerun.txt"

# -- Sessions to run
export SESSIONS="4F240048TASK, 2D4F1A3FTASK"


# -- You will run everything locally
export RUNTURNKEY_TYPE="local"

# -- List the processing steps (QuNex commands) you want to run
# -- The sequence below first prepares the data 
# -- and then executes the whole HCP minimal preprocessing pipeline
#export RUNTURNKEY_STEPS="create_study,map_raw_data,import_dicom,create_session_info,setup_hcp,create_batch,hcp_pre_freesurfer,hcp_freesurfer,hcp_post_freesurfer,hcp_fmri_volume,hcp_fmri_surface"
                     #"create_study map_raw_data import_dicom create_session_info setup_hcp create_batch export_hcp hcp_pre_freesurfer hcp_freesurfer hcp_post_freesurfer 
                     #run_qc_t1w run_qc_t2w run_qc_myelin hcp_fmri_volume hcp_fmri_surface run_qc_bold hcpd run_qc_dwi dwi_legacy run_qc_dwi_legacy dwi_eddy_qc run_qc_dwi_eddy 
                     #dwi_dtifit run_qc_dwi_dtifit dwi_bedpostx_gpu run_qc_dwi_process run_qc_dwi_bedpostx dwi_pre_tractography dwi_parcellate 
                     #dwi_seed_tractography_dense run_qc_custom map_hcp_data create_bold_brain_masks compute_bold_stats create_stats_report 
                     #extract_nuisance_signal preprocess_bold preprocess_conc general_plot_bold_timeseries bold_parcellation parcellate_bold 
                     #compute_bold_fc_seed compute_bold_fc_gbc run_qc_bold_fc 

#export RUNTURNKEY_STEPS="create_study"   # This is the first run_turnkey step that needs to be executed prior to continuing. After this step is done, the XNAT raw data needs to be populated and the mapping file and the batch file need to be prepared prior to continuing with map_raw_data

export RUNTURNKEY_STEPS="hcp_pre_freesurfer"
# This step can be executed after create_study has been run, data has been transferred from XNAT into the appropriate raw data location and the input batch and mapping files were staged. In  other words, map_raw_data cannot be executed if there is no data inside the study folder location. This step has to be completed manually as commented in lines 33 and 34 above.


# -- Note to self: This step can follow a run_turnkey command that uses create_study, either directly from the command line (see top of code) or through the contained via the scheduler flag. 
#   --sessions="${SESSIONS}" \  # A list of sessions to manually input and to run locally on the file, which will bypass the batch 
#   --sessionids="${SESSIONS}" \ # A list of sessions to select from the batch explicitly 
#   --sessionsfoldername="sessions" \ # flag not presentin run_turnkey because it is a generic qunex command that the entire suite reads irrespective of any one command
#   --container="${QUNEX_CONTAINER}" \ # flag not present in run_turnkey because it is a generic qunex command that the entire suite reads irrespective of any one command


qunex_container run_turnkey \
  --rawdatainput="${RAW_DATA}" \
  --paramfile="${INPUT_BATCH_FILE}" \
  --mappingfile="${INPUT_MAPPING_FILE}" \
  --workingdir="${WORK_DIR}" \
  --projectname="${STUDY_NAME}" \
  --path="${WORK_DIR}/${STUDY_NAME}" \
  --sessions="${SESSIONS}" \
  --sessionids="${SESSIONS}" \
  --sessionsfolder="sessions" \
  --turnkeytype="${RUNTURNKEY_TYPE}" \
  --container="${QUNEX_CONTAINER}" \
  --overwrite="yes" \
  --turnkeysteps="${RUNTURNKEY_STEPS}" \
  --parsessions="1" \
  --scheduler="SLURM,time=23:59:00,ntasks=1,cpus-per-task=1,mem-per-cpu=8000,partition=day"
  
  
# compute_bold_stats
#--bolds="langmath|checkerboard|rest|movieDM|movieTP"\
#--bolds="movieDM"\
  
# create_stats_report
#--bolds="langmath|checkerboard|rest|movieDM|movieTP"\

  
# ------------------------------------
# ----------- DATA QC ----------------
# ------------------------------------


# Doing QC on MRI data
# 
# -Go to the main QC folder. There you will find both BOLD and T1/T2 images.
# -For BOLD, search for png. you will find both GS maps and GS time series. They only differ in how the global signal is represented.  Either as a mena value or per frame. You want to the GS timeseries
# -The brain images represent global signal and SNR.
# -Here, the key is to look at the segmentation in order to spot any problems and then look at the GS and SNR.
# -For the T1 images, download the png files. Here, you are looking at the segmentation of pial and white matter surfaces. 
# -You also have    surface and then  inflate surfaces with FreeSurfer segmentation.
# -Here, you are looking for misalignments in the segments, or weird patterns in the surfaces.
# 
# -If you spot something that look strange, then go t workbench and look at the data more closely so that you have access to all the slides. There, you can provide pial and white matter surfaces with differen colors and see how they align with the segmentation. 
# -You can switch on and off pial and white matter, depending on what you are interested in. You can also choose only one view (parietal, axial coronal) and go through the slides (P, C, A). 
# -You can also look at the TNSR report. The TSNR report is project specific and you will need to compare across subjects to identify any issues.
# 
# -Global signal: Mean time course computed over all voxels within the brain. 
# -SNR: The SNR compares the level of a desired signal to the level of background noise. The determination of the SNR is image-based and can be conceptualized by comparing the mean signal of the MR image to the background noise of the image. 
# -Pial: surface representing the boundary between grey matter and cerebrospinal fluid. 

# SUMMARY OF QC STEPS:
# BOLD QC: Download png files of GS maps and GS time series and also the QC scenes. Visually assess segmentation and then look at GS and SNR.
# Note that you have to create the folders in the analysis folder where you want to store the data
# If you need to look at a given subject. Download the scenes from the following folder: sessions/CF4DF134TASK/hcp/CF4DF134TASK/qc
CASES="2D4F1A3FTASK 4F240048TASK CF4DF134TASK 0CD703D8MOV 2D4F1A3FMOV"
BOLDS="1 2 3 4 5"
StudyFolder="/home/ss2569/project/Studies/fMRI_fNIRS_rerun"
for CASE in ${CASES}; do for BOLD in ${BOLDS}; do cp ${StudyFolder}/sessions/QC/BOLD/${CASE}.BOLD.${BOLD}.QC.wb.scene.*.GStimeseries.QC.wb.png ${StudyFolder}/analysis/BOLD${BOLD}.QC; done; done
for CASE in ${CASES}; do for BOLD in ${BOLDS}; do cp ${StudyFolder}/sessions/QC/BOLD/${CASE}.BOLD.${BOLD}.QC.wb.scene.*.GSmap.QC.wb.png ${StudyFolder}/analysis/BOLD${BOLD}.QC; done; done

# Transfer data from cluster to local computer. This is done in your local computer directly.
tmux
scp -r ss2569@transfer-grace.hpc.yale.edu:/home/fas/aslin/ss2569/project/Studies/fMRI_fNIRS_rerun/analysis/BOLD1.QC/ .
scp -r ss2569@transfer-grace.hpc.yale.edu:/home/fas/aslin/ss2569/project/Studies/fMRI_fNIRS_rerun/analysis/BOLD2.QC/ .
scp -r ss2569@transfer-grace.hpc.yale.edu:/home/fas/aslin/ss2569/project/Studies/fMRI_fNIRS_rerun/analysis/BOLD3.QC/ .
scp -r ss2569@transfer-grace.hpc.yale.edu:/home/fas/aslin/ss2569/project/Studies/fMRI_fNIRS_rerun/analysis/BOLD4.QC/ .
scp -r ss2569@transfer-grace.hpc.yale.edu:/home/fas/aslin/ss2569/project/Studies/fMRI_fNIRS_rerun/analysis/BOLD5.QC/ .


# T1w QC:
CASES="2D4F1A3FTASK 4F240048TASK CF4DF134TASK 0CD703D8MOV 2D4F1A3FMOV"
StudyFolder="/home/ss2569/project/Studies/fMRI_fNIRS_rerun"
for CASE in ${CASES}; do  cp ${StudyFolder}/sessions/QC/T1w/${CASE}.T1w.QC.wb.scene.*.png ${StudyFolder}/analysis/T1w.QC; done
# Transfer data from cluster to local computer. This is done on your local computer directly
tmux
scp -r ss2569@transfer-grace.hpc.yale.edu:/home/fas/aslin/ss2569/project/Studies/fMRI_fNIRS_rerun/analysis/T1w.QC/ .

# T2w QC
CASES="2D4F1A3FTASK 4F240048TASK CF4DF134TASK 0CD703D8MOV 2D4F1A3FMOV"
StudyFolder="/home/ss2569/project/Studies/fMRI_fNIRS_rerun"
for CASE in ${CASES}; do  cp ${StudyFolder}/sessions/QC/T2w/${CASE}.T2w.QC.wb.scene.*.png ${StudyFolder}/analysis/T2w.QC; done
# Transfer data from cluster to local computer. This is done in your local computer directly. 
tmux
scp -r ss2569@transfer-grace.hpc.yale.edu:/home/fas/aslin/ss2569/project/Studies/fMRI_fNIRS_rerun/analysis/T2w.QC/ .


# Euler number
grep “euler # = v-e+f = 2g-2” done_hcp_freesurfer_NDAREM703YFD_2022-03-27_15.41.1648410078.log


# T1 and T2 QC: Download png files. Look at the segmentation of pial and white matter surfaces. In the surface and inflated maps, you are looking for misalignments in the segments or strange patterns in the surfaces.
# For T1 and T2, you can swith on an off pial and white matterr. You can also choose different views and go through the slices if you find something problematic in png files
# tSNR report: Gather all tSNR reports. tSNR is project specific and you will need to compare across subjects to identify issues.
  
# Print same file name across several folders:
ls -ltr */session.txt | grep "session_hcp.txt" >> test2.txt
ls -ltr */session_hcp.txt


#showing word count of files
ls -ltr */session.txt | wc
 
# use of grep command on local directory
ls -ltr | grep "MOV"

# Transfer content of several files into single file
cat */session.txt > sessionconc.txt


# Create mapping files
cat *MOV/session.txt > sessionconcMOV.txt
cat *TASK/session.txt > sessionconcTASK.txt

# I didn't end up using the code below since I did it manually
awk '/subject/||/ABCD_T1w_MPR_vNav/||/ABCD_fMRI_DistortionMap_PA/||/ABCD_fMRI_DistortionMap_AP/||/ABCD_fMRI_Rest/||/ABCD_fMRI_Despicable_Me/||/ABCD_fMRI_The_Present/||/ABCD_T2w_SPC_vNav/ {print}' sessionconcMOV.txt

subject
ABCD_T1w_MPR_vNav         
ABCD_fMRI_DistortionMap_PA 
ABCD_fMRI_DistortionMap_AP 
ABCD_fMRI_Rest            
ABCD_fMRI_Despicable_Me   
ABCD_fMRI_Rest            
ABCD_fMRI_The_Present     
ABCD_T2w_SPC_vNav         

awk '/subject/||/ABCD_T1w_MPR_vNav/||/ABCD_fMRI_DistortionMap_PA/||/ABCD_fMRI_DistortionMap_AP/||/ABCD_fMRI_Rest/||/ABCD_fMRI_LanguageMath/||/ABCD_fMRI_Checkerboard/||/ABCD_T2w_SPC_vNav/ {print}' sessionconcMTASK.txt

subject
ABCD_T1w_MPR_vNav         
ABCD_T1w_MPR_vNav         
ABCD_fMRI_DistortionMap_PA 
ABCD_fMRI_DistortionMap_AP 
ABCD_fMRI_Rest            
ABCD_fMRI_LanguageMath    
ABCD_fMRI_LanguageMath    
ABCD_fMRI_Rest            
ABCD_fMRI_Checkerboard    
ABCD_T2w_SPC_vNav         


# Print specific lines from a file
awk '/subject/ {print}' sessionconcMOV_formatted.txt

# Create multiple files with the same content and different names
#Sessions=('0CD703D8MOV' '2D4F1A3FMOV' '322873DBMOV' '4CC349CEMOV' '4F240048MOV' '6318F835MOV' '74A071C7MOV' '79D18573MOV' '7DCC3558MOV' '7E280E50MOV' '8FE71FB4MOV' '909B4DFCMOV' '911334BCMOV' 'A1D54FA7MOV' 'A5132BBBMOV' 'CF4DF134MOV' 'D42AAB7FMOV' 'E0AB0EE6MOV' 'fNIRS001MOV') # Items to copy
#MappingFile='fMRI_fNIRS_mapping_templateMOV.txt'  # Copy from this file

Sessions=('2D4F1A3FTASK' '322873DBTASK' '4CC349CETASK' '4F240048TASK' '6318F835TASK' '74A071C7TASK' '79D18573TASK' '7DCC3558TASK' '7E280E50TASK' '8FE71FB4TASK' '909B4DFCTASK' '911334BCTASK' '9ACD9827TASK' 'A5132BBBTASK' 'CF4DF134TASK' 'D42AAB7FTASK' 'E0AB0EE6TASK') # Items to copy
MappingFile='fMRI_fNIRS_mapping_templateTASK.txt'  # Copy from this file

for x in "${Sessions[@]}"; do 
  cp "$MappingFile" "fMRI_fNIRS_mapping_$x.txt"
done


# Creating fidl files for all subjects
Sessions=('2D4F1A3FTASK' '322873DBTASK' '4CC349CETASK' '6318F835TASK' '74A071C7TASK' '79D18573TASK' '7DCC3558TASK' '7E280E50TASK' '8FE71FB4TASK' '909B4DFCTASK' '911334BCTASK' '9ACD9827TASK' 'A5132BBBTASK' 'CF4DF134TASK' 'D42AAB7FTASK' 'E0AB0EE6TASK') # Items to copy
MappingFile='4F240048TASK_AR_check.fidl'  # Copy from this file

for x in "${Sessions[@]}"; do 
  cp "$MappingFile" "$x"_AR_check.fidl
done


# Creating conc files for all subjects
Sessions=('2D4F1A3FTASK' '322873DBTASK' '4CC349CETASK' '6318F835TASK' '74A071C7TASK' '79D18573TASK' '7DCC3558TASK' '7E280E50TASK' '8FE71FB4TASK' '909B4DFCTASK' '911334BCTASK' '9ACD9827TASK' 'A5132BBBTASK' 'CF4DF134TASK' 'D42AAB7FTASK' 'E0AB0EE6TASK') # Items to copy
MappingFile='4F240048TASK_checkerboard.conc'  # Copy from this file

for x in "${Sessions[@]}"; do 
  #cp "$MappingFile" "$x"_checkerboard.conc
  echo "number_of_files: 1" > "$x"_checkerboard.conc
  echo "file:/home/ss2569/project/Studies/fMRI_fNIRS/sessions/$x/images/functional/bold5_Atlas.dtseries.nii" >> "$x"_checkerboard.conc
done


# Transferring data from XNAT
tmux
ssh transfer
cd /home/ss2569/project/Studies/fMRI_fNIRS/sessions/inbox/MR

curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02471/scans/ALL/files\?format=zip --output 09D5A7DETASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02020/scans/ALL/files\?format=zip --output 0CD703D8MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02225/scans/ALL/files\?format=zip --output 0CD703D8TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02104/scans/ALL/files\?format=zip --output 2A780BC0TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01843/scans/ALL/files\?format=zip --output 2D4F1A3FMOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01974/scans/ALL/files\?format=zip --output 2D4F1A3FTASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01865/scans/ALL/files\?format=zip --output 322873DBMOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01866/scans/ALL/files\?format=zip --output 322873DBTASK.zip


curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02647/scans/ALL/files\?format=zip --output 3FE06F21MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02492/scans/ALL/files\?format=zip --output 3FE06F21TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02475/scans/ALL/files\?format=zip --output 464A8A6AMOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02367/scans/ALL/files\?format=zip --output 464A8A6ATASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01792/scans/ALL/files\?format=zip --output 4CC349CEMOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01602/scans/ALL/files\?format=zip --output 4CC349CETASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01584/scans/ALL/files\?format=zip --output 4F240048MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01791/scans/ALL/files\?format=zip --output 4F240048TASK.zip


curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02325/scans/ALL/files\?format=zip --output 517B0FF4MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02438/scans/ALL/files\?format=zip --output 517B0FF4TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02073/scans/ALL/files\?format=zip --output 6318F835MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02085/scans/ALL/files\?format=zip --output 6318F835TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02173/scans/ALL/files\?format=zip --output 66885593MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02126/scans/ALL/files\?format=zip --output 66885593TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02673/scans/ALL/files\?format=zip --output 66C84E7DMOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02788/scans/ALL/files\?format=zip --output 66C84E7DTASK.zip


curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02412/scans/ALL/files\?format=zip --output 69A93047MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02433/scans/ALL/files\?format=zip --output 69A93047TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01973/scans/ALL/files\?format=zip --output 74A071C7MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01934/scans/ALL/files\?format=zip --output 74A071C7TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02195/scans/ALL/files\?format=zip --output 77272AFAMOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02112/scans/ALL/files\?format=zip --output 77272AFATASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01772/scans/ALL/files\?format=zip --output 79D18573MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01604/scans/ALL/files\?format=zip --output 79D18573TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02332/scans/ALL/files\?format=zip --output 79E1C3DCMOV.zip


curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01805/scans/ALL/files\?format=zip --output 7DCC3558MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01610/scans/ALL/files\?format=zip --output 7DCC3558TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01752/scans/ALL/files\?format=zip --output 7E280E50MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01840/scans/ALL/files\?format=zip --output 7E280E50TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02336/scans/ALL/files\?format=zip --output 88452458MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02220/scans/ALL/files\?format=zip --output 88452458TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01873/scans/ALL/files\?format=zip --output 8FE71FB4MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01850/scans/ALL/files\?format=zip --output 8FE71FB4TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01832/scans/ALL/files\?format=zip --output 909B4DFCMOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01618/scans/ALL/files\?format=zip --output 909B4DFCTASK.zip


curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01835/scans/ALL/files\?format=zip --output 911334BCMOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01744/scans/ALL/files\?format=zip --output 911334BCTASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02387/scans/ALL/files\?format=zip --output 9343ED99MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02419/scans/ALL/files\?format=zip --output 9343ED99TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02170/scans/ALL/files\?format=zip --output 9ACD9827MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01797/scans/ALL/files\?format=zip --output 9ACD9827TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02286/scans/ALL/files\?format=zip --output 9C60314AMOV.zip


curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02522/scans/ALL/files\?format=zip --output 9C60314ATASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02874/scans/ALL/files\?format=zip --output 9F9FEE9DMOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02694/scans/ALL/files\?format=zip --output 9F9FEE9DTASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01763/scans/ALL/files\?format=zip --output A1D54FA7MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02004/scans/ALL/files\?format=zip --output A1D54FA7TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01830/scans/ALL/files\?format=zip --output A5132BBBMOV.zip


curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01783/scans/ALL/files\?format=zip --output A5132BBBTASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02879/scans/ALL/files\?format=zip --output A7320F89MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02828/scans/ALL/files\?format=zip --output A7320F89TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02836/scans/ALL/files\?format=zip --output B03B899FMOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02783/scans/ALL/files\?format=zip --output B03B899FTASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01588/scans/ALL/files\?format=zip --output CF4DF134MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01521/scans/ALL/files\?format=zip --output CF4DF134TASK.zip


curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02245/scans/ALL/files\?format=zip --output D17FA3E9MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02310/scans/ALL/files\?format=zip --output D17FA3E9TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02039/scans/ALL/files\?format=zip --output D42AAB7FMOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02050/scans/ALL/files\?format=zip --output D42AAB7FTASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02227/scans/ALL/files\?format=zip --output DB5C398BMOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02257/scans/ALL/files\?format=zip --output DB5C398BTASK.zip


curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02281/scans/ALL/files\?format=zip --output DC485224MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02199/scans/ALL/files\?format=zip --output DC485224TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01527/scans/ALL/files\?format=zip --output E0AB0EE6MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01546/scans/ALL/files\?format=zip --output E0AB0EE6TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02490/scans/ALL/files\?format=zip --output E894F81EMOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02372/scans/ALL/files\?format=zip --output E894F81ETASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01463/scans/ALL/files\?format=zip --output fNIRS001MOV.zip



# -- How to submit jobs with SCHEDULERs (remember that access to the container is already set up on bash profile on QuNex environment setup)

# -- Set the name of the study
export STUDY_NAME="fMRI_fNIRS_rerun"

# -- Set your working directory
export WORK_DIR="/home/ss2569/project/Studies"

# -- Location of previously prepared data
export RAW_DATA="${WORK_DIR}/${STUDY_NAME}/sessions/inbox/MR"

# -- Batch parameters file          
export INPUT_BATCH_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_batch_rerun.txt"

# -- Mapping file   
#export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/"

# -- Sessions to run
#export SESSIONS="4CC349CETASK,4F240048TASK,0CD703D8MOV,2D4F1A3FMOV,322873DBMOV,4CC349CEMOV,4F240048MOV,74A071C7MOV,6318F835MOV,79D18573MOV,7DCC3558MOV,7E280E50MOV,8FE71FB4MOV,909B4DFCMOV,911334BCMOV,A1D54FA7MOV,A5132BBBMOV,D42AAB7FMOV,CF4DF134MOV,E0AB0EE6MOV,fNIRS001MOV,2D4F1A3FTASK,322873DBTASK,74A071C7TASK,6318F835TASK,79D18573TASK,7DCC3558TASK,7E280E50TASK,909B4DFCTASK,8FE71FB4TASK,911334BCTASK,9ACD9827TASK,A5132BBBTASK,D42AAB7FTASK,CF4DF134TASK,E0AB0EE6TASK"
#export SESSIONS="0CD703D8MOV, 2D4F1A3FMOV, 2D4F1A3FTASK, 322873DBMOV, 322873DBTASK, 4CC349CEMOV, 4CC349CETASK, 4F240048MOV, 4F240048TASK, 6318F835MOV, 6318F835TASK, 74A071C7MOV, 74A071C7TASK, 79D18573MOV, 79D18573TASK, 7DCC3558MOV, 7DCC3558TASK, 7E280E50MOV, 7E280E50TASK, 8FE71FB4MOV, 8FE71FB4TASK, 909B4DFCMOV, 909B4DFCTASK, 911334BCMOV, 911334BCTASK, 9ACD9827TASK, A1D54FA7MOV, A5132BBBMOV, A5132BBBTASK, CF4DF134MOV, D42AAB7FMOV, D42AAB7FTASK, E0AB0EE6TASK, fNIRS001MOV"
export SESSIONS="4F240048TASK"


# -- You will run everything on the local file system as opposed to pulling data from a database (e.g. XNAT system)
export RUNTURNKEY_TYPE="local"
#export RUNTURNKEY_STEPS="create_study,map_raw_data,import_dicom,create_session_info,setup_hcp,create_batch,hcp_pre_freesurfer,hcp_freesurfer,hcp_post_freesurfer,hcp_fmri_volume,hcp_fmri_surface"
#export RUNTURNKEY_STEPS="run_qc_t1w,run_qc_t2w, run_qc_bold, map_hcp_data, create_bold_brain_masks compute_bold_stats create_stats_report preprocess_bold preprocess_conc"

export RUNTURNKEY_STEPS="compute_bold_stats"

qunex_container run_turnkey \
  --rawdatainput="${RAW_DATA}" \
  --batchfile="${INPUT_BATCH_FILE}" \
  --mappingfile="${INPUT_MAPPING_FILE}" \
  --workingdir="${WORK_DIR}" \
  --projectname="${STUDY_NAME}" \
  --path="${WORK_DIR}/${STUDY_NAME}" \
  --sessions="${SESSIONS}" \
  --sessionids="${SESSIONS}" \
  --sessionsfoldername="sessions" \
  --turnkeytype="${RUNTURNKEY_TYPE}" \
  --container="${QUNEX_CONTAINER}" \
  --turnkeysteps="${RUNTURNKEY_STEPS}" \
  --overwrite="yes" \
  --parsessions="1" \
  --scheduler="SLURM,time=23:59:00,ntasks=2,cpus-per-task=1,mem-per-cpu=12000,partition=day"
  
  
 

# --- create_conc session
#export SESSIONS="2D4F1A3FTASK, 322873DBTASK, 4CC349CETASK, 4F240048TASK, 6318F835TASK, 74A071C7TASK, 79D18573TASK, 7DCC3558TASK, 7E280E50TASK, 8FE71FB4TASK, 909B4DFCTASK, 911334BCTASK, 9ACD9827TASK, A5132BBBTASK, CF4DF134TASK, D42AAB7FTASK, E0AB0EE6TASK"

qunex create_conc sessionsfolder="/home/ss2569/project/Studies/fMRI_fNIRS/sessions" sessions="8FE71FB4TASK" \
       bolds="5" concname="_5" bold_tail="_Atlas.dtseries.nii"


# Kill all tmux sessions except for current one
tmux kill-server # kills all sessions
tmux kill-session -a # kills all sessions except current one (attached)
tmux kill-session -t 13 # kills a specific session



# --- Running PREPROCESS_CONC with qunex_container.
# No need for day node, just log into Grace and run the code. If you don't want to use the scheduler, just remove the scheduler
# function, the only difference is that you need to run sshcpuday and then run the code

# -- Check results in /home/ss2569/project/Studies/fMRI_fNIRS/sessions/4F240048TASK/images/functional
# -- Add to path
PATH=${HOME}/qunex:${PATH}

# -- Make executable
chmod a+x ${HOME}/qunex/qunex_container

# -- For Singularity define an absolute path to the image
export QUNEX_CONTAINER=${HOME}/software/Singularity/qunex_suite-0.90.10.sif

export SESSIONS="CF4DF134TASK, 4F240048TASK, 2D4F1A3FTASK"


  
qunex preprocess_conc \
  --batchfile="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun/processing/fMRI_fNIRS_batch_rerun.txt" \
  --sessionsfolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIR_rerun/sessions" \
  --sessions="${SESSIONS}"\
  --overwrite="yes" \
  --parsessions=10 \
  --bolds="checkerboard" \
  --event_file="AR_check" \
  --glm_name=-"_task_ch" \
  --bold_actions="s,r,c" \
  --bold_nuisance="e" \
  --mov_bad="none" \
  --event_string="checkerboard:boynton" \
  --glm_matrix="both" \
  --glm_residuals="save" \
  --nprocess="0" \
  --pignore="hipass=keep|regress=keep|lopass=keep"





#export SESSIONS="2D4F1A3FTASK 322873DBTASK 4CC349CETASK 4F240048TASK 6318F835TASK 74A071C7TASK 79D18573TASK 7DCC3558TASK 7E280E50TASK s8FE71FB4TASK 909B4DFCTASK 911334BCTASK 9ACD9827TASK A1D54FA7TASK A5132BBBTASK CF4DF134TASK D42AAB7FTASK E0AB0EE6TASK"

qunex_container  preprocess_conc \
  --sessions="/home/ss2569/project/Studies/fMRI_fNIRS/processing/fMRI_fNIRS_batch.txt" \
  --sessionsfolder="/home/ss2569/project/Studies/fMRI_fNIRS/sessions" \
  --overwrite="no" \
  --bolds="checkerboard" \
  --event_file="AR_check" \
  --glm_name="_task_ch" \
  --bold_actions="s,r,c" \
  --bold_nuisance="e" \
  --mov_bad="none" \
  --image_target="dtseries" \
  --event_string="checkerboard:boynton" \
  --glm_matrix="both" \
  --glm_residuals="save" \
  --nprocess="0" \
  --pignore="hipass=keep|regress=keep|lopass=keep" \
  --bold_prefix="AR_check" \
  --container="$QUNEX_CONTAINER" \
  --parsessions="1" \
  --sessionids="8FE71FB4TASK"\
  --scheduler="SLURM,time=23:59:00,ntasks=1,cpus-per-task=1,mem-per-cpu=8000,partition=day" 
  

# -----Move Bcoeff.dtseries to a single folder, download them and do qualitative QC

SESSIONS="2D4F1A3FTASK 322873DBTASK 4CC349CETASK 4F240048TASK 6318F835TASK 74A071C7TASK 79D18573TASK 7DCC3558TASK 7E280E50TASK 8FE71FB4TASK 909B4DFCTASK 911334BCTASK 9ACD9827TASK A5132BBBTASK CF4DF134TASK D42AAB7FTASK E0AB0EE6TASK"

# CF4DF134TASK needs to be analyzed again

SESSIONS="8FE71FB4TASK"

StudyFolder="/home/ss2569/project/Studies/fMRI_fNIRS"
for SESSION in ${SESSIONS}; do 
cp ${StudyFolder}/sessions/${SESSION}/images/functional/bold_Atlas_conc_AR_checkAR_check_s_res-e_task_ch_Bcoeff.dtseries.nii ${StudyFolder}/analysis/bold5_task/${SESSION}_bold5_task_Atlas_conc_AR_checkAR_check_s_res-e_task_ch_Bcoeff.dtseries.nii; 
done


# --- Running PALM
# Step 1: Create flist file
subject id:S001
    glm:/data/studies/Stroop/sessions/S001/images/bold_conc_Stroop_A_s_res-eA_Bcoeff.dtseries.nii  
    
# Extract glm volumes
# /home/ss2569/project/Studies/fMRI_fNIRS/sessions/inbox/
qunex general_extract_glm_volumes \
     --flist=check_glm.list\
     --effects="checkerboard" \
     --saveoption="by_session"

/home/ss2569/project/Studies/fMRI_fNIR/sessions/6318F835TASK/images/functional
  
  
qunex create_ws_palm_design \
    --factors='1,1' \
    --nsubjects=16 \
    --root=checkerboard
    
qunex create_ws_palm_design     --factors='1,2'     --nsubjects=16     --root=checkerboard


qunex run_palm \
    --image=check_glm.dtseries.nii \
    --design="name:checkerboard" \
    --args="n:10|T|T2DHEC:2:0.5:26|C:3.1|accel:tail" \
    --root=palm/checkerboard_anova

qunex_container \
  --container="${QUNEX_CONTAINER}" \
  --bash_pre='cd; echo Hello world > hello.txt' \
  --scheduler="SLURM, time=23:59:00, ntasks=1, nodes=1, mem-per-cpu=15000, partition=day, job-name=test"

qunex run_palm \
    --image="/home/ss2569/project/Studies/fMRI_fNIRS/analysis/check_glm.dtseries.nii" \
    --design="name:checkerboard" \
    --args="n:10|T|T2DHEC:2:0.5:26|C:3.1|accel:tail" \
    --root="/home/ss2569/project/Studies/fMRI_fNIRS/analysis/palm"
    
    
   
qunex run_palm \
    --image="/home/ss2569/project/Studies/fMRI_fNIRS/analysis/check_glm.dtseries.nii" \
    --design="name:checkerboard" \
    --args="n:1|accel:tail" \
    --overwrite="yes" \
    --root="/home/ss2569/project/Studies/fMRI_fNIRS/analysis/palm"
    
    
# -- Re-testing code


export RUNTURNKEY_STEPS="create_stats_report"

qunex_container run_turnkey \
  --rawdatainput="${RAW_DATA}" \
  --batchfile="${INPUT_BATCH_FILE}" \
  --mappingfile="${INPUT_MAPPING_FILE}" \
  --workingdir="${WORK_DIR}" \
  --projectname="${STUDY_NAME}" \
  --path="${WORK_DIR}/${STUDY_NAME}" \
  --sessions="${SESSIONS}" \
  --sessionids="${SESSIONS}" \
  --sessionsfoldername="sessions" \
  --turnkeytype="${RUNTURNKEY_TYPE}" \
  --container="${QUNEX_CONTAINER}" \
  --turnkeysteps="${RUNTURNKEY_STEPS}" \
  --overwrite="no" \
  --parsessions="1" \
  --scheduler="SLURM,time=23:59:00,ntasks=2,cpus-per-task=1,mem-per-cpu=12000,partition=day"
  

