# --------------------------------------------
# -------- MISCELLANEOUS COMMANDS ------------
# --------------------------------------------

# Copy files from one location to another wtihin the cluster
cp t1/. t2/
cp -r /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS/sessions/E0AB0EE6TASK/ .

# Load Python (this has been added to bash profile)
module load Python/3.7.0-foss-2018b

# Create_conc session
#export SESSIONS="2D4F1A3FTASK, 322873DBTASK, 4CC349CETASK, 4F240048TASK, 6318F835TASK, 74A071C7TASK, 79D18573TASK, 7DCC3558TASK, 7E280E50TASK, 8FE71FB4TASK, 909B4DFCTASK, 911334BCTASK, 9ACD9827TASK, A5132BBBTASK, CF4DF134TASK, D42AAB7FTASK, E0AB0EE6TASK"
qunex create_conc sessionsfolder="/home/ss2569/project/Studies/fMRI_fNIRS/sessions" sessions="8FE71FB4TASK" \
       bolds="5" concname="_5" bold_tail="_Atlas.dtseries.nii"

# to find out more about qunex commands. Log into qrun and then type
qunex <command name>

# Remember there are two ways of running QuNex (off the singularity shell or using the singularity container (i.e., via the qnex function, which will call the singularity command, this is specified in the bash profile))
qunex <command> <parameters> # this is a comamand that is used inside the container
qunex_container <command> <parameters> # this is a command that can be used off the singularity shell or container. To be used, you will need to provide the location of the container you want to run the command agains.
# Remember that qunex_container is an independent, self contained python 3 compatible command that enables running commands against the Singularity QuNex Container


# Day node
sshcpuday
sshcpuweek
ssh transfer


# Testing the scheduler
qunex_container \
  --container="${QUNEX_CONTAINER}" \
  --bash_pre='cd; echo Hello world > hello.txt' \
  --scheduler="SLURM, time=23:59:00, ntasks=1, nodes=1, mem-per-cpu=15000, partition=day, job-name=test"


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
create_batch  # Can be run from singularity shell (see below). Prepare data for HCP pipelines. It needs batch file in specs. Note that if there is a batch file already created with a given session, the new session information will not be added (i.e., it does not overwrite the batch file)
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
'----> Generate event (fidl) and summary (conc) files before proceeding. They are stored in sessions/inbox. conc files can be created manually or using the creace_conc function. fidl files need to be created manually.'
'----> conc files should contain a list of BOLD image files that are to be included in the analysis in the order in which they are to be concatenated'
'----> fidl files start with the information on TR with which the BOLD images were acquitred and the list of events that are to be modeled. Following event duration, one
can also specify the value of additional behavioral (or other) coregressors. Note that it is essential that the sequence of BOLD image fiels in .conc files matches the timing information
in .fild files. Specifically, the timing information in .fidl files is given as if task BOLD images would represent a single uninterrupted scan'
# preprocess_bold #  preprocess_bold can be used when task spanned only a single BOLD image. More commonly though, tasks spans a series of BOLD images specified in a .conc file in which case preprocess_conc should be used
# Performs spatial smoothing, temporal filtering, removal of nuisance signals and complex modeling of events.
parcellate_bold # only needed if parcellating the data
# Note: you only need to use preprocess_bold or preprocess_con, not both. They perform the same steps (see below)
'----> Generate list files before proceeding. This file has to be created manually.'
general_extract_glm_volumes  # Extract whole-brain GLM estimates of the effects of interest, organizes and saves them in the desired manner.
general_extract_roi_glm_values # Extract effects of interest for specific FOI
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

export STUDY_NAME="fMRI_fNIRS_rerun4" 
export WORK_DIR="/gpfs/gibbs/pi/aslin/ss2569/Studies"
cd $WORK_DIR
ls
qunex create_study $STUDY_NAME

# Step 2: Transfer data from XNAT
tmux
ssh transfer
ssh transfer-grace.ycrc.yale.edu
cd /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/sessions/inbox/MR
# IMPORTANT!! Please make sure you have the correct XNAT number

# Batch 1
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01610/scans/ALL/files\?format=zip --output 7DCC3558TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02522/scans/ALL/files\?format=zip --output 9C60314ATASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02050/scans/ALL/files\?format=zip --output D42AAB7FTASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01866/scans/ALL/files\?format=zip --output 322873DBTASK.zip

# Batch 2
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01546/scans/ALL/files\?format=zip --output E0AB0EE6TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01521/scans/ALL/files\?format=zip --output CF4DF134TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01604/scans/ALL/files\?format=zip --output 79D18573TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01791/scans/ALL/files\?format=zip --output 4F240048TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01850/scans/ALL/files\?format=zip --output 8FE71FB4TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01840/scans/ALL/files\?format=zip --output 7E280E50TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01618/scans/ALL/files\?format=zip --output 909B4DFCTASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01934/scans/ALL/files\?format=zip --output 74A071C7TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01797/scans/ALL/files\?format=zip --output 9ACD9827TASK.zip

# Batch 3
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01602/scans/ALL/files\?format=zip --output 4CC349CETASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01783/scans/ALL/files\?format=zip --output A5132BBBTASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01744/scans/ALL/files\?format=zip --output 911334BCTASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01974/scans/ALL/files\?format=zip --output 2D4F1A3FTASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02085/scans/ALL/files\?format=zip --output 6318F835TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02104/scans/ALL/files\?format=zip --output 2A780BC0TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02112/scans/ALL/files\?format=zip --output 77272AFATASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02126/scans/ALL/files\?format=zip --output 66885593TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02199/scans/ALL/files\?format=zip --output DC485224TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02220/scans/ALL/files\?format=zip --output 88452458TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02225/scans/ALL/files\?format=zip --output 0CD703D8TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02257/scans/ALL/files\?format=zip --output DB5C398BTASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02310/scans/ALL/files\?format=zip --output D17FA3E9TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02367/scans/ALL/files\?format=zip --output 464A8A6ATASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02372/scans/ALL/files\?format=zip --output E894F81ETASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02419/scans/ALL/files\?format=zip --output 9343ED99TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02433/scans/ALL/files\?format=zip --output 69A93047TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02438/scans/ALL/files\?format=zip --output 517B0FF4TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02471/scans/ALL/files\?format=zip --output 09D5A7DETASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02492/scans/ALL/files\?format=zip --output 3FE06F21TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02694/scans/ALL/files\?format=zip --output 9F9FEE9DTASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02783/scans/ALL/files\?format=zip --output B03B989FTASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02788/scans/ALL/files\?format=zip --output 66C84E7DTASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02828/scans/ALL/files\?format=zip --output A7320F89TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02898/scans/ALL/files\?format=zip --output 79E1C3DCTASK.zip

# new additional subjects
"4CC349CETASK, A5132BBBTASK, 911334BCTASK, 2D4F1A3FTASK, 6318F835TASK, 2A780BC0TASK, 77272AFATASK, 66885593TASK, DC485224TASK, 88452458TASK, 0CD703D8TASK, DB5C398BTASK, D17FA3E9TASK, 464A8A6ATASK, E894F81ETASK, 9343ED99TASK, 69A93047TASK, 517B0FF4TASK, 09D5A7DETASK, 3FE06F21TASK, 9F9FEE9DTASK, B03B989FTASK, 66C84E7DTASK, A7320F89TASK, 79E1C3DCTASK"

# Step 3: Create mapping files and batch files
# For this project, mapping files for each session are needed. They are being moved from another location.
# Mapping files and batch files need to be stored in the specs folder ${WORK_DIR}/${STUDY_NAME}/sessions/specs/
# export SESSIONS="7DCC3558TASK, 9C60314ATASK, D42AAB7FTASK, 322873DBTASK"

cp /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS/sessions/specs/fMRI_fNIRS_mapping_4CC349CETASK.txt .
cp /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS/sessions/specs/fMRI_fNIRS_mapping_A5132BBBTASK.txt .
cp /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS/sessions/specs/fMRI_fNIRS_mapping_911334BCTASK.txt .
cp /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS/sessions/specs/fMRI_fNIRS_mapping_2D4F1A3FTASK.txt .
cp /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS/sessions/specs/fMRI_fNIRS_mapping_6318F835TASK.txt .
cp /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS/sessions/specs/fMRI_fNIRS_mapping_2A780BC0TASK.txt .
cp /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS/sessions/specs/fMRI_fNIRS_mapping_77272AFATASK.txt .
cp /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS/sessions/specs/fMRI_fNIRS_mapping_66885593TASK.txt .
cp /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS/sessions/specs/fMRI_fNIRS_mapping_DC485224TASK.txt .
cp /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS/sessions/specs/fMRI_fNIRS_mapping_88452458TASK.txt .
cp /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS/sessions/specs/fMRI_fNIRS_mapping_0CD703D8TASK.txt .
cp /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS/sessions/specs/fMRI_fNIRS_mapping_DB5C398BTASK.txt .
cp /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS/sessions/specs/fMRI_fNIRS_mapping_D17FA3E9TASK.txt .
cp /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS/sessions/specs/fMRI_fNIRS_mapping_464A8A6ATASK.txt .
cp /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS/sessions/specs/fMRI_fNIRS_mapping_E894F81ETASK.txt .
cp /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS/sessions/specs/fMRI_fNIRS_mapping_9343ED99TASK.txt .
cp /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS/sessions/specs/fMRI_fNIRS_mapping_69A93047TASK.txt .
cp /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS/sessions/specs/fMRI_fNIRS_mapping_517B0FF4TASK.txt .
cp /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS/sessions/specs/fMRI_fNIRS_mapping_09D5A7DETASK.txt .
cp /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS/sessions/specs/fMRI_fNIRS_mapping_3FE06F21TASK.txt .
cp /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS/sessions/specs/fMRI_fNIRS_mapping_9F9FEE9DTASK.txt .
cp /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS/sessions/specs/fMRI_fNIRS_mapping_B03B899FTASK.txt .
cp /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS/sessions/specs/fMRI_fNIRS_mapping_66C84E7DTASK.txt .
cp /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS/sessions/specs/fMRI_fNIRS_mapping_A7320F89TASK.txt .
cp /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS/sessions/specs/fMRI_fNIRS_mapping_79E1C3DCTASK.txt .


#cp /gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun_WD/sessions/specs/fMRI_fNIRS_batch_rerun.txt .

# remember to fix mapping file for this subject
cp: cannot stat '/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS/sessions/specs/fMRI_fNIRS_mapping_79E1C3DCTASK.txt': No such file or directory


# --------------------------------------------
# --------- 1. FOLDER STRUCTURE SETUP --------
# --------------------------------------------
# The batch and mapping files need to be referenced when running the functions below
# You can run map_raw_data, import_dicom, and create_session_info with this for loop. Before running this function, check that the mapping file is correct by confirming with he sessions.txt file inside each session's folder
# Note that you need to have a batch file in the specs folder that specifies the parameters that will be used for data processing. 
CASES="4CC349CETASK A5132BBBTASK 911334BCTASK 2D4F1A3FTASK 6318F835TASK 2A780BC0TASK 77272AFATASK 66885593TASK DC485224TASK 88452458TASK 0CD703D8TASK DB5C398BTASK D17FA3E9TASK 464A8A6ATASK E894F81ETASK 9343ED99TASK 69A93047TASK 517B0FF4TASK 09D5A7DETASK 3FE06F21TASK 9F9FEE9DTASK 66C84E7DTASK A7320F89TASK 79E1C3DCTASK B03B989FTASK"
# 
#CASES="0CD703D8TASK 2A780BC0TASK 517B0FF4TASK 77272AFATASK"
for CASE in ${CASES}; do
# -- Set the name of the study
export STUDY_NAME="fMRI_fNIRS_rerun4" 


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
#export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_D42AAB7FTASK.txt"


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

#export RUNTURNKEY_STEPS="create_session_info,setup_hcp,create_batch" # This step can be executed after create_study has been run, data has been transferred from XNAT into the appropriate raw data location and the input batch and mapping files were staged. In  other words, map_raw_data cannot be executed if there is no data inside the study folder location. This step has to be completed manually as commented above.
export RUNTURNKEY_STEPS="create_session_info" # This step can be executed after create_study has been run, data has been transferred from XNAT into the appropriate raw data location and the input batch and mapping files were staged. In  other words, map_raw_data cannot be executed if there is no data inside the study folder location. This step has to be completed manually.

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
  
  
  
# Retrieve session.txt files to verify scan number
SESSIONS="4CC349CETASK A5132BBBTASK 911334BCTASK 2D4F1A3FTASK 6318F835TASK 2A780BC0TASK 77272AFATASK 66885593TASK DC485224TASK 88452458TASK 0CD703D8TASK DB5C398BTASK D17FA3E9TASK 464A8A6ATASK E894F81ETASK 9343ED99TASK 69A93047TASK 517B0FF4TASK 09D5A7DETASK 3FE06F21TASK 9F9FEE9DTASK 66C84E7DTASK A7320F89TASK 79E1C3DCTASK"
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4"

for SESSION in ${SESSIONS}; do 
cp ${StudyFolder}/sessions/${SESSION}/session.txt ${StudyFolder}/analysis/session_files/${SESSION}_session.txt; 
done



# -------------------------------------
# ----------- 2. HCP PIPELINES --------
# -------------------------------------
# Code to run all HCP functions
# -- Set the name of the study
export STUDY_NAME="fMRI_fNIRS_rerun4"
#export STUDY_NAME="HBN_BBRF_rerun"

# -- Set your working directory
export WORK_DIR="/gpfs/gibbs/pi/aslin/ss2569/Studies"

 
# -- Location of previously prepared data
export RAW_DATA="${WORK_DIR}/${STUDY_NAME}/sessions/inbox/MR"


# -- Batch parameters file         
# -- This file needs to be added after create_study is executed and after the study_name variable is used in QuNex to generate the folder structure using create_study 
export INPUT_BATCH_FILE="${WORK_DIR}/${STUDY_NAME}/processing/fMRI_fNIRS_batch_rerun.txt"

# -- Mapping file  
# -- This required special attention to ensure that the correct T1w file is referenced from the sessions.txt 
# -- This file needs to be added after create_study is executed and after the study_name variable is used in QuNex to generate the folder structure using create_study
#export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_2D4F1A3FTASK_rerun.txt"

# -- Sessions to run
export SESSIONS="4CC349CETASK, A5132BBBTASK, 911334BCTASK, 2D4F1A3FTASK, 6318F835TASK, 2A780BC0TASK, 77272AFATASK, 66885593TASK, DC485224TASK, 88452458TASK, 0CD703D8TASK, DB5C398BTASK, D17FA3E9TASK, 464A8A6ATASK, E894F81ETASK, 9343ED99TASK, 69A93047TASK, 517B0FF4TASK, 09D5A7DETASK, 3FE06F21TASK, 9F9FEE9DTASK, 66C84E7DTASK, A7320F89TASK, 79E1C3DCTASK, B03B989FTASK"
# "7DCC3558TASK, 9C60314ATASK, D42AAB7FTASK, 322873DBTASK, E0AB0EE6TASK, CF4DF134TASK, 79D18573TASK, 4F240048TASK, 8FE71FB4TASK, 7E280E50TASK, 909B4DFCTASK, 74A071C7TASK, 9ACD9827TASK"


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
  
  
# IMPORTANT!!! Remember to set overwrite to "append" when running "create_batch"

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
  --bolds="langmath|checkerboard|rest|movieDM|movieTP" \
  --overwrite="no" \
  --turnkeysteps="${RUNTURNKEY_STEPS}" \
  --parsessions="1" \
  --scheduler="SLURM,time=23:59:00,ntasks=1,cpus-per-task=1,mem-per-cpu=8000,partition=day"


# compute_bold_stats
#--bolds="langmath|checkerboard|rest|movieDM|movieTP"\
#--bolds="movieDM"\

  
# ------------------------------------
# ----------- 3. DATA QC -------------
# ------------------------------------

export SESSIONS="4CC349CETASK, A5132BBBTASK, 911334BCTASK, 2D4F1A3FTASK, 6318F835TASK, 2A780BC0TASK, 77272AFATASK, 66885593TASK, DC485224TASK, 88452458TASK, 0CD703D8TASK, DB5C398BTASK, D17FA3E9TASK, 464A8A6ATASK, E894F81ETASK, 9343ED99TASK, 69A93047TASK, 517B0FF4TASK, 09D5A7DETASK, 3FE06F21TASK, 9F9FEE9DTASK, 66C84E7DTASK, A7320F89TASK, 79E1C3DCTASK, B03B989FTASK"

qunex run_qc \
  --batchfile="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/processing/fMRI_fNIRS_batch_rerun.txt" \
  --sessions="${SESSIONS}" \
  --sessionsfolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/sessions" \
  --modality='BOLD' \
  --boldsuffix='Atlas' \
  --overwrite="yes"
  
#   --modality='T2w' \
#   --modality='T1w' \
#   --modality='BOLD' \

# Doing QC on MRI data
# 
# -Go to the main QC folder. There you will find both BOLD and T1/T2 images.
# -For BOLD, search for png. you will find both GS maps and GS time series. They only differ in how the global signal is represented.  Either as a mena value or per frame. You want to the GS timeseries
# -The brain images represent global signal and SNR. The GS is the average of the voxel tiime-series within the brain. The signal measured at each voxel across the entire run is called a timeseries.
# -Here, the key is to look at the segmentation in order to spot any problems and then look at the GS and SNR.
# -For the T1 images, download the png files. Here, you are looking at the segmentation of pial and white matter surfaces. 
# -You also have    surface and then  inflate surfaces with FreeSurfer segmentation.
# -Here, you are looking for misalignments in the segments, or weird patterns in the surfaces.
# 
# -If you spot something that look strange, then go to workbench and look at the data more closely so that you have access to all the slides. There, you can provide pial and white matter surfaces with differen colors and see how they align with the segmentation. 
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


#CASES="4F240048TASK 7E280E50TASK 8FE71FB4TASK 9ACD9827TASK 9C60314ATASK 74A071C7TASK 79D18573TASK 909B4DFCTASK 322873DBTASK CF4DF134TASK D42AAB7FTASK E0AB0EE6TASK"
CASES="A7320F89TASK 79E1C3DCTASK B03B989FTASK E894F81ETASK 6318F835TASK 2A780BC0TASK 911334BCTASK 09D5A7DETASK 2D4F1A3FTASK 9343ED99TASK DC485224TASK A5132BBBTASK 66885593TASK 517B0FF4TASK 0CD703D8TASK 4CC349CETASK DB5C398BTASK 66C84E7DTASK 77272AFATASK 69A93047TASK 88452458TASK 9F9FEE9DTASK D17FA3E9TASK 464A8A6ATASK 3FE06F21TASK 7DCC3558TASK D42AAB7FTASK 322873DBTASK E0AB0EE6TASK 9C60314ATASK 9ACD9827TASK 74A071C7TASK 909B4DFCTASK 8FE71FB4TASK 7E280E50TASK CF4DF134TASK 79D18573TASK 4F240048TASK"
BOLDS="1 2 3 4 5"
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4"

# BOLD QC: GS timeseries, GS map, wb.scene
for CASE in ${CASES}; do for BOLD in ${BOLDS}; do cp ${StudyFolder}/sessions/QC/BOLD/${CASE}.BOLD.${BOLD}.QC.wb.scene.*.GStimeseries.QC.wb.png ${StudyFolder}/analysis/QC_BOLD/BOLD${BOLD}_${CASE}_GStimeseries_QC.png; done; done

for CASE in ${CASES}; do for BOLD in ${BOLDS}; do cp ${StudyFolder}/sessions/QC/BOLD/${CASE}.BOLD.${BOLD}.QC.wb.scene.*.GSmap.QC.wb.png ${StudyFolder}/analysis/QC_BOLD/BOLD${BOLD}_${CASE}_GSmap_QC.png; done; done

for CASE in ${CASES}; do for BOLD in ${BOLDS}; do cp ${StudyFolder}/sessions/QC/BOLD/${CASE}.BOLD.${BOLD}.QC.wb.scene ${StudyFolder}/analysis/QC_BOLD_wb/BOLD${BOLD}_${CASE}_QC.wb.scene; done; done

# Transfer data from cluster to local computer. This is done in your local computer directly.
tmux
scp -r ss2569@transfer-grace.hpc.yale.edu:/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/analysis/QC_BOLD/ .
scp -r ss2569@transfer-grace.hpc.yale.edu:/home/fas/aslin/ss2569/project/Studies/fMRI_fNIRS_rerun/analysis/BOLD1.QC/ .


# T1w QC:
CASES="4CC349CETASK A5132BBBTASK 911334BCTASK 2D4F1A3FTASK 6318F835TASK 2A780BC0TASK 77272AFATASK 66885593TASK DC485224TASK 88452458TASK 0CD703D8TASK DB5C398BTASK D17FA3E9TASK 464A8A6ATASK E894F81ETASK 9343ED99TASK 69A93047TASK 517B0FF4TASK 09D5A7DETASK 3FE06F21TASK 9F9FEE9DTASK 66C84E7DTASK A7320F89TASK 79E1C3DCTASK B03B989FTASK"
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4"
for CASE in ${CASES}; do  cp ${StudyFolder}/sessions/QC/T1w/${CASE}.T1w.QC.wb.scene.*.png ${StudyFolder}/analysis/QC_T1w/T1w_${CASE}_QC.png; done
# Transfer data from cluster to local computer. This is done on your local computer directly
tmux
scp -r ss2569@transfer-grace.hpc.yale.edu:/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/analysis/QC_T1w .

# T2w QC
CASES="4CC349CETASK A5132BBBTASK 911334BCTASK 2D4F1A3FTASK 6318F835TASK 2A780BC0TASK 77272AFATASK 66885593TASK DC485224TASK 88452458TASK 0CD703D8TASK DB5C398BTASK D17FA3E9TASK 464A8A6ATASK E894F81ETASK 9343ED99TASK 69A93047TASK 517B0FF4TASK 09D5A7DETASK 3FE06F21TASK 9F9FEE9DTASK 66C84E7DTASK A7320F89TASK 79E1C3DCTASK B03B989FTASK"
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4"
for CASE in ${CASES}; do  cp ${StudyFolder}/sessions/QC/T2w/${CASE}.T2w.QC.wb.scene.*.png ${StudyFolder}/analysis/QC_T2w/T2w_${CASE}_QC.png; done
# Transfer data from cluster to local computer. This is done in your local computer directly. 
tmux
scp -r ss2569@transfer-grace.hpc.yale.edu:/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/analysis/QC_T2w .

# tSNR reports
CASES="A7320F89TASK 79E1C3DCTASK B03B989FTASK E894F81ETASK 6318F835TASK 2A780BC0TASK 911334BCTASK 09D5A7DETASK 2D4F1A3FTASK 9343ED99TASK DC485224TASK A5132BBBTASK 66885593TASK 517B0FF4TASK 0CD703D8TASK 4CC349CETASK DB5C398BTASK 66C84E7DTASK 77272AFATASK 69A93047TASK 88452458TASK 9F9FEE9DTASK D17FA3E9TASK 464A8A6ATASK 3FE06F21TASK 7DCC3558TASK D42AAB7FTASK 322873DBTASK E0AB0EE6TASK 9C60314ATASK 9ACD9827TASK 74A071C7TASK 909B4DFCTASK 8FE71FB4TASK 7E280E50TASK CF4DF134TASK 79D18573TASK 4F240048TASK"
BOLDS="1 2 3 4 5"
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4"

for CASE in ${CASES}; do for BOLD in ${BOLDS}; do cp ${StudyFolder}/sessions/QC/BOLD/${CASE}_${BOLD}_TSNR_Report_*.txt ${StudyFolder}/analysis/TSNR/${CASE}_${BOLD}_TSNR_Report.txt; done; done


# Transfer data from cluster to local computer. This is done in your local computer directly. 
tmux
scp -r ss2569@transfer-grace.hpc.yale.edu:/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/analysis/TSNR .


# movement
CASES="4CC349CETASK A5132BBBTASK 911334BCTASK 2D4F1A3FTASK 6318F835TASK 2A780BC0TASK 77272AFATASK 66885593TASK DC485224TASK 88452458TASK 0CD703D8TASK DB5C398BTASK D17FA3E9TASK 464A8A6ATASK E894F81ETASK 9343ED99TASK 69A93047TASK 517B0FF4TASK 09D5A7DETASK 3FE06F21TASK 9F9FEE9DTASK 66C84E7DTASK A7320F89TASK 79E1C3DCTASK B03B989FTASK"
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4"
for CASE in ${CASES}; do  cp ${StudyFolder}/sessions/QC/movement/movement_plots/dvarsme/${CASE}-bold_mov_report_dvarsme.pdf ${StudyFolder}/analysis/dvarsme/${CASE}-bold_mov_report_dvarsme.pdf; done
for CASE in ${CASES}; do  cp ${StudyFolder}/sessions/QC/movement/movement_plots/dvars/${CASE}-bold_mov_report_dvars.pdf ${StudyFolder}/analysis/dvars/${CASE}-bold_mov_report_dvars.pdf; done
for CASE in ${CASES}; do  cp ${StudyFolder}/sessions/QC/movement/movement_plots/cor/${CASE}-bold_mov_report_cor.pdf ${StudyFolder}/analysis/cor/${CASE}-bold_mov_report_cor.pdf; done

# Transfer data from cluster to local computer. This is done in your local computer directly. 
tmux
scp -r ss2569@transfer-grace.hpc.yale.edu:/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/analysis/dvarsme .
scp -r ss2569@transfer-grace.hpc.yale.edu:/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/analysis/dvars .
scp -r ss2569@transfer-grace.hpc.yale.edu:/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/analysis/cor .


# Euler number
grep “euler # = v-e+f = 2g-2” done_hcp_freesurfer_NDAREM703YFD_2022-03-27_15.41.1648410078.log


# T1 and T2 QC: Download png files. Look at the segmentation of pial and white matter surfaces. In the surface and inflated maps, you are looking for misalignments in the segments or strange patterns in the surfaces.
# For T1 and T2, you can swith on an off pial and white matter. You can also choose different views and go through the slices if you find something problematic in png files
# tSNR report: Gather all tSNR reports. tSNR is project specific and you will need to compare across subjects to identify issues.



# ------------------------------------------------------------------
# ----------- 4. TASK ACTIVATION ANALYSES: CHECKERBOARD ------------
# ------------------------------------------------------------------

# -- Preprocess conc performs spatial smoothing, temporal filtering, removal of nuisance signals and complex modeling of events
# preprocess_bold #  preprocess_bold can be used when task spanned only a single BOLD image. 
# More commonly though, tasks spans a series of BOLD images specified in a .conc file in which case preprocess_conc should be used

# -- Make sure fidl and conc files are ready. They should be stored in <study>/sessions/inbox/events
# QuNex has the command create_conc that can be used in the generation of conc files
# Event timing "fidl" files are simple text files that specify the event sequence in a BOLD run. The same time should usually apply across subjects

# -- Create conc files
export SESSIONS="A7320F89TASK 79E1C3DCTASK B03B989FTASK E894F81ETASK 6318F835TASK 2A780BC0TASK 911334BCTASK 09D5A7DETASK 2D4F1A3FTASK 9343ED99TASK DC485224TASK A5132BBBTASK 66885593TASK 517B0FF4TASK 0CD703D8TASK 4CC349CETASK DB5C398BTASK 66C84E7DTASK 77272AFATASK 69A93047TASK 88452458TASK 9F9FEE9DTASK D17FA3E9TASK 464A8A6ATASK 3FE06F21TASK 7DCC3558TASK D42AAB7FTASK 322873DBTASK E0AB0EE6TASK 9C60314ATASK 9ACD9827TASK 74A071C7TASK 909B4DFCTASK 8FE71FB4TASK 7E280E50TASK CF4DF134TASK 79D18573TASK 4F240048TASK"

qunex create_conc \
  --batchfile="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/processing/fMRI_fNIRS_batch_rerun.txt" \
  --sessionsfolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/sessions" \
  --sessions="${SESSIONS}"\
  --concname="_check" \
  --concfolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/sessions/inbox/events/" \
  --bolds="5"
  
 #  --bolds="1, 2"
 
 
 # -- Create fidl files using a template if all files follow the same timing structure
CASES="A7320F89TASK 79E1C3DCTASK B03B989FTASK E894F81ETASK 6318F835TASK 2A780BC0TASK 911334BCTASK 09D5A7DETASK 2D4F1A3FTASK 9343ED99TASK DC485224TASK A5132BBBTASK 66885593TASK 517B0FF4TASK 0CD703D8TASK 4CC349CETASK DB5C398BTASK 66C84E7DTASK 77272AFATASK 69A93047TASK 88452458TASK 9F9FEE9DTASK D17FA3E9TASK 464A8A6ATASK 3FE06F21TASK 7DCC3558TASK D42AAB7FTASK 322873DBTASK E0AB0EE6TASK 9C60314ATASK 9ACD9827TASK 74A071C7TASK 909B4DFCTASK 8FE71FB4TASK 7E280E50TASK CF4DF134TASK 79D18573TASK 4F240048TASK"
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/sessions/inbox/events/"
for CASE in ${CASES}; do  cp ${StudyFolder}/fidl_check_template.fidl ${StudyFolder}/${CASE}_check.fidl; done


# -- The results are stored in each each subject's individual folder, e.g.,: /home/ss2569/project/Studies/fMRI_fNIRS/sessions/4F240048TASK/images/functional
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

export SESSIONS="A7320F89TASK 79E1C3DCTASK B03B989FTASK E894F81ETASK 6318F835TASK 2A780BC0TASK 911334BCTASK 09D5A7DETASK 2D4F1A3FTASK 9343ED99TASK DC485224TASK A5132BBBTASK 66885593TASK 517B0FF4TASK 0CD703D8TASK 4CC349CETASK DB5C398BTASK 66C84E7DTASK 77272AFATASK 69A93047TASK 88452458TASK 9F9FEE9DTASK D17FA3E9TASK 464A8A6ATASK 3FE06F21TASK 7DCC3558TASK D42AAB7FTASK 322873DBTASK E0AB0EE6TASK 9C60314ATASK 9ACD9827TASK 74A071C7TASK 909B4DFCTASK 8FE71FB4TASK 7E280E50TASK CF4DF134TASK 79D18573TASK 4F240048TASK"

# Assumed HRF modeling using the Boynton HRF with duration as specified in the fidl file
  
#  --event_string="checkerboard:boynton" \ # Note that you do not model the rest, the rest is an implicit baseline
# -- bolds  refer to the conc name to process. That is, this is the name of the conc file
# -- event_file refers to the fidl name to process. that is, this is the name of the fild file stored in <study>/sessions/inbox/events
# -- bold_nuisance= "e" "e" refers to the regressot to be included in the GLM, in this case the events listed in the provided fidl files
# -- bold_actions: indicates the actions that will be executed, in this case: s - spatial smoothing, r - regression (nuisance and/or task) is estimated and regressed out, 
# -- pignore: it describes how to deal with bad frames
         
# Assumed HRF modeling         
# baseline, trend, checkerboard, gmean, sd   
# trend corrects for slow periodic variations and drift either inherent to the scanning procedure or connected to
# nonparadigm correlated periodic variations     
qunex preprocess_conc \
  --batchfile="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/processing/fMRI_fNIRS_batch_rerun.txt" \
  --sessionsfolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/sessions" \
  --sessions="${SESSIONS}"\
  --overwrite="yes" \
  --parsessions=10 \
  --bolds="check" \
  --event_file="check" \
  --glm_name=-"_task_ch" \
  --bold_actions="s,r,c" \
  --bold_nuisance="e" \
  --mov_bad="none" \
  --event_string="checkerboard:boynton" \
  --glm_matrix="both" \
  --glm_residuals="save" \
  --glm_results="all" \
  --nprocess="0" \
  --pignore="hipass=keep|regress=keep|lopass=keep"

# Block modeling
qunex preprocess_conc \
  --batchfile="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun2/processing/fMRI_fNIRS_batch_rerun.txt" \
  --sessionsfolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun2/sessions" \
  --sessions="${SESSIONS}"\
  --overwrite="yes" \
  --parsessions=10 \
  --bolds="checkerboard" \
  --event_file="AR_check" \
  --glm_name=-"_task_ch_block" \
  --bold_actions="s,r,c" \
  --bold_nuisance="e" \
  --mov_bad="none" \
  --event_string="checkerboard::1:2" \
  --glm_matrix="both" \
  --glm_residuals="save" \
  --nprocess="0" \
  --pignore="hipass=keep|regress=keep|lopass=keep"
  
# Unassumed HRF modeling
qunex preprocess_conc \
  --batchfile="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun2/processing/fMRI_fNIRS_batch_rerun.txt" \
  --sessionsfolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun2/sessions" \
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
  

# -- Notes on different types of first-level GLM:
# Assumed HRF modeling: It models all target events using the Boynton HRF with duration as specified in teh fidl file. 
# Another option is to model evens using SPM SPM double gaussian HRF with an assumed event duration (irrespective of what is specified in the file)
# For each specified event in the string a single regressor will be created by creating a time vector of zeros, placing 1 for all the timepoints of
# the duration of the event and convolving it with the specified HRF function.

# Block modeling: Blocked modeling is specified by fidl event code followed by key word block and two numbers that specify block onset and offset as 
# duration in frames from the event onset and offset as specified in the fidl file. For example:
# movement:block:1:2 ... would create a block regressor with onset 1 frame after the start of the movement event as recorded in fidl file and offset 2 
# frames after the end of the event according to the information in the fidl file

# Unassumed HRF modeling: In comparison to assumed and blocked modeling in which a single regressor is created for the specific event type of interest, 
# unassumed HRF modeling enables one to estimate the response time course across the specified number of frames. Specifically, for each event type, 
# N regressors are created (N equals the number of frames over which to model the event). All the regressors are set initially to zero, 
# then the first regressor is set to 1 for all first frames of the specified event of interest, the second regressor is set to 1 for all the second frames 
# of the specified event of interest, and so on. 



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
  

# --- Move Bcoeff.dtseries to a single folder, download them and do qualitative QC

SESSIONS="A7320F89TASK 79E1C3DCTASK B03B989FTASK E894F81ETASK 6318F835TASK 2A780BC0TASK 911334BCTASK 09D5A7DETASK 2D4F1A3FTASK 9343ED99TASK DC485224TASK A5132BBBTASK 66885593TASK 517B0FF4TASK 0CD703D8TASK 4CC349CETASK DB5C398BTASK 66C84E7DTASK 77272AFATASK 69A93047TASK 88452458TASK 9F9FEE9DTASK D17FA3E9TASK 464A8A6ATASK 3FE06F21TASK 7DCC3558TASK D42AAB7FTASK 322873DBTASK E0AB0EE6TASK 9C60314ATASK 9ACD9827TASK 74A071C7TASK 909B4DFCTASK 8FE71FB4TASK 7E280E50TASK CF4DF134TASK 79D18573TASK 4F240048TASK"
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4"

for SESSION in ${SESSIONS}; do 
cp ${StudyFolder}/sessions/${SESSION}/images/functional/bold_Atlas_conc_check_s_res-e-_task_ch_Bcoeff.dtseries.nii ${StudyFolder}/analysis/checkerboard/${SESSION}_bold_Atlas_conc_check_s_res-e-_task_ch_Bcoeff.dtseries.nii; 
done

for SESSION in ${SESSIONS}; do 
cp ${StudyFolder}/sessions/${SESSION}/images/functional/bold_Atlas_conc_AR_check_s_res-e-_task_ch_block_Bcoeff.dtseries.nii ${StudyFolder}/analysis/bold5_task_block/${SESSION}_bold_Atlas_conc_AR_check_s_res-e-_task_ch_block_Bcoeff.dtseries.dtseries.nii; 
done

for SESSION in ${SESSIONS}; do 
cp ${StudyFolder}/sessions/${SESSION}/images/functional/bold_Atlas_conc_AR_check_s_res-e-_task_ch_UHRF_Bcoeff.dtseries.nii ${StudyFolder}/analysis/bold5_task_UHRF/${SESSION}_bold_Atlas_conc_AR_check_s_res-e-_task_ch_UHRF_Bcoeff.dtseries.nii; 
done

# Transfer data from cluster to local computer. This is done in your local computer directly. 
tmux
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4"
scp -r ss2569@transfer-grace.hpc.yale.edu:${StudyFolder}/analysis/checkerboard .




# --- Running PALM for second-level GLM analyses
# -- Step 1: Create flist file. List files are similar to conc files in that they list the files that are related to a single analysis.
# QuNex has a create_list command that can be used to generate .list files. List files are created at the path specified in listfile parameter.
#  If no parameter is provided, the resulting list is saved in <studyfolder>/processing/lists/sessions.list
# You can run this code from any folder

# Example of what the list file will contain
# subject id:S001
#     glm:/data/studies/Stroop/sessions/S001/images/bold_conc_Stroop_A_s_res-eA_Bcoeff.dtseries.nii  

# IMPORTANT: Subject CF4DF134TASK has been removed because wrong fold has been used
export SESSIONS="A7320F89TASK 79E1C3DCTASK B03B989FTASK E894F81ETASK 6318F835TASK 2A780BC0TASK 911334BCTASK 09D5A7DETASK 2D4F1A3FTASK 9343ED99TASK DC485224TASK A5132BBBTASK 66885593TASK 517B0FF4TASK 0CD703D8TASK 4CC349CETASK DB5C398BTASK 66C84E7DTASK 77272AFATASK 69A93047TASK 88452458TASK 9F9FEE9DTASK D17FA3E9TASK 464A8A6ATASK 3FE06F21TASK 7DCC3558TASK D42AAB7FTASK 322873DBTASK E0AB0EE6TASK 9C60314ATASK 9ACD9827TASK 74A071C7TASK 909B4DFCTASK 8FE71FB4TASK 7E280E50TASK 79D18573TASK 4F240048TASK"
for SESSION in ${SESSIONS}; do 

qunex create_list  \
  --batchfile="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/processing/fMRI_fNIRS_batch_rerun.txt" \
  --sessionsfolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/sessions" \
  --sessions="${SESSION}"\
  --overwrite="yes" \
  --bolds="checkerboard" \
  --check="warn" \
  --fidl="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/sessions/inbox/events/${SESSION}_check.fidl" \
  --glm="bold_Atlas_conc_check_s_res-e-_task_ch_Bcoeff.dtseries.nii" \
  --listfile="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/processing/lists/${SESSION}_check.list"; 
done

# Append all output list to a single list file. I am doing it this way because this cole allows for differnt fidl (event) files. 
cat *_check.list >> all_check.list


# -- Step 2: Extract glm volumes - this step extracts GLM estimates of the effects of interest, organize and save them in the desired manner.
# Important! Make sure that you run the command from the folder that contains the .list file, that is <study>/processing/lists
# The result is a dtseries.nii file that is stored in the lists folder
# -- effects A cell array of strings or a comma separated list of effects of interest. If empty all effects but Baseline and Trend are extracted.

# Use this code
qunex general_extract_glm_volumes \
     --flist=all_check.list\
     --effects="checkerboard" \
     --saveoption="by_session"


# With this file you can extract all effects together
qunex general_extract_glm_volumes \
    --flist=AR_check_block.list\
    --saveoption="by_session" 
    

# -- Step 3: Create separate specification files with information on the design matrix t-contrasts, f-contrasts and exchangeability blocks for 
# a single group within-session palm design
# The --root flag will specify the naming of the output files such that it will start with checkerboard. 
# The command will prepare a checkerboard_d.csv design file coding both factors, their interaction, and subject intercepts. It will also prepare a checkerboard_t.csv t-contrast file coding t-contrasts for both main effects and interaction, and a checkerboard_f.csv f-contrast file coding for f-contrasts related to both main effects and an interaction. 
# Of note, when you execute this command from the terminal pay attention to the location because the command will save the output files in that specific location where you are executing the command from. 
# Important! For instance, you may want consider running this command from ~/analysis folder within the QuNex folder hierarchy.
qunex create_ws_palm_design \
    --factors='1' \
    --nsubjects=4 \
    --root=checkUHRF
    
qunex create_ws_palm_design \
    --factors='1' \
    --nsubjects=4    
    
# The example above would create four .csv files, separately for the design matrix, t-contrasts, f- contrasts and exchangeability blocks, named according to the parameter root. 
# The example uses two factors to prepare specification files, the first with one level and the second with one level. 
# The design matrix would then consist of numbers (usually ones and zeros) that code for different main effects of factors and their interactions.
# It would also contain coding for subjects as random effects, in the case above 1 subject would be added in the design matrix. 
# t- contrasts and f-contrasts would be prepared in the order: main effect of the first factor, main effect of the second factor, interaction between factors, subject effects. 
# Exchangeability blocks file in the case above would contain one column with sequential numbers (starting from 1), where each number would code for one specific subject.

    
# qunex create_ws_palm_design     --factors='1,2'     --nsubjects=16     --root=checkerboard
# The example above uses two factors to prepare specification files, the first with one level and the second with two levels. 

# -- Step 4: Second-level statistical analysis using the wrapper command
# This command will take the check_glm.dtseries.nii with all subject's beta estimates. 
# It will split it into the i) volume, ii) left surface, and iii) right surface components and then run PALM separately on each of them. 
# Specifically, it will run PALM with 10 permutations, it will make use of Threshold Free Cluster Enhancement (TFCE) with additional H, E, and C parameters for 2D surface,
#  it will also perform cluster extent correction of p values with threshold of 3.1, and it will make use of tail acceleration. 
# The results will be saved in the palm folder and named checkerboard_anova. 
# It will run the three PALM instances in parallel, and once all three are finished, it will join the volume and two surface results back into a single CIFTI file.

# qunex run_palm \
#     --image=check_glm.dtseries.nii \
#     --design="name:checkerboard" \
#     --args="n:10|T|T2DHEC:2:0.5:26|C:3.1|accel:tail" \
#     --root=palm/checkerboard_anova

# Note that name of design refers to the name of the design created by create_ws_palm_design (root argument above)
# In the code below, args is set to run 10 permutations and the p-values to be estiamted by a help of the tail estimation accelration method. TFCE inference would be used
# T2DHEC:2:0.5:26:  As the function allows combined surface/volume processing of cifti files, it is useful to be able to set them separately for 2D and 3D analysis. 
# run_palm therefore provides two additional optional parameters that are separately expanded to TFCE 2D and 3D settings: --T2DHEC and --T3DHEC.
qunex run_palm \
    --image="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun2/processing/lists/AR_check.dtseries.nii" \
    --design="name:checkerboard" \
    --args="n:10|T|T2DHEC:2:0.5:26|C:3.1|accel:tail" \
    --root="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun2/analysis/palm/checkerboard_anova"
    
qunex run_palm \
    --image="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun2/processing/lists/sessions_all_effects.dtseries.nii" \
    --design="name:checkerboard" \
    --args="n:10|accel:tail" \
    --overwrite="yes" \
    --root="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun2/analysis/palm/checkerboard_anova"
    
qunex run_palm \
    --image="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun2/processing/lists/sessions_checkerboard_effect.dtseries.nii" \
    --design="name:wspalm" \
    --overwrite="yes"

# The code below worked!
# This command will take the sessions_checkerboard_effect.dtseries with all subject's beta estimates. 
# It will split it into the volume, left surface, and right surface components and then run PALM separately on each of them. 
# The results will be saved in the palm folder and named stroop_anova. It will run the three PALM instances in parallel, 
# and once all three are finished, it will join the volume and two surface results back into a single CIFTI file.
# The same procedure can be used for any other second level analysis, be it on task activation beta estimates, seed-based functional connectivity results, 
# global brain connectivity (GBC) maps, or any other results. 
# Do note that create_ws_palm_design prepares design files, t- and f-contrast files optimized for ANOVA type analysis of within subject design only. Do consult PALM and FSL documentation for construction of other types of designs and contrasts.
qunex run_palm \
    --image="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun2/processing/lists/AR_check_UHRF.dtseries.nii" \
	--overwrite="yes"

qunex run_palm \
    --image="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun2/processing/lists/AR_check_block.dtseries.nii" \
	--overwrite="yes"
    
qunex run_palm \
    --image="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun2/processing/lists/AR_check.dtseries.nii" \
    --design="name:checkerboard" \
    --overwrite="yes" \
    --root="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun2/analysis/palm/checkerboard_anova"
        

# The code below is a copy of the one used for the language. It is testing the difference against zero.
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/"
qunex run_palm \
    --image="${StudyFolder}/processing/lists/all_check.dtseries.nii" \
    --root="${StudyFolder}/analysis/palm/checkerboard_t-test"
    --palm_args="n:5000|accel:tail|T" \
    --overwrite="yes"



# ------------------------------------------------------------------
# ----------- 4. TASK ACTIVATION ANALYSES: LANGUAGE ----------------
# ------------------------------------------------------------------

# -- Preprocess conc performs spatial smoothing, temporal filtering, removal of nuisance signals and complex modeling of events
# preprocess_bold #  preprocess_bold can be used when task spanned only a single BOLD image. 
# More commonly though, tasks span a series of BOLD images specified in a .conc file in which case preprocess_conc should be used

# -- Make sure fidl and conc files are ready. They should be stored in <study>/sessions/inbox/events
# QuNex has the command create_conc that can be used in the generation of conc files
# Event timing "fidl" files are simple text files that specify the event sequence in a BOLD run. The same time should usually apply across subjects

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

export SESSIONS="9C60314ATASK"


# Assumed HRF modeling using the Boynton HRF with duration as specified in the fidl file
qunex preprocess_conc \
  --batchfile="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/processing/fMRI_fNIRS_batch_rerun.txt" \
  --sessionsfolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/sessions" \
  --sessions="${SESSIONS}"\
  --overwrite="yes" \
  --parsessions=10 \
  --bolds="langmath" \
  --event_file="langmath_corr" \
  --glm_name=-"UHRF" \
  --bold_actions="s,r,c" \
  --bold_nuisance="e" \
  --mov_bad="none" \
  --event_string="lang:boynton|math:boynton" \
  --glm_matrix="both" \
  --glm_residuals="save" \
  --glm_results="all" \
  --nprocess="0" \
  --pignore="hipass=keep|regress=keep|lopass=keep"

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
  
  
  
#  --event_string="checkerboard:boynton" \ # Note that you do not model the rest, the rest is an implicit baseline
# -- bolds  refer to the conc name to process. That is, this is the name of the conc file
# -- event_file refers to the fidl name to process. that is, this is the name of the fild file stored in <study>/sessions/inbox/events
# -- bold_nuisance= "e" "e" refers to the regressot to be included in the GLM, in this case the events listed in the provided fidl files
# -- bold_actions: indicates the actions that will be executed, in this case: s - spatial smoothing, r - regression (nuisance and/or task) is estimated and regressed out, 
# -- pignore: it describes how to deal with bad frames


# --- Move Bcoeff.dtseries to a single folder, download them and do qualitative QC

export SESSIONS="4F240048TASK 7E280E50TASK 8FE71FB4TASK 9ACD9827TASK 9C60314ATASK 74A071C7TASK 79D18573TASK 909B4DFCTASK 322873DBTASK CF4DF134TASK D42AAB7FTASK E0AB0EE6TASK"
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4"

for SESSION in ${SESSIONS}; do 
cp ${StudyFolder}/sessions/${SESSION}/images/functional/bold_Atlas_conc_langmath_UHRF_s_res-e-langmath_UHRF_Bcoeff.dtseries.nii ${StudyFolder}/analysis/bolds2-3_langmath_UHRF/${SESSION}_bold_Atlas_conc_langmath_UHRF_s_res-e-_langmath_UHRF_Bcoeff.dtseries.nii; 
done

for SESSION in ${SESSIONS}; do 
cp ${StudyFolder}/sessions/${SESSION}/images/functional/bold_Atlas_conc_langmath_rev_s_res-e-_task_langmath_Bcoeff_pvals.dtseries.nii ${StudyFolder}/analysis/bolds2-3_langmath_rev_pvals/${SESSION}_bold_Atlas_conc_langmath_rev_s_res-e-_task_langmath_Bcoeff_pvals.dtseries.nii; 
done


for SESSION in ${SESSIONS}; do 
cp ${StudyFolder}/sessions/${SESSION}/images/functional/bold_Atlas_conc_AR_check_s_res-e-_task_ch_UHRF_Bcoeff.dtseries.nii ${StudyFolder}/analysis/bold5_task_UHRF/${SESSION}_bold_Atlas_conc_AR_check_s_res-e-_task_ch_UHRF_Bcoeff.dtseries.nii; 
done


# --- Running PALM
# -- STEP 1: Create flist file. List files are similar to conc files in that they list the files that are related to a single analysis.
# QuNex has a create_list command that can be used to generate .list files. List files are created at the path specified in listfile parameter.
#  If no parameter is provided, the resulting list is saved in <studyfolder>/processing/lists/sessions.list
# You can run this code from any folder

# Example of what the list file will contain
# subject id:S001
#     glm:/data/studies/Stroop/sessions/S001/images/bold_conc_Stroop_A_s_res-eA_Bcoeff.dtseries.nii  


export SESSIONS="4F240048TASK 7E280E50TASK  9C60314ATASK 74A071C7TASK 79D18573TASK 909B4DFCTASK CF4DF134TASK D42AAB7FTASK E0AB0EE6TASK"
for SESSION in ${SESSIONS}; do 

qunex create_list  \
  --batchfile="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/processing/fMRI_fNIRS_batch_rerun.txt" \
  --sessionsfolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/sessions" \
  --sessions="${SESSION}"\
  --overwrite="yes" \
  --bolds="langmath" \
  --check="warn" \
  --fidl="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/sessions/inbox/events/${SESSION}_langmath_corr.fidl" \
  --glm="bold_Atlas_conc_langmath_corr_s_res-e-UHRF_Bcoeff.dtseries.nii" \
  --listfile="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/processing/lists/paired-t-test/${SESSION}_langmath_corr.list"; 
done

  
 
# -- STEP 2: Extract glm volumes - The function is used to extract GLM estimates for the effects of interest for all the specified sessions and save them in a single file 
# (or one file per effect of interest). This files can then be used for more focused analyses, such as second-level statistical testing using PALM.
# Important! Make sure that you run the command from the folder that contains the .list file, that is <study>/processing/lists. The result is a dtseries.nii file that is stored in the lists folder
# -- effects: A cell array of strings or a comma separated list of effects of interest. If empty all effects but Baseline and Trend are extracted.
# --saveoption (str, default 'by_session'): Whether to save the extracted estimates in a single file organized 'by_session' (i.e., by subject), 'by_effect', or in separate files for each effect ('effect_files').

# Use this code
qunex general_extract_glm_volumes \
     --flist=langmath_corr.list\
     --effects="math, lang" \
     --outf='math-lang-by-session' \
     --saveoption="by_session"

qunex general_extract_glm_volumes \
     --flist=langmath_corr.list\
     --effects="math, lang" \
     --outf='math-lang-effect-files' \
     --saveoption="effect_files"

# With this file you can extract all effects together
qunex general_extract_glm_volumes \
    --flist=AR_check_block.list\
    --saveoption="by_session" 
    


# -- STEP 4. Run second-level analyses. See two options below


# -- OPTION 1: If you want a directed comparison between two conditions, then you are better off running a t-test. We do not have a support function for generating design matrices 
# for dependent t-test. The easiest way to run a dependent t-test is to compute the difference images (this would result in 9 images) and then run PALM on those. 
# In this case no design matrix is needed. Perform a one-sample t-test on the contrast of each pair for each subject. This would mean taking the contrast (difference) 
# between each pair of beta weights to get a single contrast image per pair, and then doing a one-sample paired-t-test on those contrast estimates. 

# -- Create fidl files for each subject
export SESSIONS="4F240048TASK 7E280E50TASK  9C60314ATASK 74A071C7TASK 79D18573TASK 909B4DFCTASK CF4DF134TASK D42AAB7FTASK E0AB0EE6TASK"
for SESSION in ${SESSIONS}; do 

qunex create_list  \
  --batchfile="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/processing/fMRI_fNIRS_batch_rerun.txt" \
  --sessionsfolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/sessions" \
  --sessions="${SESSION}"\
  --overwrite="yes" \
  --bolds="langmath" \
  --check="warn" \
  --fidl="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/sessions/inbox/events/${SESSION}_langmath_corr.fidl" \
  --glm="bold_Atlas_conc_langmath_corr_s_res-e-UHRF_Bcoeff.dtseries.nii" \
  --listfile="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/processing/lists/paired-t-test/${SESSION}_langmath_corr.list"; 
done

  

# Extract subject-specific images for each of the effects
export SESSIONS="4F240048TASK 7E280E50TASK  9C60314ATASK 74A071C7TASK 79D18573TASK 909B4DFCTASK CF4DF134TASK D42AAB7FTASK E0AB0EE6TASK"
for SESSION in ${SESSIONS}; do 

qunex general_extract_glm_volumes \
     --flist="${SESSION}_langmath_corr.list"\
     --effects="lang" \
     --outf="${SESSION}_lang-effect" \
     --saveoption="effect_files"; 
done


export SESSIONS="4F240048TASK 7E280E50TASK  9C60314ATASK 74A071C7TASK 79D18573TASK 909B4DFCTASK CF4DF134TASK D42AAB7FTASK E0AB0EE6TASK"
for SESSION in ${SESSIONS}; do
 
qunex general_extract_glm_volumes \
     --flist="${SESSION}_langmath_corr.list"\
     --effects="math" \
     --outf="${SESSION}_math-effect" \
     --saveoption="effect_files"; 
done

# convert to nifti
export SESSIONS="4F240048TASK 7E280E50TASK  9C60314ATASK 74A071C7TASK 79D18573TASK 909B4DFCTASK CF4DF134TASK D42AAB7FTASK E0AB0EE6TASK"
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/processing/lists/paired-t-test"
for SESSION in ${SESSIONS}; do wb_command -cifti-convert -to-nifti ${StudyFolder}/${SESSION}_lang-effect_lang.dtseries.nii ${StudyFolder}/${SESSION}_lang-effect_lang.nii; done

export SESSIONS="4F240048TASK 7E280E50TASK  9C60314ATASK 74A071C7TASK 79D18573TASK 909B4DFCTASK CF4DF134TASK D42AAB7FTASK E0AB0EE6TASK"
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/processing/lists/paired-t-test"
for SESSION in ${SESSIONS}; do wb_command -cifti-convert -to-nifti ${StudyFolder}/${SESSION}_math-effect_math.dtseries.nii ${StudyFolder}/${SESSION}_math-effect_lang.nii; done


# compute differences per subject
export SESSIONS="4F240048TASK 7E280E50TASK  9C60314ATASK 74A071C7TASK 79D18573TASK 909B4DFCTASK CF4DF134TASK D42AAB7FTASK E0AB0EE6TASK"
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/processing/lists/paired-t-test"
for SESSION in ${SESSIONS}; do fslmaths ${SESSION}_lang-effect_lang -sub ${SESSION}_math-effect_lang ${SESSION}_lang-math-effect_diff; done

# convert back to cifti
export SESSIONS="4F240048TASK 7E280E50TASK  9C60314ATASK 74A071C7TASK 79D18573TASK 909B4DFCTASK CF4DF134TASK D42AAB7FTASK E0AB0EE6TASK"
StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/processing/lists/paired-t-test"
for SESSION in ${SESSIONS}; do wb_command -cifti-convert -from-nifti ${SESSION}_lang-math-effect_diff.nii.gz D42AAB7FTASK_lang-effect_lang.dtseries.nii ${SESSION}_lang-math-effect_diff.dtseries.nii; done

# concatenate difference images for input to PALM
wb_shortcuts -cifti-concatenate  lang-math-effect_diff.dtseries.nii 4F240048TASK_lang-math-effect_diff.dtseries.nii 7E280E50TASK_lang-math-effect_diff.dtseries.nii 9C60314ATASK_lang-math-effect_diff.dtseries.nii 74A071C7TASK_lang-math-effect_diff.dtseries.nii 79D18573TASK_lang-math-effect_diff.dtseries.nii 909B4DFCTASK_lang-math-effect_diff.dtseries.nii CF4DF134TASK_lang-math-effect_diff.dtseries.nii D42AAB7FTASK_lang-math-effect_diff.dtseries.nii E0AB0EE6TASK_lang-math-effect_diff.dtseries.nii  


# Second, run PALM on concantenated file (difference images)
# The --root flag will specify the name of the output files.
# Briefly, threshold- free cluster enhancement was applied (Smith and Nichols, 2009) and the data were randomly permuted 5,000 times to obtain a null distribution. All contrasts were corrected for family-wise error.

StudyFolder="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/processing/lists/paired-t-test"

qunex run_palm \
    --image="${StudyFolder}/lang-math-effect_diff.dtseries.nii" \
    --root="${StudyFolder}/lang-math_diff_ttest" \
    --palm_args="n:5000|accel:tail|T" \
    --overwrite="yes"


#-- OPTION 2: Run PALM using a full factorial design. This is not needed if you are only interested in looking at the contrast between two conditions (see above). 

# -- First, create separate specification files with information on the design matrix t-contrasts, f-contrasts and exchangeability blocks for 
# a single group within-session palm design

# The --root flag will specify the name of the output files such that it will start with checkerboard. 
# The command will prepare a checkerboard_d.csv design file coding both factors, their interaction, and subject intercepts. It will also prepare a checkerboard_t.csv t-contrast file coding t-contrasts for both main effects and interaction, and a checkerboard_f.csv f-contrast file coding for f-contrasts related to both main effects and an interaction. 
# Of note, when you execute this command from the terminal pay attention to the location because the command will save the output files in that specific location where you are executing the command from. 
# Important! For instance, you may want consider running this command from ~/analysis folder within the QuNex folder hierarchy.
# Create a folder inside analysis and run the code within that folder
# The create_ws_palm_design is built to create full factorial ANOVA models, which really make sense if you have factors with more than two levels. If you are running an ANOVA-type analysis, then the results will be “undirected” and will only show you a presence of differences. This is what create_ws_palm_design is used for, creating contrasts for full factorial classical ANOVA analyses with estimation of main effects and interactions. 

qunex create_ws_palm_design \
    --factors='1,1' \
    --nsubjects=9 \
    --root=langmath_by_session

    
qunex create_ws_palm_design \
  --factors='2' \
  --nsubjects=9 \
  --root=effect_files
      
qunex create_ws_palm_design \
    --factors='2' \
    --nsubjects=9 \
    --root=langmath_by_session
     
# The example above would create four .csv files, separately for the design matrix, t-contrasts, f- contrasts and exchangeability blocks, named according to the parameter root. 
# The example uses two factors to prepare specification files, the first with one level and the second with one level. 
# The design matrix would then consist of numbers (usually ones and zeros) that code for different main effects of factors and their interactions.
# It would also contain coding for subjects as random effects, in the case above 1 subject would be added in the design matrix. 
# t- contrasts and f-contrasts would be prepared in the order: main effect of the first factor, main effect of the second factor, interaction between factors, subject effects. 
# Exchangeability blocks file in the case above would contain one column with sequential numbers (starting from 1), where each number would code for one specific subject.


# Second, run PALM

# This command will take the sessions_checkerboard_effect.dtseries with all subject's beta estimates. 
# It will split it into the volume, left surface, and right surface components and then run PALM separately on each of them. 
# The results will be saved in the palm folder and named stroop_anova. It will run the three PALM instances in parallel, 
# and once all three are finished, it will join the volume and two surface results back into a single CIFTI file.
# The same procedure can be used for any other second level analysis, be it on task activation beta estimates, seed-based functional connectivity results, 
# global brain connectivity (GBC) maps, or any other results. 
# Do note that create_ws_palm_design prepares design files, t- and f-contrast files optimized for ANOVA type analysis of WITHIN-SUBJECT design only. Do consult PALM and FSL documentation for construction of other types of designs and contrasts.

# -- ANALYSIS 1: Conduct a t-test (a t-test against zero is run across all the volumes in the image). No design files are needed
qunex run_palm \
    --image="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/processing/lists/lang-math-by-session.dtseries.nii" \
    --root="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/analysis/final_analyses/t_tests/by_session/langmath_ttest" \
    --overwrite="yes"

qunex run_palm \
    --image="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/processing/lists/lang-math-by-effect.dtseries.nii" \
    --root="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/analysis/final_analyses/t_tests/by_effect/langmath_ttest" \
    --overwrite="yes"


# Conclusion: if doing a t-test against zero, include only volumes associated with the same effect. This means that GLM volumes need to be saved as "effect files"
qunex run_palm \
    --image="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/processing/lists/math-lang-effect-files_lang.dtseries.nii" \
    --root="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/analysis/final_analyses/t_tests/effect_files/lang_ttest" \
    --overwrite="yes"


qunex run_palm \
    --image="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/processing/lists/math-lang-effect-files_math.dtseries.nii" \
    --root="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/analysis/final_analyses/t_tests/effect_files/math_ttest" \
    --overwrite="yes"
    
    

# -- ANALYSIS 2: Conduct an anova within-subject design with a single factor and 2 levels
# Conclusion: whether by session or by effect image is entered, the results is the same.
# C1: math > Story, C2: story > math
# root: Optional root name for the result images, design name is used if the optional parameter is not specified.

# From Grega: The create_ws_palm_design is built to create full factorial ANOVA models, which really make sense if you have factors with more than two levels. 
# In your specification, you define a model with two factors, each with a single level. In terms of an ANOVA matrix, this collapses to a single cell of data, each cell has 9 participants, 
# therefore there is only 9 rows in the prepared design matrix.PALM reports that your data has 18 rows. So in your experiment each participant performed the task in two conditions. 
# What was the difference between these conditions? Based on the data, my assumption would be that you had a single factor with two levels. 
# In this case, specifying --factors='2' should be the correct specification in the call to create_ws_palm_design.


# Conclusion: Use this code and organize the data by session
export WORK_DIR="/gpfs/gibbs/pi/aslin/ss2569/Studies"
export STUDY_NAME="fMRI_fNIRS_rerun4"
export ANALYSIS="analysis/final_analyses/ws_design_1factor/by_session"

qunex create_ws_palm_design \
  --factors='2' \
  --nsubjects=9 \
  --root="${WORK_DIR}/${STUDY_NAME}/${ANALYSIS}/1factor_by_session"
  
qunex run_palm \
    --image="${WORK_DIR}/${STUDY_NAME}/processing/lists/lang-math-by-session.dtseries.nii" \
    --design="name:${WORK_DIR}/${STUDY_NAME}/${ANALYSIS}/1factor_by_session" \
    --root="${WORK_DIR}/${STUDY_NAME}/${ANALYSIS}/1factor_by_session" \
    --overwrite="yes"
 
# Conclusion: Do not store the image by effect. For this design, the data needs to be organized by session (i.e., subject). Specifically, the function create_ws_palm_design assumes the data to be organized by subject and the first specified factor to be the slowest varying one. The factors, their interactions and subject intercepts will be specified in the design matrix:
qunex create_ws_palm_design \
  --factors='2' \
  --nsubjects=9 \
  --root="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/analysis/final_analyses/ws_design_1factor/by_effect/1factor_by_effect"

qunex run_palm \
    --image="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/processing/lists/lang-math-by-effect.dtseries.nii" \
    --design="name:/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/analysis/final_analyses/ws_design_1factor/by_effect/1factor_by_effect" \
    --root="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/analysis/final_analyses/ws_design_1factor/by_effect/1factor_by_effect" \
    --overwrite="yes"
   
# Conclusion: Single effects cannot be run because the design matrix will be looking for 19 observations instead of 8
qunex create_ws_palm_design \
  --factors='2' \
  --nsubjects=9 \
  --root="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/analysis/final_analyses/ws_design_1factor/effect_files/1factor_by_session_lang"
  
qunex run_palm \
    --image="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/processing/lists/math-lang-effect-files_lang.dtseries.nii" \
    --design="name:/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/analysis/final_analyses/ws_design_1factor/effect_files/1factor_by_session_lang" \
    --root="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/analysis/final_analyses/ws_design_1factor/effect_files/1factor_by_session_lang" \
    --overwrite="yes"
    

# -- ANALYSIS 3: Conduct an anova within-subject design with two predictors. See note from Grega above.
qunex create_ws_palm_design \
  --factors='1,1' \
  --nsubjects=9 \
  --root="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/analysis/final_analyses/ws_design_2factors/by_session/2predictors_by_session"
  
qunex run_palm \
    --image="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/processing/lists/lang-math-by-session.dtseries.nii" \
    --design="name:/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/analysis/final_analyses/ws_design_2factors/by_session/2predictors_by_session" \
    --root="/gpfs/gibbs/pi/aslin/ss2569/Studies/fMRI_fNIRS_rerun4/analysis/final_analyses/ws_design_2factors/by_session/2predictors_by_session" \
    --overwrite="yes"
 
 
# -- STEP 5: Additional steps for thresholding maps and defining ROIs 
 
 # --- Setting thresholds and combining maps
export WORK_DIR="/gpfs/gibbs/pi/aslin/ss2569/Studies"
export STUDY_NAME="fMRI_fNIRS_rerun4"
export ANALYSIS="analysis/final_analyses/t_tests/effect_files"

 # set the threshold of significance to 0.05 adjusted over three separate brain segments
#pcrit=0.017
pcrit=0.05
# create a masked Z value image for language based on FWEP results
qunex mask_map \
    --image="${WORK_DIR}/${STUDY_NAME}/${ANALYSIS}/lang_ttest_reg_ztstat_C1.dscalar.nii" \
    --masks="${WORK_DIR}/${STUDY_NAME}/${ANALYSIS}/lang_ttest_reg_ztstat_uncp_C1.dscalar.nii" \
    --output="${WORK_DIR}/${STUDY_NAME}/${ANALYSIS}/langmath_ttest_reg_C1_ztstat_uncp_${pcrit}.dscalar.nii" \
    --maxv="${pcrit}"


#-- Defining ROIs and extracting GLM estimates
# QuNex provides a set of commands that enable identification of ROI from activation images, and extracting relevant GLM values for specified ROIs. Further analysis can then be done using other statistical and visualization tools, such as R or others suitable for your specific research focus.

# --- Finding and assigning peaks in task-related fMRI analyses. 
# The input can be thresholded brain maps (set t argument to 0) or un-thresholded brain maps, where the t argument can be set to the desired threshold level. The t value then reflects the variables stored in the brain map (e.g., z-scores, p-values)

qunex general_find_peaks \
        --fin="lang_ttest_reg_ztstat_C1.dscalar.nii" \
        --fout="lang_ttest_reg_ztstat_C1_output_peaks_map.dscalar.nii" \
        --val="b"
        
qunex general_find_peaks \
        --fin="lang_ttest_reg_ztstat_C1.dscalar.nii" \
        --fout="lang_ttest_reg_ztstat_C1_output_peaks_map.dscalar.nii" \
    	--mins="[72 80]" \
   		--maxs="[300 350]" \
        --val="p" \
        --t=0 \
        --presmooth="fwhm:1" \
        --projection="type:midthickness" \
        --verbose=1



# qunex general_find_peaks \
#     --fin="<path_to_the_input_file>" \
#     --fout="<path_to_the_output_file>" \
#     --mins="<minimum_size_and_area_of_generated_ROIs>" \
#     --maxs="<maximum_size_and_area_of_generated_ROIs>" \
#     --val="<thresholding_type>" \
#     --t="<thresholding_value>" \
#     --presmooth="<presmoothing_parameters>" \
#     --projection="<type_of_surface_projection_for_both_hemispheres>" \
#     --options="<additional_processing_options>" \
#     --verbose="<whether_the_command_is_verbose>"
# 


# -- min When processing CIFTI-2 files, it must be a 1x2 array, where the first element defines the minimum size of volumetric ROIs (voxels) and the second element the minimum area of surface ROIs in square millimeters (mm^2), as shown below. mins = [<minimum size of volumetric ROIs (vox)>, <minimum area of surface ROIs (mm^2)>]

# -- val val (char) Thresholding type. Default: val = 'b' val must be a character indicating whether the thresholding is applied to: positive values (val = 'p'), * negative values (val = 'n') or the absolute value of the data (val = 'b').


# -- Extract per ROI estimates of specified effects from a volume or cifti GLM files as specified in the file list.
# This command, run either from MATLAB or the command line, is used to extract mean activation (beta) estimates of specified effects for the specified ROIs from volume or cifti GLM files. The resulting mean beta estimates or mean percent signal change values can be saved in simple text files in either long or wide format that can be easily imported for further processing, analysis and visualization.
# Extracts per ROI estimates of specified effects from a volume or cifti GLM files as specified in the file list.

 qunex general_extract_roi_glm_values \
               --flist='wm-glm.list' \
               --roif='CCN.names' \
               --outf='' \
               --effects='encoding, delay' \
               --frames='' \
               --values='psc' \
               --tformat='long'


 
 