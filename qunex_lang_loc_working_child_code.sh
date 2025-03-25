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


