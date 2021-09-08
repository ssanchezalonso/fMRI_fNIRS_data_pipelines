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
export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_2D4F1A3FTASK.txt"

# -- Sessions to run
#export SESSIONS="0CD703D8MOV, 2D4F1A3FMOV, 322873DBMOV, 4CC349CEMOV, 4F240048MOV, 6318F835MOV, 74A071C7MOV, 79D18573MOV, 7DCC3558MOV, 7E280E50MOV, 8FE71FB4MOV, 909B4DFCMOV, 911334BCMOV, A1D54FA7MOV, A5132BBBMOV, CF4DF134MOV, D42AAB7FMOV, E0AB0EE6MOV, fNIRS001MOV"
#export SESSIONS="2D4F1A3FTASK, 322873DBTASK, 4CC349CETASK, 4F240048TASK, 6318F835TASK, 74A071C7TASK, 79D18573TASK, 7DCC3558TASK, 7E280E50TASK, 8FE71FB4TASK, 909B4DFCTASK, 911334BCTASK, 9ACD9827TASK, A5132BBBTASK, CF4DF134TASK, D42AAB7FTASK, E0AB0EE6TASK"
export SESSIONS="4F240048TASK"
# -- You will run everything locally

export RUNTURNKEY_TYPE="local"

# -- List the processing steps (QuNex commands) you want to run
# -- The sequence below first prepares the data 
# -- and then executes the whole HCP minimal preprocessing pipeline
# -- Why does the batch not overwrite?
#export RUNTURNKEY_STEPS="create_study,map_raw_data,import_dicom,create_session_info,setup_hcp,create_batch,hcp_pre_freesurfer,hcp_freesurfer,hcp_post_freesurfer,hcp_fmri_volume,hcp_fmri_surface"
                     #"create_study map_raw_data import_dicom create_session_info setup_hcp create_batch export_hcp hcp_pre_freesurfer hcp_freesurfer hcp_post_freesurfer 
                     #run_qc_t1w run_qc_t2w run_qc_myelin hcp_fmri_volume hcp_fmri_surface run_qc_bold hcpd run_qc_dwi dwi_legacy run_qc_dwi_legacy dwi_eddy_qc run_qc_dwi_eddy 
                     #dwi_dtifit run_qc_dwi_dtifit dwi_bedpostx_gpu run_qc_dwi_process run_qc_dwi_bedpostx dwi_pre_tractography dwi_parcellate 
                     #dwi_seed_tractography_dense run_qc_custom map_hcp_data create_bold_brain_masks compute_bold_stats create_stats_report 
                     #extract_nuisance_signal preprocess_bold preprocess_conc general_plot_bold_timeseries bold_parcellation parcellate_bold 
                     #compute_bold_fc_seed compute_bold_fc_gbc run_qc_bold_fc 
#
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
  --turnkeysteps="${RUNTURNKEY_STEPS}"\
  --parsessions="2" 
  --scheduler="SLURM, time=23:59:00, ntasks=1, nodes=1, mem-per-cpu=15000, partition=day, job-name=fnirs_test"


export RUNTURNKEY_STEPS="run_qc"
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
  --turnkeysteps="${RUNTURNKEY_STEPS}"\
  --parsessions="2" 
  --sessionsfolder='${WORK_DIR}/${STUDY_NAME}/sessions' \ 
  --modality='T2w' 

  
# subjects submitted: 4CC349CETASK 
4F240048TASK 0CD703D8MOV 
  
  

 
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


# Transferring data from XNAT
tmux
ssh transfer

curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02020/scans/ALL/files\?format=zip --output 0CD703D8MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01843/scans/ALL/files\?format=zip --output 2D4F1A3FMOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01865/scans/ALL/files\?format=zip --output 322873DBMOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01792/scans/ALL/files\?format=zip --output 4CC349CEMOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01584/scans/ALL/files\?format=zip --output 4F240048MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02073/scans/ALL/files\?format=zip --output 6318F835MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01973/scans/ALL/files\?format=zip --output 74A071C7MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01772/scans/ALL/files\?format=zip --output 79D18573MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01805/scans/ALL/files\?format=zip --output 7DCC3558MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01752/scans/ALL/files\?format=zip --output 7E280E50MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01873/scans/ALL/files\?format=zip --output 8FE71FB4MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01832/scans/ALL/files\?format=zip --output 909B4DFCMOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01835/scans/ALL/files\?format=zip --output 911334BCMOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01763/scans/ALL/files\?format=zip --output A1D54FA7MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01830/scans/ALL/files\?format=zip --output A5132BBBMOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01588/scans/ALL/files\?format=zip --output CF4DF134MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02039/scans/ALL/files\?format=zip --output D42AAB7FMOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01527/scans/ALL/files\?format=zip --output E0AB0EE6MOV.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01463/scans/ALL/files\?format=zip --output fNIRS001MOV.zip



curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01974/scans/ALL/files\?format=zip --output 2D4F1A3FTASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01866/scans/ALL/files\?format=zip --output 322873DBTASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01602/scans/ALL/files\?format=zip --output 4CC349CETASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01791/scans/ALL/files\?format=zip --output 4F240048TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02085/scans/ALL/files\?format=zip --output 6318F835TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01934/scans/ALL/files\?format=zip --output 74A071C7TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01604/scans/ALL/files\?format=zip --output 79D18573TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01610/scans/ALL/files\?format=zip --output 7DCC3558TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01840/scans/ALL/files\?format=zip --output 7E280E50TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01850/scans/ALL/files\?format=zip --output 8FE71FB4TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01618/scans/ALL/files\?format=zip --output 909B4DFCTASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01744/scans/ALL/files\?format=zip --output 911334BCTASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01797/scans/ALL/files\?format=zip --output 9ACD9827TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02004/scans/ALL/files\?format=zip --output A1D54FA7TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01783/scans/ALL/files\?format=zip --output A5132BBBTASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01521/scans/ALL/files\?format=zip --output CF4DF134TASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E02050/scans/ALL/files\?format=zip --output D42AAB7FTASK.zip
curl -u ss2569:Yale2020. -X GET https://xnat-milgram.hpc.yale.edu/data/experiments/XNAT_E01546/scans/ALL/files\?format=zip --output E0AB0EE6TASK.zip



# -- How to submit jobs with SCHEDULERs (remember that access to the container is already set up on bash profile on QuNex environment setup)

# -- Set the name of the study
export STUDY_NAME="fMRI_fNIRS"

# -- Set your working directory
export WORK_DIR="/home/ss2569/project/Studies"

# -- Location of previously prepared data
export RAW_DATA="${WORK_DIR}/${STUDY_NAME}/sessions/inbox/MR"

# -- Batch parameters file          
export INPUT_BATCH_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_batch.txt"

# -- Mapping file   
#export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/"

# -- Sessions to run
#export SESSIONS="4CC349CETASK,4F240048TASK,0CD703D8MOV,2D4F1A3FMOV,322873DBMOV,4CC349CEMOV,4F240048MOV,74A071C7MOV,6318F835MOV,79D18573MOV,7DCC3558MOV,7E280E50MOV,8FE71FB4MOV,909B4DFCMOV,911334BCMOV,A1D54FA7MOV,A5132BBBMOV,D42AAB7FMOV,CF4DF134MOV,E0AB0EE6MOV,fNIRS001MOV,2D4F1A3FTASK,322873DBTASK,74A071C7TASK,6318F835TASK,79D18573TASK,7DCC3558TASK,7E280E50TASK,909B4DFCTASK,8FE71FB4TASK,911334BCTASK,9ACD9827TASK,A5132BBBTASK,D42AAB7FTASK,CF4DF134TASK,E0AB0EE6TASK"
#export SESSIONS="0CD703D8MOV, 2D4F1A3FMOV, 2D4F1A3FTASK, 322873DBMOV, 322873DBTASK, 4CC349CEMOV, 4CC349CETASK, 4F240048MOV, 4F240048TASK, 6318F835MOV, 6318F835TASK, 74A071C7MOV, 74A071C7TASK, 79D18573MOV, 79D18573TASK, 7DCC3558MOV, 7DCC3558TASK, 7E280E50MOV, 7E280E50TASK, 8FE71FB4MOV, 8FE71FB4TASK, 909B4DFCMOV, 909B4DFCTASK, 911334BCMOV, 911334BCTASK, 9ACD9827TASK, A1D54FA7MOV, A5132BBBMOV, A5132BBBTASK, CF4DF134MOV, D42AAB7FMOV, D42AAB7FTASK, E0AB0EE6TASK, fNIRS001MOV"
export SESSIONS="2D4F1A3FTASK"


# -- You will run everything on the local file system as opposed to pulling data from a database (e.g. XNAT system)
export RUNTURNKEY_TYPE="local"
#export RUNTURNKEY_STEPS="create_study,map_raw_data,import_dicom,create_session_info,setup_hcp,create_batch,hcp_pre_freesurfer,hcp_freesurfer,hcp_post_freesurfer,hcp_fmri_volume,hcp_fmri_surface"
#export RUNTURNKEY_STEPS="run_qc_t1w,run_qc_t2w, run_qc_bold, map_hcp_data, create_bold_brain_masks compute_bold_stats create_stats_report preprocess_bold preprocess_conc"

export RUNTURNKEY_STEPS="preprocess_bold"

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
  
  
  
# -- copy and paste from terminal
[Sara@Grace processing]$ qunex_container run_turnkey \
>   --rawdatainput="${RAW_DATA}" \
>   --batchfile="${INPUT_BATCH_FILE}" \
>   --mappingfile="${INPUT_MAPPING_FILE}" \
>   --workingdir="${WORK_DIR}" \
>   --projectname="${STUDY_NAME}" \
>   --path="${WORK_DIR}/${STUDY_NAME}" \
>   --sessions="${SESSIONS}" \
>   --sessionids="${SESSIONS}" \
>   --sessionsfoldername="sessions" \
>   --turnkeytype="${RUNTURNKEY_TYPE}" \
>   --container="${QUNEX_CONTAINER}" \
>   --turnkeysteps="${RUNTURNKEY_STEPS}" \
>   --overwrite="yes" \
>   --parsessions="4" \
>   --scheduler="SLURM,time=23:59:00,ntasks=2,cpus-per-task=1,mem-per-cpu=12000,partition=day"

--> QuNex will run the command over 36 sessions. It will utilize:

    Scheduled jobs: 9 
    Maximum sessions run in parallel for a job: 4.
    Maximum elements run in parallel for a session: 1.
    Up to 4 processes will be utilized for a job.

    Job #1 will run sessions: 4CC349CETASK,4F240048TASK,0CD703D8MOV,2D4F1A3FMOV
    Job #2 will run sessions: 322873DBMOV,4CC349CEMOV,4F240048MOV,74A071C7MOV
    Job #3 will run sessions: 6318F835MOV,79D18573MOV,7DCC3558MOV,7E280E50MOV
    Job #4 will run sessions: 8FE71FB4MOV,909B4DFCMOV,911334BCMOV,A1D54FA7MOV
    Job #5 will run sessions: A5132BBBMOV,D42AAB7FMOV,CF4DF134MOV,E0AB0EE6MOV
    Job #6 will run sessions: fNIRS001MOV,2D4F1A3FTASK,322873DBTASK,74A071C7TASK
    Job #7 will run sessions: 6318F835TASK,79D18573TASK,7DCC3558TASK,7E280E50TASK
    Job #8 will run sessions: 909B4DFCTASK,8FE71FB4TASK,911334BCTASK,9ACD9827TASK
    Job #9 will run sessions: A5132BBBTASK,D42AAB7FTASK,CF4DF134TASK,E0AB0EE6TASK

Submitting:
------------------------------
#!/bin/sh
#SBATCH --ntasks=2
#SBATCH --mem-per-cpu=12000
#SBATCH --partition=day
#SBATCH --cpus-per-task=1
#SBATCH --time=23:59:00
#SBATCH --job-name=schedule

singularity exec /home/ss2569/software/Singularity/qunex_suite-0.90.10.sif bash /home/ss2569/tmpwH6jWj


Submitting:
------------------------------
#!/bin/sh
#SBATCH --ntasks=2
#SBATCH --mem-per-cpu=12000
#SBATCH --partition=day
#SBATCH --cpus-per-task=1
#SBATCH --time=23:59:00
#SBATCH --job-name=schedule

singularity exec /home/ss2569/software/Singularity/qunex_suite-0.90.10.sif bash /home/ss2569/tmppPQvPr


Submitting:
------------------------------
#!/bin/sh
#SBATCH --ntasks=2
#SBATCH --mem-per-cpu=12000
#SBATCH --partition=day
#SBATCH --cpus-per-task=1
#SBATCH --time=23:59:00
#SBATCH --job-name=schedule

singularity exec /home/ss2569/software/Singularity/qunex_suite-0.90.10.sif bash /home/ss2569/tmpmSASgd


Submitting:
------------------------------
#!/bin/sh
#SBATCH --ntasks=2
#SBATCH --mem-per-cpu=12000
#SBATCH --partition=day
#SBATCH --cpus-per-task=1
#SBATCH --time=23:59:00
#SBATCH --job-name=schedule

singularity exec /home/ss2569/software/Singularity/qunex_suite-0.90.10.sif bash /home/ss2569/tmpbLPCUm


Submitting:
------------------------------
#!/bin/sh
#SBATCH --ntasks=2
#SBATCH --mem-per-cpu=12000
#SBATCH --partition=day
#SBATCH --cpus-per-task=1
#SBATCH --time=23:59:00
#SBATCH --job-name=schedule

singularity exec /home/ss2569/software/Singularity/qunex_suite-0.90.10.sif bash /home/ss2569/tmp2IUI5w


Submitting:
------------------------------
#!/bin/sh
#SBATCH --ntasks=2
#SBATCH --mem-per-cpu=12000
#SBATCH --partition=day
#SBATCH --cpus-per-task=1
#SBATCH --time=23:59:00
#SBATCH --job-name=schedule

singularity exec /home/ss2569/software/Singularity/qunex_suite-0.90.10.sif bash /home/ss2569/tmpW2q5KK


Submitting:
------------------------------
#!/bin/sh
#SBATCH --ntasks=2
#SBATCH --mem-per-cpu=12000
#SBATCH --partition=day
#SBATCH --cpus-per-task=1
#SBATCH --time=23:59:00
#SBATCH --job-name=schedule

singularity exec /home/ss2569/software/Singularity/qunex_suite-0.90.10.sif bash /home/ss2569/tmpUFQZzX


Submitting:
------------------------------
#!/bin/sh
#SBATCH --ntasks=2
#SBATCH --mem-per-cpu=12000
#SBATCH --partition=day
#SBATCH --cpus-per-task=1
#SBATCH --time=23:59:00
#SBATCH --job-name=schedule

singularity exec /home/ss2569/software/Singularity/qunex_suite-0.90.10.sif bash /home/ss2569/tmp8Q1W3G


Submitting:
------------------------------
#!/bin/sh
#SBATCH --ntasks=2
#SBATCH --mem-per-cpu=12000
#SBATCH --partition=day
#SBATCH --cpus-per-task=1
#SBATCH --time=23:59:00
#SBATCH --job-name=schedule



# --- Running QC
export RUNTURNKEY_STEPS="run_qc_t1w,run_qc_t2w"
This is in the help for qunex runTurnkey


# --- create_conc session
#export SESSIONS="2D4F1A3FTASK, 322873DBTASK, 4CC349CETASK, 4F240048TASK, 6318F835TASK, 74A071C7TASK, 79D18573TASK, 7DCC3558TASK, 7E280E50TASK, 8FE71FB4TASK, 909B4DFCTASK, 911334BCTASK, 9ACD9827TASK, A5132BBBTASK, CF4DF134TASK, D42AAB7FTASK, E0AB0EE6TASK"

qunex create_conc sessionsfolder="/home/ss2569/project/Studies/fMRI_fNIRS/sessions" sessions="322873DBTASK" \
       bolds="5" concname="_5" bold_tail="_Atlas.dtseries.nii"

#2D4F1A3FTASK, 322873DBTASK, 4CC349CETASK, 4F240048TASK, 6318F835TASK, 74A071C7TASK, 79D18573TASK, 7DCC3558TASK, 7E280E50TASK, 8FE71FB4TASK, 909B4DFCTASK, 911334BCTASK, 9ACD9827TASK, A5132BBBTASK, CF4DF134TASK, D42AAB7FTASK, E0AB0EE6TASK



# Kill all tmux sessions except for current one
tmux kill-server # kills all sessions
tmux kill-session -a # kills all sessions except current one (attached)
tmux kill-session -t 13 # kills a specific session



# --- Running PREPROCESS_CONC with qunex_container

# -- Set the name of the study
export STUDY_NAME="fMRI_fNIRS"

# -- Set your working directory
export WORK_DIR="/home/ss2569/project/Studies"

# -- Location of previously prepared data
export RAW_DATA="${WORK_DIR}/${STUDY_NAME}/sessions/inbox/MR"

# -- Batch parameters file          
export INPUT_BATCH_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_batch.txt"

# -- Mapping file   
#export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/"

# -- Sessions to run
#export SESSIONS="4CC349CETASK,4F240048TASK,0CD703D8MOV,2D4F1A3FMOV,322873DBMOV,4CC349CEMOV,4F240048MOV,74A071C7MOV,6318F835MOV,79D18573MOV,7DCC3558MOV,7E280E50MOV,8FE71FB4MOV,909B4DFCMOV,911334BCMOV,A1D54FA7MOV,A5132BBBMOV,D42AAB7FMOV,CF4DF134MOV,E0AB0EE6MOV,fNIRS001MOV,2D4F1A3FTASK,322873DBTASK,74A071C7TASK,6318F835TASK,79D18573TASK,7DCC3558TASK,7E280E50TASK,909B4DFCTASK,8FE71FB4TASK,911334BCTASK,9ACD9827TASK,A5132BBBTASK,D42AAB7FTASK,CF4DF134TASK,E0AB0EE6TASK"
#export SESSIONS="0CD703D8MOV, 2D4F1A3FMOV, 2D4F1A3FTASK, 322873DBMOV, 322873DBTASK, 4CC349CEMOV, 4CC349CETASK, 4F240048MOV, 4F240048TASK, 6318F835MOV, 6318F835TASK, 74A071C7MOV, 74A071C7TASK, 79D18573MOV, 79D18573TASK, 7DCC3558MOV, 7DCC3558TASK, 7E280E50MOV, 7E280E50TASK, 8FE71FB4MOV, 8FE71FB4TASK, 909B4DFCMOV, 909B4DFCTASK, 911334BCMOV, 911334BCTASK, 9ACD9827TASK, A1D54FA7MOV, A5132BBBMOV, A5132BBBTASK, CF4DF134MOV, D42AAB7FMOV, D42AAB7FTASK, E0AB0EE6TASK, fNIRS001MOV"


export SESSIONS="2D4F1A3FTASK"
qunex_container preprocess_conc 
--sessions="/home/ss2569/project/Studies/fMRI_fNIRS/sessions/specs/fMRI_fNIRS_batch.txt" \
--sessionsfolder="2D4F1A3FTASK" \
--overwrite="no" \
--parsessions="1" \
--bolds="checkerboard" \
--event_file="checkerboard" \
--glm_name=-"check" \
--bold_actions="s,r,c" \
--bold_nuisance="e" \
--mov_bad="none" \
--event_string="checkerboard:boynton" \
--glm_matrix="both" \
--glm_residuals="save" \
--nprocess="0" \
--pignore="hipass=keep|regress=keep|lopass=keep"
--scheduler="SLURM,time=23:59:00,ntasks=2,cpus-per-task=1,mem-per-cpu=12000,partition=day"




# -- Trying to run with turnkey command (Remember you need to be on day node)
# -- Set the name of the study
export STUDY_NAME="fMRI_fNIRS"

# -- Set your working directory
export WORK_DIR="/home/ss2569/project/Studies"

# -- Location of previously prepared data
export RAW_DATA="${WORK_DIR}/${STUDY_NAME}/sessions/inbox/MR"

# -- Batch parameters file          
export INPUT_BATCH_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_batch.txt"

# -- Mapping file   
#export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/"

# -- Sessions to run
#export SESSIONS="4CC349CETASK,4F240048TASK,0CD703D8MOV,2D4F1A3FMOV,322873DBMOV,4CC349CEMOV,4F240048MOV,74A071C7MOV,6318F835MOV,79D18573MOV,7DCC3558MOV,7E280E50MOV,8FE71FB4MOV,909B4DFCMOV,911334BCMOV,A1D54FA7MOV,A5132BBBMOV,D42AAB7FMOV,CF4DF134MOV,E0AB0EE6MOV,fNIRS001MOV,2D4F1A3FTASK,322873DBTASK,74A071C7TASK,6318F835TASK,79D18573TASK,7DCC3558TASK,7E280E50TASK,909B4DFCTASK,8FE71FB4TASK,911334BCTASK,9ACD9827TASK,A5132BBBTASK,D42AAB7FTASK,CF4DF134TASK,E0AB0EE6TASK"
#export SESSIONS="0CD703D8MOV, 2D4F1A3FMOV, 2D4F1A3FTASK, 322873DBMOV, 322873DBTASK, 4CC349CEMOV, 4CC349CETASK, 4F240048MOV, 4F240048TASK, 6318F835MOV, 6318F835TASK, 74A071C7MOV, 74A071C7TASK, 79D18573MOV, 79D18573TASK, 7DCC3558MOV, 7DCC3558TASK, 7E280E50MOV, 7E280E50TASK, 8FE71FB4MOV, 8FE71FB4TASK, 909B4DFCMOV, 909B4DFCTASK, 911334BCMOV, 911334BCTASK, 9ACD9827TASK, A1D54FA7MOV, A5132BBBMOV, A5132BBBTASK, CF4DF134MOV, D42AAB7FMOV, D42AAB7FTASK, E0AB0EE6TASK, fNIRS001MOV"
export SESSIONS="2D4F1A3FTASK"


# -- You will run everything on the local file system as opposed to pulling data from a database (e.g. XNAT system)
export RUNTURNKEY_TYPE="local"
#export RUNTURNKEY_STEPS="create_study,map_raw_data,import_dicom,create_session_info,setup_hcp,create_batch,hcp_pre_freesurfer,hcp_freesurfer,hcp_post_freesurfer,hcp_fmri_volume,hcp_fmri_surface"
#export RUNTURNKEY_STEPS="run_qc_t1w,run_qc_t2w, run_qc_bold, map_hcp_data, create_bold_brain_masks compute_bold_stats create_stats_report preprocess_bold preprocess_conc"

export RUNTURNKEY_STEPS="preprocess_conc"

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
  --bolds="checkerboard" \
  --event_file="checkerboard" \
  --glm_name=-"check" \
  --bold_actions="s,r,c" \
  --bold_nuisance="e" \
  --mov_bad="none" \
  --event_string="checkerboard:boynton" \
  --glm_matrix="both" \
  --glm_residuals="save" \
  --nprocess="0" \
  --pignore="hipass=keep|regress=keep|lopass=keep"
  --scheduler="SLURM,time=23:59:00,ntasks=2,cpus-per-task=1,mem-per-cpu=12000,partition=day"
  
  

