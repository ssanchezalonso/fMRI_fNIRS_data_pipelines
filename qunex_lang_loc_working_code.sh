# --------------------------------------------
# -------- MISCELLANEOUS COMMANDS ------------
# --------------------------------------------

# How to retrieve header of nii.gz file:
fslhd /home/ss2569/project/Studies/fMRI_fNIRS_rerun/sessions/2D4F1A3FTASK/hcp/2D4F1A3FTASK/MNINonLinear/Results/1/1.nii.gz
-You can  find the following information on data acquisition in the ni.gz file:
dim1           91 - Acquisition matrix
dim2           109 - Acquisition matrix
dim3           91 - number of slices per volume
dim4           400 - volumetric images per subject

You can find additional information in the json file:
    "RepetitionTime": 0.8 (x1000= 800)
    "SliceThickness": 2.4 (voxel size)
    "FlipAngle": 52
    "EchoTime": 0.03  (x1000=30)
Acquisition matrix * voxel size = field of view (e.g., 91*2.4=218.4)


# How to retrieve information from json file
touch /home/ss2569/project/Studies/fMRI_fNIRS_rerun/sessions/2D4F1A3FTASK/nii/101.json
cat /home/ss2569/project/Studies/fMRI_fNIRS_rerun/sessions/2D4F1A3FTASK/nii/101.json # bold 1
cat /home/ss2569/project/Studies/fMRI_fNIRS_rerun/sessions/2D4F1A3FTASK/nii/51.json # T1
cat /home/ss2569/project/Studies/fMRI_fNIRS_rerun/sessions/2D4F1A3FTASK/nii/231.json # T2
cat /home/ss2569/project/Studies/fMRI_fNIRS_rerun/sessions/2D4F1A3FTASK/nii/61.json # Spin echo field map


# What to change in batch files before starting a new study
# Pre Freesurfer parameters (dwell time information is found in json files for T1, T2 and spin echo field maps):
_hcp_t1samplespacing    : 0.0000082 # 8.2e-06 Dwell time, 8.2e-6 = 8.2 x 10-6 = 0.0000082, 8.2 x 0.000001 = 0.0000082
_hcp_t2samplespacing    : 0.0000081 # "DwellTime": 8.1e-06, ) 0.0000081
_hcp_seechospacing      : 0.000510012 # "EffectiveEchoSpacing" of Spin echo field map

# fMRI Volume parameters (dwell time obtained from functional bold run in json file):
_hcp_bold_echospacing   : 0.000510012 # 	"EffectiveEchoSpacing": 0.000510012 from json


# Futher BOLD analyses parameters:
_bolds              : all # check this
_TR                 : 0.8 # important  # Repetition Time in json file for functional run


# fmri sessions
p001 Anna (do not use)
p002 (Julia)
p003 (Anna)
p004 (Sara)

# --------------------------------------------
# ------------- List of QUNEX Functions ------
# --------------------------------------------
# List of functions to be run with QuNex
create_study  # Setup study and create folder structure. It should be done only once at the start of the study

# IMPORTANT: Data onboarding will vary depending on wheather you are onboarding Dicom data or bids data (check QuNex wiki)
# These two steps are needed if you are onboarding DICOM data and converting it to NIFTI
map_raw_data  #  This function creates a subject folders under sessions and  transfers zip dicoms located in the MR folder into an inbox folder. 
# IMPORTANT: You need to run this function to create the proper folder structure for subsequent functions.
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
in .fild files. Specifically,the timing information in .fidl files is given as if task BOLD images should represent a single uninterrupted scan'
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
# --------------- QuNex Setup ----------------
# --------------------------------------------
# -- Steps to set up QuNex environment the first time you use it
# Remember that there are two pieces that you need to install first of all: qunex_container and singularity
# Go to your HOME FOLDER
cd $HOME

#Create the qunex subfolder
mkdir qunex

# Go into the newly created folder
cd qunex

# Login into the Docker repository for QuNex. Where you replace <username> with your username. You can get it, or change it at https://gitlab.qunex.yale.edu/-/profile/ account. 
docker login gitlab.qunex.yale.edu:5002 -u sara.sanchez.alonso@yale.edu


# -- Step 1: Create Study
# This is how you would manually create a new study off the singularity shell (not to be confused with the singularity container that can be scheduled through the scheduler flag)

sshcpuday
qrun
export STUDY_NAME="wti_lang_localizer_child" 
export WORK_DIR="/gpfs/gibbs/pi/aslin/ss2569/Studies"
cd $WORK_DIR
ls
qunex create_study \
	--studyfolder=$WORK_DIR/$STUDY_NAME

# -- Step 2: Transfer data from XNAT
tmux
#ssh transfer
ssh transfer-grace.ycrc.yale.edu
cd /gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child/sessions/inbox/MR
# IMPORTANT!! Please make sure you have the correct Accession # from XNAT. You need the Accession # stored within MR Session. 

# Batch 1
curl -u ss2569:Yale2018. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E04425/scans/ALL/files\?format=zip --output p002.zip
curl -u ss2569:Yale2018. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E04434/scans/ALL/files\?format=zip --output p003.zip
curl -u ss2569:Yale2018. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E04442/scans/ALL/files\?format=zip --output p004.zip

# Batch 2 - child data
curl -u ss2569:Yale2018. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E04606/scans/ALL/files\?format=zip --output 9A5528EDMOV.zip
curl -u ss2569:Yale2018. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E04607/scans/ALL/files\?format=zip --output 07FDBFDFMOV.zip
curl -u ss2569:Yale2018. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E04639/scans/ALL/files\?format=zip --output A95D7792SES.zip



# -- Step 3: Create mapping files and batch files
# First run map_raw_data and import_dicom to generate a session.txt file for each subject. In order to run these functions, create a temporary mapping file
# with the sequence descriptions tags, but no sequence numbers.









# --------------------------------------------
# --------- 1. FOLDER STRUCTURE SETUP --------
# --------------------------------------------
# The batch and mapping files need to be referenced when running the functions below
# You can run map_raw_data, import_dicom, and create_session_info with this for loop. Before running create_session_info function, check that the mapping file is correct by confirming with he sessions.txt file inside each session's folder
# Note that you need to have a batch file in the specs folder that specifies the parameters that will be used for data processing. 
#CASES="p002"
CASES="9A5528EDMOV 07FDBFDFMOV A95D7792SES"


for CASE in ${CASES}; do
# -- Set the name of the study
export STUDY_NAME="wti_lang_localizer_child" 


# -- Set your working directory
export WORK_DIR="/gpfs/gibbs/pi/aslin/ss2569/Studies"
 
 
# -- Location of previously prepared data
export RAW_DATA="${WORK_DIR}/${STUDY_NAME}/sessions/inbox/MR"


# -- Batch parameters file         
# -- This file needs to be added after create_study is executed and after the study_name variable is used in QuNex to generate the folder structure using create_study 
#export INPUT_BATCH_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/HBN_BBRF_batch1.txt"
export INPUT_BATCH_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/lang_loc_batch.txt"


# -- Mapping file  
# -- This required special attention to ensure that the correct T1w file is referenced from the sessions.txt 
# -- This file needs to be added after create_study is executed and after the study_name variable is used in QuNex to generate the folder structure using create_study
export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/lang_loc_mapping_"$CASE".txt"
#export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/lang_loc_mapping.txt"

# -- Sessions to run
export SESSIONS=$CASE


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

#export RUNTURNKEY_STEPS="create_session_info,setup_hcp,create_batch" # This step can be executed after create_study has been run, data has been transferred from XNAT into the appropriate raw data location and the input batch and mapping files were staged. In  other words, map_raw_data cannot be executed if there is no data inside the study folder location. This step has to be completed manually as commented above.
export RUNTURNKEY_STEPS="create_batch" # This step can be executed after create_study has been run, data has been transferred from XNAT into the appropriate raw data location and the input batch and mapping files were staged. In  other words, map_raw_data cannot be executed if there is no data inside the study folder location. This step has to be completed manually.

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
  --overwrite="append" \
  --turnkeysteps="${RUNTURNKEY_STEPS}" \
  --parsessions="1" \
  --scheduler="SLURM,time=23:59:00,ntasks=1,cpus-per-task=1,mem-per-cpu=8000,partition=day"; done
  
  




# -------------------------------------
# ----------- 2. HCP PIPELINES --------
# -------------------------------------
# Code to run all HCP functions starting with pre-fressurfer
# -- Set the name of the study
export STUDY_NAME="wti_lang_localizer_child"
#export STUDY_NAME="HBN_BBRF_rerun"

# -- Set your working directory
export WORK_DIR="/gpfs/gibbs/pi/aslin/ss2569/Studies"

 
# -- Location of previously prepared data
export RAW_DATA="${WORK_DIR}/${STUDY_NAME}/sessions/inbox/MR"


# -- Batch parameters file         
# -- This file needs to be added after create_study is executed and after the study_name variable is used in QuNex to generate the folder structure using create_study 
export INPUT_BATCH_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/lang_loc_batch.txt"

# -- Mapping file  
# -- This required special attention to ensure that the correct T1w file is referenced from the sessions.txt 
# -- This file needs to be added after create_study is executed and after the study_name variable is used in QuNex to generate the folder structure using create_study
#export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_2D4F1A3FTASK_rerun.txt"

# -- Sessions to run
#export SESSIONS="p002"
export SESSIONS="9A5528EDMOV, 07FDBFDFMOV, A95D7792SES"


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


export RUNTURNKEY_STEPS="extract_nuisance_signal"
# This step can be executed after create_study has been run, data has been transferred from XNAT into the appropriate raw data location and the input batch and mapping files were staged. In  other words, map_raw_data cannot be executed if there is no data inside the study folder location. This step has to be completed manually as commented in lines 33 and 34 above.


# -- Note to self: This step can follow a run_turnkey command that uses create_study, either directly from the command line (see top of code) or through the contained via the scheduler flag. 
#   --sessions="${SESSIONS}" \  # A list of sessions to manually input and to run locally on the file, which will bypass the batch 
#   --sessionids="${SESSIONS}" \ # A list of sessions to select from the batch explicitly 
#   --sessionsfoldername="sessions" \ # flag not present in run_turnkey because it is a generic qunex command that the entire suite reads irrespective of any one command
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
  
  
# IMPORTANT!!! Remember to set overwrite to "append" when running "create_batch".
# This new batch file will be created under 'processing'.

# -- specific code for functions that require bold names: hcp_fmri_volume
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
  --bolds="AVloc|adultloc"\
  --overwrite="yes" \
  --turnkeysteps="${RUNTURNKEY_STEPS}" \
  --parsessions="1" \
  --scheduler="SLURM,time=23:59:00,ntasks=1,cpus-per-task=1,mem-per-cpu=8000,partition=day"

# --bolds="2"\
# --bolds="AVloc|adultloc"\

# compute_bold_stats
#--bolds="langmath|checkerboard|rest|movieDM|movieTP"\
#--bolds="movieDM"\


# ------------------------------------
# ----------- 3. DATA QC -------------
# ------------------------------------

#export SESSIONS="p002, p003, p004"
export SESSIONS="9A5528EDMOV, 07FDBFDFMOV, A95D7792SES"


qunex run_qc \
  --batchfile="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child/processing/lang_loc_batch.txt" \
  --sessions="${SESSIONS}" \
  --sessionsfolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child/sessions" \
  --modality='BOLD' \
  --boldsuffix='Atlas' \
  --overwrite="yes"
  
#   --modality='T2w' \
#   --modality='T1w' \
#   --modality='BOLD' \

# Doing QC on MRI data
# 
# -Go to the main QC folder. There you will find both BOLD and T1/T2 images.
# -For BOLD, search for png. you will find both GS maps and GS time series. They only differ in how the global signal is represented.  Either as a mean value or per frame. You want to look at the GS timeseries
# -The brain images represent global signal and SNR. The GS is the average of the voxel time-series within the brain. The signal measured at each voxel across the entire run is called a timeseries.
# -Here, the key is to look at the segmentation in order to spot any problems and then look at the GS and SNR.
# -You can also look at the TNSR report. The TSNR report is project specific and you will need to compare across subjects to identify any issues.
# tSNR report: Gather all tSNR reports. tSNR is project specific and you will need to compare across subjects to identify issues.


# -Global signal: Mean time course computed over all voxels within the brain. 
# -SNR: The SNR compares the level of a desired signal to the level of background noise. The determination of the SNR is image-based and can be conceptualized by comparing the mean signal of the MR image to the background noise of the image. 
# -Pial: surface representing the boundary between grey matter and cerebrospinal fluid. 

# -For the T1 images, download the png files. Here, you are looking at the segmentation of pial and white matter surfaces. 
# -You also have    surface and then  inflate surfaces with FreeSurfer segmentation.
# -Here, you are looking for misalignments in the segments, or weird patterns in the surfaces.
# T1 and T2 QC: Download png files. Look at the segmentation of pial and white matter surfaces. In the surface and inflated maps, you are looking for misalignments in the segments or strange patterns in the surfaces.
# For T1 and T2, you can swith on an off pial and white matterr. You can also choose different views and go through the slices if you find something problematic in png files
# -If you spot something that look strange, then go t workbench and look at the data more closely so that you have access to all the slides. There, you can provide pial and white matter surfaces with differen colors and see how they align with the segmentation. 
# -You can switch on and off pial and white matter, depending on what you are interested in. You can also choose only one view (parietal, axial coronal) and go through the slides (P, C, A). 


# SUMMARY OF QC STEPS:
# BOLD QC: Download png files of GS maps and GS time series and also the QC scenes. Visually assess segmentation and then look at GS and SNR.
# Note that you have to create the folders in the analysis folder where you want to store the data
# If you need to look at a given subject. Download the scenes from the following folder: sessions/CF4DF134TASK/hcp/CF4DF134TASK/qc

# CASES="p002 p003 p004"
# BOLDS="1 2 3 4"

CASES="9A5528EDMOV 07FDBFDFMOV A95D7792SES"
BOLDS="1"
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child"

# Copy QC
for CASE in ${CASES}; do for BOLD in ${BOLDS}; do cp ${StudyFolder}/sessions/QC/BOLD/${CASE}.BOLD.${BOLD}.QC.wb.scene.*.GStimeseries.QC.wb.png ${StudyFolder}/analysis/QC/BOLD${BOLD}_${CASE}_GStimeseries_QC.png; done; done
for CASE in ${CASES}; do for BOLD in ${BOLDS}; do cp ${StudyFolder}/sessions/QC/BOLD/${CASE}.BOLD.${BOLD}.QC.wb.scene.*.GSmap.QC.wb.png ${StudyFolder}/analysis/QC/BOLD${BOLD}_${CASE}_GSmap_QC.png; done; done

# Transfer data from cluster to local computer. This is done in your local computer directly.
tmux
scp -r ss2569@transfer-grace.hpc.yale.edu:/home/fas/aslin/ss2569/project/Studies/wti_lang_localizer_child/analysis/BOLD1.QC/ .
scp -r ss2569@transfer-grace.hpc.yale.edu:/home/fas/aslin/ss2569/project/Studies/wti_lang_localizer_child/analysis/BOLD2.QC/ .
scp -r ss2569@transfer-grace.hpc.yale.edu:/home/fas/aslin/ss2569/project/Studies/wti_lang_localizer_child/analysis/BOLD3.QC/ .
scp -r ss2569@transfer-grace.hpc.yale.edu:/home/fas/aslin/ss2569/project/Studies/wti_lang_localizer_child/analysis/BOLD4.QC/ .
scp -r ss2569@transfer-grace.hpc.yale.edu:/home/fas/aslin/ss2569/project/Studies/wti_lang_localizer_child/analysis/BOLD5.QC/ .


# TSNR report
CASES="9A5528EDMOV 07FDBFDFMOV A95D7792SES"
BOLDS="1"
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child"

for CASE in ${CASES}; do for BOLD in ${BOLDS}; do cp ${StudyFolder}/sessions/QC/BOLD/${CASE}_${BOLD}_TSNR_Report*.txt ${StudyFolder}/analysis/QC/; done; done

# Transfer data from cluster to local computer. This is done in your local computer directly. 
tmux
scp -r ss2569@transfer-grace.hpc.yale.edu:/home/fas/aslin/ss2569/project/Studies/fMRI_fNIRS_rerun/analysis/QC/T2w.QC/ .



# T1w QC:
CASES="9A5528EDMOV 07FDBFDFMOV A95D7792SES"
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child"
for CASE in ${CASES}; do  cp ${StudyFolder}/sessions/QC/T1w/${CASE}.T1w.QC.wb.scene.*.png ${StudyFolder}/analysis/QC/T1w_${CASE}_QC.png; done

# Transfer data from cluster to local computer. This is done on your local computer directly
tmux
scp -r ss2569@transfer-grace.hpc.yale.edu:/home/fas/aslin/ss2569/project/Studies/fMRI_fNIRS_rerun/analysis/QC/T1w.QC/ .


# T2w QC
CASES="p002 p003 p004"
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child"
for CASE in ${CASES}; do  cp ${StudyFolder}/sessions/QC/T2w/${CASE}.T2w.QC.wb.scene.*.png ${StudyFolder}/analysis/QC/T2w_${CASE}_QC.png; done
# Transfer data from cluster to local computer. This is done in your local computer directly. 
tmux
scp -r ss2569@transfer-grace.hpc.yale.edu:/home/fas/aslin/ss2569/project/Studies/fMRI_fNIRS_rerun/analysis/QC/T2w.QC/ .


# Euler number
grep “euler # = v-e+f = 2g-2” done_hcp_freesurfer_NDAREM703YFD_2022-03-27_15.41.1648410078.log



# ------------------------------------------------------------------
# ----------- 4. TASK ACTIVATION ANALYSES: CHLID AV LOCALIZER ------
# ------------------------------------------------------------------

# -- Preprocess conc performs spatial smoothing, temporal filtering, removal of nuisance signals and complex modeling of events
# preprocess_bold #  preprocess_bold can be used when task spanned only a single BOLD image. 
# More commonly though, tasks span a series of BOLD images specified in a .conc file in which case preprocess_conc should be used

# -- Make sure fidl and conc files are ready. They should be stored in <study>/sessions/inbox/events
# QuNex has the command create_conc that can be used in the generation of conc files
# Event timing "fidl" files are simple text files that specify the event sequence in a BOLD run. The same time should usually apply across subjects

# -- Create conc files
export SESSIONS="9A5528EDMOV ,07FDBFDFMOV, A95D7792SES"

qunex create_conc \
  --batchfile="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child/processing/lang_loc_batch.txt" \
  --sessionsfolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child/sessions" \
  --sessions="${SESSIONS}" \
  --concname="_child_AV_loc" \
  --concfolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child/sessions/inbox/events/" \
  --bolds="1"
  
  #   --bolds="1,2"


# -- The results are stored in each subject's individual folder, e.g.,: /home/ss2569/project/Studies/fMRI_fNIRS/sessions/4F240048TASK/images/functional
# The command produces the following outputs:
# 1. residual image (_res)  <root>_res-<regressors><glm name>.<ext>
# 2. GLM image (these are the beta coefficients): <bold name><bold tail>_conc_<event root>_res-<regressors><glm name>_Bcoeff.<ext>
# 3. text GLM regressor matrix: glm/<bold name><bold tail>_GLM-X_<event root>_res-<regressors><glm name>.txt
# 4. image of a regressor matrix: ``glm/<bold name><bold tail>_GLM-X_<event root>_res-<regressors><glm name>.png``
# Note that residual and GLM images are stored in <study folder>/sessions/sessionid/images/functional
# text files and images of a GLM regressor matrix can be found in <study folder>/sessions/sessionid/images/functional/glm

# -- Add to path. The following lines add the qunex_container (a self-contained python3 compatible command) to the PATH variable. 
# The PATH is an environment variable that stores the directories path containing the executable files
# PATH=/gpfs/gibbs/pi/aslin/ss2569/software/qunex/qunex:${PATH}

# -- Make executable
# chmod a+x /gpfs/gibbs/pi/aslin/ss2569/software/qunex/qunex_container
# 
# # -- For Singularity define an absolute path to the image
# export QUNEX_CONTAINER=/gpfs/gibbs/pi/aslin/ss2569/software/Singularity/qunex_suite-0.94.9.sif

# -- Remember that the code below has to be run within qunex using qrun

#export SESSIONS="4F240048TASK, 7E280E50TASK, 8FE71FB4TASK, 9ACD9827TASK, 9C60314ATASK, 74A071C7TASK, 79D18573TASK, 909B4DFCTASK, 322873DBTASK, CF4DF134TASK, D42AAB7FTASK, E0AB0EE6TASK"

#export SESSIONS="p002, p003, p004"
export SESSIONS="9A5528EDMOV ,07FDBFDFMOV, A95D7792SES"


# Assumed HRF modeling using the Boynton HRF with duration as specified in the fidl file
qunex preprocess_conc \
  --batchfile="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child/processing/lang_loc_batch.txt" \
  --sessionsfolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child/sessions" \
  --sessions="${SESSIONS}"\
  --overwrite="yes" \
  --parsessions=10 \
  --bolds="child_AV_loc" \
  --event_file="child_AV_loc" \
  --glm_name=-"UHRF" \
  --bold_actions="s,r,c" \
  --bold_nuisance="e" \
  --mov_bad="none" \
  --event_string="english:boynton|spanish:boynton" \
  --glm_matrix="both" \
  --glm_residuals="save" \
  --glm_results="all" \
  --nprocess="0" \
  --pignore="hipass=keep|regress=keep|lopass=keep"

# Assumed HRF modeling using the Boynton HRF with duration as specified in the fidl file
qunex preprocess_conc \
  --batchfile="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child/processing/lang_loc_batch.txt" \
  --sessionsfolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child/sessions" \
  --sessions="${SESSIONS}"\
  --overwrite="yes" \
  --parsessions=10 \
  --bolds="child_AV_loc" \
  --event_file="child_AV_loc" \
  --glm_name=-"UHRF" \
  --bold_actions="s,r,c" \
  --bold_nuisance="e" \
  --mov_bad="none" \
  --event_string="english:boynton|spanish:boynton" \
  --glm_matrix="both" \
  --glm_residuals="save" \
  --glm_results="all" \
  --nprocess="0" \
  --pignore="hipass=keep|regress=keep|lopass=keep"
  
#  --event_string="checkerboard:boynton" \ # Note that you do not model the rest, the rest is an implicit baseline
# -- bolds  refer to the conc name to process. That is, this is the name of the conc file
# -- event_file refers to the fidl name to process. that is, this is the name of the fild file stored in <study>/sessions/inbox/events
# -- bold_nuisance= "e" "e" refers to the regressot to be included in the GLM, in this case the events listed in the provided fidl files
# -- bold_actions: indicates the actions that will be executed, in this case: s - spatial smoothing, r - regression (nuisance and/or task) is estimated and regressed out, 
# -- pignore: it describes how to deal with bad frames


# Block modeling
qunex preprocess_conc \
  --batchfile="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/processing/fMRI_fNIRS_batch_rerun.txt" \
  --sessionsfolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/sessions" \
  --sessions="${SESSIONS}"\
  --overwrite="yes" \
  --parsessions=10 \
  --bolds="checkerboard" \
  --event_file="AR_check" \
  --glm_name=-"_task_ch_block" \
  --bold_actions="s,r,c" \
  --bold_nuisance="e" \
  --mov_bad="none" \
  --event_string="checkerboard::1:25" \
  --glm_matrix="both" \
  --glm_residuals="save" \
  --nprocess="0" \
  --pignore="hipass=keep|regress=keep|lopass=keep"
  
# Unassumed HRF modeling
qunex preprocess_conc \
  --batchfile="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/processing/fMRI_fNIRS_batch_rerun.txt" \
  --sessionsfolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/sessions" \
  --sessions="${SESSIONS}"\
  --overwrite="yes" \
  --parsessions=10 \
  --bolds="checkerboard" \
  --event_file="AR_check" \
  --glm_name=-"_task_ch_UHRF" \
  --bold_actions="s,r,c" \
  --bold_nuisance="e" \
  --mov_bad="none" \
  --event_string="checkerboard:u:25" \
  --glm_matrix="both" \
  --glm_residuals="save" \
  --nprocess="0" \
  --pignore="hipass=keep|regress=keep|lopass=keep"
  
  


# --- Move Bcoeff.dtseries to a single folder, download them and do qualitative QC

#export SESSIONS="p002 p003 p004"
export SESSIONS="9A5528EDMOV 07FDBFDFMOV A95D7792SES"
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child"

for SESSION in ${SESSIONS}; do 
cp ${StudyFolder}/sessions/${SESSION}/images/functional/bold_Atlas_conc_child_AV_loc_s_res-e-UHRF_Bcoeff.dtseries.nii ${StudyFolder}/analysis/bold1/${SESSION}_bold_Atlas_conc_child_AV_loc_s_res-e-UHRF_Bcoeff.dtseries.nii; 
done




# -- STEP 4. Run second-level analyses. 

# -- If you want a directed comparison between two conditions, then you are better off running a t-test. We do not have a support function for generating design matrices for dependent t-test. 
# The easiest way to run a dependent t-test is to compute the difference images (this would result in 9 images) and then run PALM on those. In this case no design matrix is needed.
# Perform a one-sample t-test on the contrast of each pair for each subject. This would mean taking the contrast (difference) between each pair of beta weights to get a single contrast image per pair, 
# and then doing a one-sample paired-t-test on those contrast estimates. 

# -- Create list files for each subject
export SESSIONS="9A5528EDMOV 07FDBFDFMOV A95D7792SES"
for SESSION in ${SESSIONS}; do 

qunex create_list  \
  --batchfile="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child/processing/lang_loc_batch.txt" \
  --sessionsfolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child/sessions" \
  --sessions="${SESSION}"\
  --overwrite="yes" \
  --bolds="child_AV_loc" \
  --check="warn" \
  --fidl="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child/sessions/inbox/events/${SESSION}_child_AV_loc.fidl" \
  --glm="bold_Atlas_conc_child_AV_loc_s_res-e-UHRF_Bcoeff.dtseries.nii" \
  --listfile="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child/processing/lists/${SESSION}_child_AV_loc.list"; 
done

  

# Extract subject-specific images for each of the effects. IMPORTANT!: Run this from the list folder
export SESSIONS="9A5528EDMOV 07FDBFDFMOV A95D7792SES"
for SESSION in ${SESSIONS}; do 

qunex general_extract_glm_volumes \
     --flist="${SESSION}_child_AV_loc.list"\
     --effects="english, spanish" \
     --outf="${SESSION}_effect" \
     --saveoption="effect_files"; 
done


# convert to nifti
export SESSIONS="9A5528EDMOV 07FDBFDFMOV A95D7792SES"
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child/processing/lists"
for SESSION in ${SESSIONS}; do wb_command -cifti-convert -to-nifti ${StudyFolder}/${SESSION}_effect_english.dtseries.nii ${StudyFolder}/${SESSION}_english_effect.nii; done

export SESSIONS="9A5528EDMOV 07FDBFDFMOV A95D7792SES"
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child/processing/lists"
for SESSION in ${SESSIONS}; do wb_command -cifti-convert -to-nifti ${StudyFolder}/${SESSION}_effect_spanish.dtseries.nii ${StudyFolder}/${SESSION}_spanish_effect.nii; done


# compute differences per subject for english - spanish
export SESSIONS="9A5528EDMOV 07FDBFDFMOV A95D7792SES"
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child/processing/lists"
for SESSION in ${SESSIONS}; do fslmaths ${SESSION}_english_effect -sub ${SESSION}_spanish_effect ${SESSION}_eng-span_effect_diff; done

# convert back to cifti
export SESSIONS="9A5528EDMOV 07FDBFDFMOV A95D7792SES"
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child/processing/lists"
for SESSION in ${SESSIONS}; do wb_command -cifti-convert -from-nifti ${SESSION}_eng-span_effect_diff.nii.gz A95D7792SES_effect_spanish.dtseries.nii ${SESSION}_eng-span_effect_diff.dtseries.nii; done

# concatenate difference images for input to PALM
wb_shortcuts -cifti-concatenate  eng-span-effect_diff.dtseries.nii 9A5528EDMOV_eng-span_effect_diff.dtseries.nii 07FDBFDFMOV_eng-span_effect_diff.dtseries.nii A95D7792SES_eng-span_effect_diff.dtseries.nii 



# compute differences per subject for spanish - english
export SESSIONS="9A5528EDMOV 07FDBFDFMOV A95D7792SES"
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child/processing/lists"
for SESSION in ${SESSIONS}; do fslmaths ${SESSION}_spanish_effect -sub ${SESSION}_english_effect ${SESSION}_span-eng_effect_diff; done

# convert back to cifti
export SESSIONS="9A5528EDMOV 07FDBFDFMOV A95D7792SES"
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child/processing/lists"
for SESSION in ${SESSIONS}; do wb_command -cifti-convert -from-nifti ${SESSION}_span-eng_effect_diff.nii.gz A95D7792SES_effect_spanish.dtseries.nii ${SESSION}_span-eng_effect_diff.dtseries.nii; done


# Second, run PALM on concantenated file (difference images)
# The --root flag will specify the name of the output files.
# Briefly, threshold- free cluster enhancement was applied (Smith and Nichols, 2009) and the data were randomly permuted 5,000 times to obtain a null distribution. All contrasts were corrected for family-wise error.

StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child/processing/lists"

qunex run_palm \
    --image="${StudyFolder}/eng-span-effect_diff.dtseries.nii" \
    --root="${StudyFolder}/eng-span_diff_ttest" \
    --overwrite="yes"





# -- ANALYSIS 2: Conduct a t-test (a t-test against zero is run across all the volumes in the image). No design files are needed.

qunex create_list \
  --sessionsfolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child/sessions" \
  --batchfile="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child/processing/lang_loc_batch.txt" \
  --bolds="1" \
  --listfile="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child/processing/lists/child_AV_loc.list" \
  --glm="bold_Atlas_conc_child_AV_loc_s_res-e-UHRF_Bcoeff.dtseries.nii"

 # --bolds="1,2" \

# Important! Make sure that you run the command from the folder that contains the .list file, that is <study>/processing/lists
qunex general_extract_glm_volumes \
     --flist=child_AV_loc.list\
     --effects="english, spanish" \
     --outf='effect-files' \
     --saveoption="effect_files"

# When only a t-test against zero is run across all the volumes in the image, no design files are needed, in all other cases some or all of the design files need to be prepared.
qunex run_palm \
    --image="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child/processing/lists/effect-files_english.dtseries.nii" \
    --root="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child/analysis/english_ttest" \
    --overwrite="yes"

qunex run_palm \
    --image="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child/processing/lists/effect-files_spanish.dtseries.nii" \
    --root="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer_child/analysis/spanish_ttest" \
    --overwrite="yes"
    
    
# -- STEP 5: Additional steps for thresholding maps and defining ROIs 
 
 # --- Setting thresholds and combining maps
export WORK_DIR="/gpfs/gibbs/pi/aslin/ss2569/Studies"
export STUDY_NAME="wti_lang_localizer_child"
export ANALYSIS="analysis"

 # set the threshold of significance to 0.05 adjusted over three separate brain segments
#pcrit=0.017
#pcrit=0.05
pcrit=0.2
# create a masked Z value image for language based on FWEP results
qunex mask_map \
    --image="${WORK_DIR}/${STUDY_NAME}/${ANALYSIS}/english_ttest_reg_ztstat_C1.dscalar.nii" \
    --masks="${WORK_DIR}/${STUDY_NAME}/${ANALYSIS}/english_ttest_reg_ztstat_uncp_C1.dscalar.nii" \
    --output="${WORK_DIR}/${STUDY_NAME}/${ANALYSIS}/english_ttest_reg_ztstat_uncp_${pcrit}.dscalar.nii" \
    --maxv="${pcrit}"



#-- Defining ROIs and extracting GLM estimates
# QuNex provides a set of commands that enable identification of ROI from activation images, and extracting relevant GLM values for specified ROIs. Further analysis can then be done using other statistical and visualization tools, such as R or others suitable for your specific research focus.

# --- Finding and assigning peaks in task-related fMRI analyses. 
# The input can be thresholded brain maps (set t argument to 0) or un-thresholded brain maps, where the t argument can be set to the desired threshold level. The t value then reflects the variables stored in the brain map (e.g., z-scores, p-values)
export WORK_DIR="/gpfs/gibbs/pi/aslin/ss2569/Studies"
export STUDY_NAME="wti_lang_localizer"
export ANALYSIS="analysis"

qunex general_find_peaks \
        --fin="${WORK_DIR}/${STUDY_NAME}/${ANALYSIS}/english_ttest_reg_ztstat_C1.dscalar.nii" \
        --fout="${WORK_DIR}/${STUDY_NAME}/${ANALYSIS}/english_ttest_reg_ztstat_C1_output_peaks_map.dscalar.nii" \
        --val="b"
        
qunex general_find_peaks \
        --fin="${WORK_DIR}/${STUDY_NAME}/${ANALYSIS}/english_ttest_reg_ztstat_C1.dscalar.nii" \
        --fout="${WORK_DIR}/${STUDY_NAME}/${ANALYSIS}/nglish_ttest_reg_ztstat_C1_output_peaks_map.dscalar.nii" \
    	--mins="[72 80]" \
   		--maxs="[300 350]" \
        --val="p" \
        --t=0 \
        --presmooth="fwhm:1" \
        --projection="type:midthickness" \
        --verbose=1




# ------------------------------------------------------------------
# ----------- 5. TASK ACTIVATION ANALYSES: CHLID AV LOCALIZER ------
# ------------------------------------------------------------------

# -- Preprocess conc performs spatial smoothing, temporal filtering, removal of nuisance signals and complex modeling of events
# preprocess_bold #  preprocess_bold can be used when task spanned only a single BOLD image. 
# More commonly though, tasks span a series of BOLD images specified in a .conc file in which case preprocess_conc should be used

# -- Make sure fidl and conc files are ready. They should be stored in <study>/sessions/inbox/events
# QuNex has the command create_conc that can be used in the generation of conc files
# Event timing "fidl" files are simple text files that specify the event sequence in a BOLD run. The same time should usually apply across subjects

# -- Create conc files
# The conc file will be stored in the events folder
export SESSIONS="p002, p003, p004"

qunex create_conc \
  --batchfile="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer/processing/lang_loc_batch.txt" \
  --sessionsfolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer/sessions" \
  --sessions="${SESSIONS}" \
  --concname="_adult_loc" \
  --concfolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer/sessions/inbox/events/" \
  --bolds="3,4"


# -- The results are stored in each subject's individual folder, e.g.,: /home/ss2569/project/Studies/fMRI_fNIRS/sessions/4F240048TASK/images/functional
# The command produces the following outputs:
# 1. residual image (_res)  <root>_res-<regressors><glm name>.<ext>
# 2. GLM image (these are the beta coefficients): <bold name><bold tail>_conc_<event root>_res-<regressors><glm name>_Bcoeff.<ext>
# 3. text GLM regressor matrix: glm/<bold name><bold tail>_GLM-X_<event root>_res-<regressors><glm name>.txt
# 4. image of a regressor matrix: ``glm/<bold name><bold tail>_GLM-X_<event root>_res-<regressors><glm name>.png``
# Note that residual and GLM images are stored in <study folder>/sessions/sessionid/images/functional
# text files and images of a GLM regressor matrix can be found in <study folder>/sessions/sessionid/images/functional/glm

# -- Add to path. The following lines add the qunex_container (a self-contained python3 compatible command) to the PATH variable. 
# The PATH is an environment variable that stores the directories path containing the executable files
# PATH=/gpfs/gibbs/pi/aslin/ss2569/software/qunex/qunex:${PATH}

# -- Make executable
# chmod a+x /gpfs/gibbs/pi/aslin/ss2569/software/qunex/qunex_container
# 
# # -- For Singularity define an absolute path to the image
# export QUNEX_CONTAINER=/gpfs/gibbs/pi/aslin/ss2569/software/Singularity/qunex_suite-0.94.9.sif

# -- Remember that the code below has to be run within qunex using qrun

#export SESSIONS="4F240048TASK, 7E280E50TASK, 8FE71FB4TASK, 9ACD9827TASK, 9C60314ATASK, 74A071C7TASK, 79D18573TASK, 909B4DFCTASK, 322873DBTASK, CF4DF134TASK, D42AAB7FTASK, E0AB0EE6TASK"

export SESSIONS="p002, p003, p004"


# Assumed HRF modeling using the Boynton HRF with duration as specified in the fidl file
qunex preprocess_conc \
  --batchfile="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer/processing/lang_loc_batch.txt" \
  --sessionsfolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer/sessions" \
  --sessions="${SESSIONS}"\
  --overwrite="yes" \
  --parsessions=10 \
  --bolds="adult_loc" \
  --event_file="adult_loc" \
  --glm_name=-"UHRF" \
  --bold_actions="s,r,c" \
  --bold_nuisance="e" \
  --mov_bad="none" \
  --event_string="intact:boynton|degraded:boynton" \
  --glm_matrix="both" \
  --glm_residuals="save" \
  --glm_results="all" \
  --nprocess="0" \
  --pignore="hipass=keep|regress=keep|lopass=keep"
  
#  --event_string="checkerboard:boynton" \ # Note that you do not model the rest, the rest is an implicit baseline
# -- bolds  refer to the conc name to process. That is, this is the name of the conc file
# -- event_file refers to the fidl name to process. that is, this is the name of the fild file stored in <study>/sessions/inbox/events
# -- bold_nuisance= "e" "e" refers to the regressot to be included in the GLM, in this case the events listed in the provided fidl files
# -- bold_actions: indicates the actions that will be executed, in this case: s - spatial smoothing, r - regression (nuisance and/or task) is estimated and regressed out, 
# -- pignore: it describes how to deal with bad frames

# -- STEP 4. Run second-level analyses. 

# -- If you want a directed comparison between two conditions, then you are better off running a t-test. We do not have a support function for generating design matrices for dependent t-test. The easiest way to run a dependent t-test is to compute the difference images (this would result in 9 images) and then run PALM on those. In this case no design matrix is needed.
# Perform a one-sample t-test on the contrast of each pair for each subject. This would mean taking the contrast (difference) between each pair of beta weights to get a single contrast image per pair, and then doing a one-sample paired-t-test on those contrast estimates. 

# -- Create fidl files for each subject. Check the name of the glm file in the subjects' image/functional folder
export SESSIONS="p002 p003 p004"
for SESSION in ${SESSIONS}; do 

qunex create_list  \
  --batchfile="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer/processing/lang_loc_batch.txt" \
  --sessionsfolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer/sessions" \
  --sessions="${SESSION}"\
  --overwrite="yes" \
  --bolds="adult_loc" \
  --check="warn" \
  --fidl="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer/sessions/inbox/events/${SESSION}_adult_loc.fidl" \
  --glm="bold_Atlas_conc_adult_loc_s_res-e-UHRF_Bcoeff.dtseries.nii" \
  --listfile="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer/processing/lists/${SESSION}_adult_loc.list"; 
done


# Extract subject-specific images for each of the effects. Run this from the list folder
export SESSIONS="p002 p003 p004"
for SESSION in ${SESSIONS}; do 

qunex general_extract_glm_volumes \
     --flist="${SESSION}_adult_loc.list"\
     --effects="intact, degraded" \
     --outf="${SESSION}_effect" \
     --saveoption="effect_files"; 
done



# convert to nifti
export SESSIONS="p002 p003 p004"
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer/processing/lists"
for SESSION in ${SESSIONS}; do wb_command -cifti-convert -to-nifti ${StudyFolder}/${SESSION}_effect_intact.dtseries.nii ${StudyFolder}/${SESSION}_intact-effect.nii; done

export SESSIONS="p002 p003 p004"
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer/processing/lists"
for SESSION in ${SESSIONS}; do wb_command -cifti-convert -to-nifti ${StudyFolder}/${SESSION}_effect_degraded.dtseries.nii ${StudyFolder}/${SESSION}_degraded-effect.nii; done


# compute differences per subject for intact - degraded
export SESSIONS="p002 p003 p004"
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer/processing/lists"
for SESSION in ${SESSIONS}; do fslmaths ${SESSION}_intact-effect -sub ${SESSION}_degraded-effect ${SESSION}_int-deg-effect_diff; done

# convert back to cifti
export SESSIONS="p002 p003 p004"
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer/processing/lists"
for SESSION in ${SESSIONS}; do wb_command -cifti-convert -from-nifti ${SESSION}_int-deg-effect_diff.nii.gz p004_effect_degraded.dtseries.nii ${SESSION}_int-deg-effect_diff.dtseries.nii; done

# concatenate difference images for input to PALM
wb_shortcuts -cifti-concatenate  int-deg-effect_diff.dtseries.nii p002_int-deg-effect_diff.dtseries.nii p003_int-deg-effect_diff.dtseries.nii p004_int-deg-effect_diff.dtseries.nii



# compute differences per subject for spanish - english
export SESSIONS="p002 p003 p004"
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer/processing/lists"
for SESSION in ${SESSIONS}; do fslmaths ${SESSION}_degraded-effect -sub ${SESSION}_intact-effect ${SESSION}_deg-int-effect_diff; done

# convert back to cifti
export SESSIONS="p002 p003 p004"
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer/processing/lists"
for SESSION in ${SESSIONS}; do wb_command -cifti-convert -from-nifti ${SESSION}_deg-int-effect_diff.nii.gz p003_int-deg-effect_diff.dtseries.nii ${SESSION}_deg-int-effect_diff.dtseries.nii; done


# Second, run PALM on concantenated file (difference images)
# The --root flag will specify the name of the output files.
# Briefly, threshold- free cluster enhancement was applied (Smith and Nichols, 2009) and the data were randomly permuted 5,000 times to obtain a null distribution. All contrasts were corrected for family-wise error.

StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/wti_lang_localizer/processing/lists"

qunex run_palm \
    --image="${StudyFolder}/eng-span-effect_diff.dtseries.nii" \
    --root="${StudyFolder}/eng-span_diff_ttest" \
    --overwrite="yes"


