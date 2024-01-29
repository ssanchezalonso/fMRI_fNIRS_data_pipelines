# --------------------------------------------
# -------- MISCELLANEOUS COMMANDS ------------
# --------------------------------------------

# Copy files from one location to another wtihin the cluster
cp t1/. t2/
cp /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun/sessions/specs/fMRI_fNIRS_mapping_4F240048TASK_rerun.txt .

# Load Python (this has been added to bash profile)
module load Python/3.7.0-foss-2018b

# Create_conc session
#export SESSIONS="2D4F1A3FTASK, 322873DBTASK, 4CC349CETASK, 4F240048TASK, 6318F835TASK, 74A071C7TASK, 79D18573TASK, 7DCC3558TASK, 7E280E50TASK, 8FE71FB4TASK, 909B4DFCTASK, 911334BCTASK, 9ACD9827TASK, A5132BBBTASK, CF4DF134TASK, D42AAB7FTASK, E0AB0EE6TASK"
qunex create_conc sessionsfolder="/home/ss2569/project/Studies/fMRI_fNIRS/sessions" sessions="8FE71FB4TASK" \
       bolds="5" concname="_5" bold_tail="_Atlas.dtseries.nii"

# to find out more about qunex commands. Log into qrun and then type
qunext <command name>

# Remember there are two ways of running QuNex (off the singularity shell or using the singularity container (i.e., via the qnex function, which will call the singularity command, this is specified in the bash profile))
qunex <command> <parameters> # this is a comamand that is used inside the container
qunex_container <command> <parameters> # this is a command that can be used off the singularity shell or container. To be used, you will need to provide the location of the container you want to run the command agains.
# Remember that qunex_container is an independent, self contained python 3 compatible command that enables running commands agains the Singularity QuNex Container

# --------------------------------------------
# --------------- QuNex Setup ----------------
# --------------------------------------------
# -- Steps to set up QuNex environment the first time you use it
# -- Remember that there are two pieces that you need to install first of all: qunex_container and singularity
# -- Go to your HOME FOLDER
cd $HOME

# -- Create the qunex subfolder
mkdir qunex

# -- Go into the newly created folder
cd qunex

# -- Login into the Docker repository for QuNex. Where you replace <username> with your username. You can get it, or change it at https://gitlab.qunex.yale.edu/-/profile/ account. 
docker login gitlab.qunex.yale.edu:5002 -u sara.sanchez.alonso@yale.edu


# Step 1: Create Study
# This is how you would manually create a new study off the singularity shell (not to be confused with the singularity container that can be scheduled through the scheduler flag)

export STUDY_NAME="fMRI_fNIRS_rerun2" 
export WORK_DIR="${HOME}/project/Studies"
cd $WORK_DIR
ls
qunex create_study $STUDY_NAME

# Step 2: Transfer data from XNAT
tmux
ssh transfer
cd /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun2/sessions/inbox/MR

curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01791/scans/ALL/files\?format=zip --output 4F240048TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01791/scans/ALL/files\?format=zip --output 7DCC3558TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01791/scans/ALL/files\?format=zip --output 9C60314ATASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01791/scans/ALL/files\?format=zip --output D42AAB7FTASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01791/scans/ALL/files\?format=zip --output 322873DBTASK.zip

# Step 3: Create mapping files and batch files
# For this project, mapping files for each session are needed. They are being moved from another location.
export SESSIONS="7DCC3558TASK, 9C60314ATASK, D42AAB7FTASK, 322873DBTASK"

cp /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS/sessions/specs/fMRI_fNIRS_mapping_7DCC3558TASK.txt .
cp /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS/sessions/specs/fMRI_fNIRS_mapping_9C60314ATASK.txt .
cp /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS/sessions/specs/fMRI_fNIRS_mapping_D42AAB7FTASK.txt .
cp /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS/sessions/specs/fMRI_fNIRS_mapping_322873DBTASK.txt .



# --------------------------------------------
# ------------- List of QUNEX Functions ------
# --------------------------------------------
# List of functions to be run with QuNex
create_study  # Setup study and create folder structure. It should be done only once at the start of the study

# IMPORTANT: Data onboarding will vary depending on wheather you are onboarding Dicom data or bids data (check QuNex wiki)
# These two steps are needed if you are onboarding DICOM data and converting it to NIFTI
map_raw_data  #  This function creates a subject folders under sessions and  transfers zip dicoms located in the MR folder into an inbox folder. IMPORTANT: You need to run this function to create the proper folder structure for subsequent functions.
import_dicom  # Onboard DICOM data. It may take up to one hour
# The command below will need to be used for importing BIDS data. 
qunex import_bids \
  --sessionsfolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun2/sessions/" \
  --inbox="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun2/sessions/inbox/MR/" \
  --action='move' \
  --archive='leave' \
  --overwrite=yes


create_session_info  # Run using a for loop and make sure mapping files in spec are correct using the session.txt file as a reference. Prepare data for HCP pipelines. This function requires a mapping file. 
# Before running this function, check that the mapping file is correct by confirming with he sessions.txt file inside each session's folder
# Check that naming of files have been mapped correctly in sessions_hcp.txt file. Note: THIS STEP IS CRUCIAL FOR THE CORRECT NAMING OF THE BOLDS!!!
setup_hcp  # Can be run from singularity shell (see below).Prepare data for HCP pipelines
create_batch  # Can be run from singularity shell (see below). Prepare data for HCP pipelines. It needs batch file in specs. Note that if there is a batch file alreaady created with a given session, the new session information will not be added (i.e., it does not overwrite the batch file)
# IMPORTANT!! Make sure overwrite is set to 'no'
# Note:     Note that if If a batch file already exists then parameter file will not
#       be added to the header of the batch unless --overwrite is set to "yes".
#       If --overwrite is set to "append", then the parameters will not be
#       changed, however, any sessions that are not yet present in the batch
#       file will be appended at the end of the batch file.
#
#       The command will also look for a parameter file. If it exists, it will
#       prepend its content at the beginning of the batch.txt file. If no
#       paramfile is specified and the default template does not exist, the
#       command will print a warning and create an empty template
#       (sessions/spec/batch.txt) with all the available parameters. Do note
#       that this file will need to be edited with correct parameter values for
#       your study.

hcp_pre_freesurfer  # HCP preprocessing, it takes about 2-3 hrs per subject
hcp_freesurfer # HCP preprocessing, takes about 24 hrs. use hcpweek if you are analyzing a large dataset
hcp_post_freesurfer  # HCP preprocessing. Make sure you have the correct hcp_avgrdcmethod` argument. See below.
hcp_fmri_volume  # HCP preprocessing
hcp_fmri_surface  # HCP preprocessing
run_qc_t1w # Qualitative QC of T1
run_qc_t2w  # Qualitative QC of T2
run_qc_bold  # Qualitative QC of BOLD runs
map_hcp_data # maps the results of HCP preprocessing (in MNINonLinear) to the `<sessionsfolder>/<session id>/images<img_suffix>` folder structure.
create_bold_brain_masks #  Quantitative QC
compute_bold_stats  # Quantitative QC
create_stats_report #  Quantitative QC
extract_nuisance_signal #  Quantitative QC
'----> Perform visual QC of structural and functional images before proceeding'
'----> Generate event (fidl) and summary (conc) files before proceeding. They are stored in sessions/inbox. These files are created manually. Check code.'
'----> conc files should contain a list of BOLD image files that are to be included in the analysis in the order in which tehy are to be concatenated'
'----> fidl files start with the information on TR with which the BOLD images were acquitred and the list of events that are to be modeled. Following eent duration, one
can also specify teh value of additional behavioral (or other) coregressors. Note that it is essential that the sequence of BOLD image fiels in .conc files matches the timing information
in .fild files. Specifically,t he timing information in .fidl files is given as if task BOLD images would represent a single uninterrupted scan'
# preprocess_bold #  preprocess_bold can be used when task spanned only a single BOLD image. More commonly though, tasks spans a series of BOLD images specified in a .conc file in which case preprocess_conc should be used
preprocess_conc # Performs spatial smoothing, temporal filtering, removal of nuisance signals and complex modeling of events.
parcellate_bold # only needed if parcellating the data
# Note: you only need to use preprocess_bold or preprocess_con, not both. They perform the same steps (see below)
'----> Generate list files before proceeding. This file has to be created manually.'
general_extract_glm_volumes  # Extract whole-brain GLM estimates of the effects of interest, organizes and saves them in the desired manner.
run_palm  # Perform group level CIFTI or volume-based analyses via PALM
mask_map, join_maps # Threshold,  combine and prepare maps for visualization
general_find_peaks  # Identify cluster peaks and get their information


qunex setup_hcp --sourcefolder="<define>" --sourcefile="session_hcp.txt" --existing="add" --hcp_filename="userdefined"
 

# -- Commands run from the singularity shell
qunex create_session_info \
    --sessions="NDARAA306NT2,NDARAC462DZH" \
    --sessionsfolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/HBN_BBRF_rerun/sessions/" \
    --mapping="/gpfs/gibbs/pi/aslin/ss2569/Studies/HBN_BBRF_rerun/sessions/specs/HBN_BBRF_mapping1.txt" \
    --overwrite=yes
    
qunex setup_hcp \
             --sourcefolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/HBN_BBRF_rerun/sessions/NDARAA306NT2/" \
             --sourcefile=session.txt \
             --check=no
             
qunex create_batch \
      --sourcefiles="session.txt" \
      --sessions="7DCC3558TASK, 9C60314ATASK, D42AAB7FTASK, 322873DBTASK" \
   	  --sessionsfolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun2/sessions/" 


# Note on preprocess_bold and preprocess_con

# These two commands perform the actual processing of the data, that can include spatial smoothing, 
# temporal high and/or low pass filtering, and nuisance signal regression in any desired sequence and combination.
# The results are preprocessed residual after removal of undesired signal (this is then used as the input for functional
# connectivity analyses) and GLM beta estimates, which can be used in task activation analyses or for any other purposes.
# Both commands perform the same steps. In the case of resting state data, where each BOLD image is preprocessed independently, 
# preprocess_bold is used. In the case when multiple BOLD images are to be considered as a joint signal 
# (as is the case in task designs that span multiple BOLD images) preprocess_conc is used. Note that in the case of
# preprocessing of task data, when task signal is to be removed, .fidl files need to be generated and provided. 
# See the next section on Activation analysis for additional information.
   	  
# Note on hcp_pre_freesurfer
# 
# Depending on the type of distortion correction method specified by the
# `--hcp_avgrdcmethod` argument (see below), it will also expect the
# presence of the following files:
# 
# **TOPUP**::
# 
#     SpinEchoFieldMap[N]∗/∗_<hcp_sephasepos>_∗
#     SpinEchoFieldMap[N]∗/∗_<hcp_sephaseneg>_∗
# 
# **SiemensFieldMap**::
# 
#     FieldMap/<session id>_FieldMap_Magnitude.nii.gz
#     FieldMap/<session id>_FieldMap_Phase.nii.gz
# 
# **GeneralElectricFieldMap**::
# 
#     FieldMap/<session id>_FieldMap_GE.nii.gz
# 
# **PhilipsFieldMap**::
# 
#     FieldMap/<session id>_FieldMap_Magnitude.nii.gz
#     FieldMap/<session id>_FieldMap_Phase.nii.gz
# 


# -- MAPPING FILE: Note that the mapping files will have to be created for each subject individually if they name of the runs in XNAT is not the same across participants. Be very careful when entering the input mapping file to make sure you are using the correct mapping file. the command create_session_info will use the information in the file session.txt and from there the mapping file will be created for each subject. The session txt file is created when running the import_dicom function 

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

# --------------------------------------------
# --------- 1. FOLDER STRUCTURE SETUP --------
# --------------------------------------------
# You can run map_raw_data, import_dicom, and create_study_session with this for loop. Before running this function, check that the mapping file is correct by confirming with he sessions.txt file inside each session's folder
# Note that you need to have a batch file in the specs folder that specifies the parameters that will be used for data processing. 
CASES="7DCC3558TASK 9C60314ATASK D42AAB7FTASK 322873DBTASK"
for CASE in ${CASES}; do
# -- Set the name of the study
export STUDY_NAME="fMRI_fNIRS_rerun2" 


# -- Set your working directory
export WORK_DIR="/gpfs/gibbs/pi/aslin/ss2569/Studies"
 
 
# -- Location of previously prepared data
export RAW_DATA="${WORK_DIR}/${STUDY_NAME}/sessions/inbox/MR"


# -- Batch parameters file         
# -- This file needs to be added after create_study is executed and after the study_name variable is used in QuNex to generate the folder structure using create_study 
#export INPUT_BATCH_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/HBN_BBRF_batch1.txt"
export INPUT_BATCH_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_batch_rerun.txt"


# -- Mapping file  
# -- This required special attention to ensure that the correct T1w file is referenced from the sessions.txt 
# -- This file needs to be added after create_study is executed and after the study_name variable is used in QuNex to generate the folder structure using create_study
#export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/HBN_BBRF_mapping1.txt"
export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_"$CASE".txt"


# -- Sessions to run
export SESSIONS=$CASE
# Sessions to run first for fMRI-fNIRS paper
# 4F240048TASK, 7DCC3558TASK, 9C60314ATASK, D42AAB7FTASK, 322873DBTASK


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

#export RUNTURNKEY_STEPS="create_session_info,setup_hcp,create_batch" # This step can be executed after create_study has been run, data has been transferred from XNAT into the appropriate raw data location and the input batch and mapping files were staged. In  other words, map_raw_data cannot be executed if there is no data inside the study folder location. This step has to be completed manually as commented in lines 33 and 34 above.
export RUNTURNKEY_STEPS="create_session_info" # This step can be executed after create_study has been run, data has been transferred from XNAT into the appropriate raw data location and the input batch and mapping files were staged. In  other words, map_raw_data cannot be executed if there is no data inside the study folder location. This step has to be completed manually as commented in lines 33 and 34 above.

#echo $INPUT_MAPPING_FILE
#echo $SESSIONS

# -- Note to self: This step can follow a run_turnkey command that uses create_study, either directly from the command line (see top of code) or through the container via the scheduler flag. 
#   --sessions="${SESSIONS}" \  # A list of sessions to manually input and to run locally on the file, which will bypass the batch 
#   --sessionids="${SESSIONS}" \ # A list of sessions to select from the batch explicitly 
#   --sessionsfoldername="sessions" \ # flag not presentin run_turnkey because it is a generic qunex command that the entire suite reads irrespective of any one command
#   --container="${QUNEX_CONTAINER}" \ # flag not present in run_turnkey because it is a generic qunex command that the entire suite reads irrespective of any one command
# You can run parcellate_bold with this code as well 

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
  --scheduler="SLURM,time=23:59:00,ntasks=1,cpus-per-task=1,mem-per-cpu=8000,partition=day"; done
  
  
  

# -------------------------------------
# ----------- 2. HCP PIPELINES --------
# -------------------------------------
# Code to run all HCP functions
# -- Set the name of the study
export STUDY_NAME="fMRI_fNIRS_rerun2"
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
export SESSIONS="7DCC3558TASK, 9C60314ATASK, D42AAB7FTASK, 322873DBTASK"


# -- You will run everything locally
export RUNTURNKEY_TYPE="local"

# -- List the processing steps (QuNex commands) you want to run
# -- The sequence below first prepares the data 
# -- and then executes the whole HCP minimal preprocessing pipeline
#export RUNTURNKEY_STEPS="create_study,map_raw_data,import_dicom,create_session_info,setup_hcp,create_batch,hcp_pre_freesurfer,hcp_freesurfer,hcp_post_freesurfer,hcp_fmri_volume,hcp_fmri_surface"
                     #"create_study map_raw_data import_dicom create_session_info setup_hcp create_batch export_hcp hcp_pre_freesurfer hcp_freesurfer hcp_post_freesurfer 
                     #run_qc_t1w run_qc_t2w run_qc_myelin hcp_fmri_volume hcp_fmri_surface run_qc_bold  run_qc_dwi dwi_legacy run_qc_dwi_legacy dwi_eddy_qc run_qc_dwi_eddy 
                     #dwi_dtifit run_qc_dwi_dtifit dwi_bedpostx_gpu run_qc_dwi_process run_qc_dwi_bedpostx dwi_pre_tractography dwi_parcellate 
                     #dwi_seed_tractography_dense run_qc_custom map_hcp_data create_bold_brain_masks compute_bold_stats create_stats_report 
                     #extract_nuisance_signal preprocess_bold preprocess_conc general_plot_bold_timeseries bold_parcellation parcellate_bold 
                     #compute_bold_fc_seed compute_bold_fc_gbc run_qc_bold_fc 

#export RUNTURNKEY_STEPS="create_study"   # This is the first run_turnkey step that needs to be executed prior to continuing. After this step is done, the XNAT raw data needs to be populated and the mapping file and the batch file need to be prepared prior to continuing with map_raw_data

export RUNTURNKEY_STEPS="extract_nuisance_signal"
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
  
  

  
# ------------------------------------
# ----------- 3. DATA QC -------------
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



# -----------------------------------------------------
# ----------- 4. TASK ACTIVATION ANALYSES -------------
# -----------------------------------------------------

# -- Check results in /home/ss2569/project/Studies/fMRI_fNIRS/sessions/4F240048TASK/images/functional
# -- Make sure fidl and conc files are ready. They should be stored in <study>/sessions/inbox/events

# -- Add to path. The following lines add the qunex_container (a self-contained python3 compatible command) to the PATH variable. The PATH is an environment variable that stores
# the directories path containing the executable files

# PATH=/gpfs/gibbs/pi/aslin/ss2569/software/qunex/qunex:${PATH}
# 
# # -- Make executable
# chmod a+x /gpfs/gibbs/pi/aslin/ss2569/software/qunex/qunex_container
# 
# # -- For Singularity define an absolute path to the image
# export QUNEX_CONTAINER=/gpfs/gibbs/pi/aslin/ss2569/software/Singularity/qunex_suite-0.94.9.sif

#export SESSIONS="2D4F1A3FTASK 322873DBTASK 4CC349CETASK 4F240048TASK 6318F835TASK 74A071C7TASK 79D18573TASK 7DCC3558TASK 7E280E50TASK s8FE71FB4TASK 909B4DFCTASK 911334BCTASK 9ACD9827TASK A1D54FA7TASK A5132BBBTASK CF4DF134TASK D42AAB7FTASK E0AB0EE6TASK"
export SESSIONS="7DCC3558TASK"


  
qunex preprocess_conc \
  --batchfile="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun2/processing/fMRI_fNIRS_batch_rerun.txt" \
  --sessionsfolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun2/sessions" \
  --sessions="7DCC3558TASK"\
  --overwrite="no" \
  --parsessions=10 \
  --bolds="checkerboard" \
  --event_file="AR_check" \
  --glm_name=-"_task_ch" \
  --bold_actions="s,r,c" \
  --bold_nuisance="e" \
  --mov_bad="none" \
  --event_string="checkerboard:boynton|rest:boynton" \
  --glm_matrix="both" \
  --glm_residuals="save" \
  --nprocess="0" \
  --pignore="hipass=keep|regress=keep|lopass=keep"
  
# -- older code

# qunex_container  preprocess_conc \
#   --paramfile="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun2/processing/fMRI_fNIRS_batch_rerun.txt" \
#   --sessionsfolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun2/sessions" \
#   --overwrite="yes" \
#   --bolds="checkerboard" \
#   --event_file="AR_check" \
#   --glm_name="_task_ch" \
#   --bold_actions="s,r,c" \
#   --bold_nuisance="e" \
#   --mov_bad="none" \
#   --image_target="dtseries" \
#   --event_string="checkerboard:boynton|rest:boynton" \
#   --glm_matrix="both" \
#   --glm_residuals="save" \
#   --nprocess="0" \
#   --pignore="hipass=keep|regress=keep|lopass=keep" \
#   --bold_prefix="AR_check" \
#   --container="$QUNEX_CONTAINER" \
#   --parsessions="1" \
#   --sessions="7DCC3558TASK"\
#   --scheduler="SLURM,time=23:59:00,ntasks=1,cpus-per-task=1,mem-per-cpu=8000,partition=day" 
#   
  
# qunex_container run_turnkey \
#   --rawdatainput="${RAW_DATA}" \
#   --paramfile="${INPUT_BATCH_FILE}" \
#   --mappingfile="${INPUT_MAPPING_FILE}" \
#   --workingdir="${WORK_DIR}" \
#   --projectname="${STUDY_NAME}" \
#   --path="${WORK_DIR}/${STUDY_NAME}" \
#   --sessions="${SESSIONS}" \
#   --sessionids="${SESSIONS}" \
#   --sessionsfolder="sessions" \
#   --turnkeytype="${RUNTURNKEY_TYPE}" \
#   --container="${QUNEX_CONTAINER}" \
#   --overwrite="yes" \
#   --turnkeysteps="${RUNTURNKEY_STEPS}" \
#   --parsessions="1" \
#   --scheduler="SLURM,time=23:59:00,ntasks=1,cpus-per-task=1,mem-per-cpu=8000,partition=day"
#   
  

# -----Move Bcoeff.dtseries to a single folder, download them and do qualitative QC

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
    
      