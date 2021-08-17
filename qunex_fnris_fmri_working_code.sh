# -- Add to path
PATH=${HOME}/qunex:${PATH}

# -- Make executable
chmod a+x ${HOME}/qunex/qunex_container

# -- Set the name of the study
export STUDY_NAME="fMRI_fNIRS"

# -- Set your working directory
export WORK_DIR="${HOME}/project/Studies"

# -- For Singularity define an absolute path to the image
export QUNEX_CONTAINER=${HOME}/software/Singularity/qunex_suite-0.90.10.sif

# -- Location of previously prepared data
export RAW_DATA="${WORK_DIR}/${STUDY_NAME}/sessions/inbox/MR"

# -- Batch parameters file          
export INPUT_BATCH_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_batch.txt"

# -- Mapping file  
# -- This required special attention to ensure that the correct T1w file is referenced from the sessions.txt 
export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping.txt"

# -- Sessions to run
export SESSIONS="4CC349CETASK"

# -- You will run everything locally
export RUNTURNKEY_TYPE="local"

# -- List the processing steps (QuNex commands) you want to run
# -- The sequence below first prepares the data 
# -- and then executes the whole HCP minimal preprocessing pipeline
# -- Why does the batch not overwrite?
export RUNTURNKEY_STEPS="create_study,map_raw_data,import_dicom,create_session_info,setup_hcp,create_batch,hcp_pre_freesurfer,hcp_freesurfer,hcp_post_freesurfer,hcp_fmri_volume,hcp_fmri_surface"

RUNTURNKEY_STEPS="hcp_fmri_volume"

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
  --overwrite="yes" \
  --turnkeysteps="${RUNTURNKEY_STEPS}"
  
  
error_run_turnkey_4CC349CETASK_2021-08-09_10.27.0560456151.log


  

