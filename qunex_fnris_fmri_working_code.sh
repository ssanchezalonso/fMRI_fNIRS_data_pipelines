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
export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_MOV.txt"

# -- Sessions to run
export SESSIONS="2D4F1A3FMOV,E0AB0EE6TASK"

# -- You will run everything locally
export RUNTURNKEY_TYPE="local"

# -- List the processing steps (QuNex commands) you want to run
# -- The sequence below first prepares the data 
# -- and then executes the whole HCP minimal preprocessing pipeline
# -- Why does the batch not overwrite?
export RUNTURNKEY_STEPS="create_study,map_raw_data,import_dicom,create_session_info,setup_hcp,create_batch,hcp_pre_freesurfer,hcp_freesurfer,hcp_post_freesurfer,hcp_fmri_volume,hcp_fmri_surface"
export RUNTURNKEY_STEPS="hcp_freesurfer"
export RUNTURNKEY_STEPS="hcp_freesurfer"
export RUNTURNKEY_STEPS="map_raw_data,import_dicom"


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
#  --parsessions="2" 
#  --scheduler="SLURM,time=5:00:00,ntasks=1,cpus-per-task=1,mem-per-cpu=15000,partition=day"

  
  # subjects submitted: 4CC349CETASK 
  4F240048TASK 0CD703D8MOV 
  2D4F1A3FMOV E0AB0EE6TASK


