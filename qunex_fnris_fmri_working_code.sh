# --------------------------------------------
# -------- MISCELLANEOUS COMMANDS -------------
# --------------------------------------------


# -- Print same file name across several folders:
ls -ltr */session.txt | grep "session_hcp.txt" >> test2.txt
ls -ltr */session_hcp.txt


# -- showing word count of files
ls -ltr */session.txt | wc
 
# -- use of grep command on local directory
ls -ltr | grep "MOV"

# Transfer content of several files into single file
cat */session.txt > sessionconc.txt


# Day node
sshcpuday
sshcpuweek
ssh transfer


# Git commands:
git add ./*; git commit -m "added hbnasd working code"; git push 


# Help command on QuNex
qx <command name>
qx import_dicom >> import_dicom.txt

#To access QuNex on the shell and run commands interactively
sshcpuday
qrun
    
# To check partitions in use
squeue -u ss2569

# if you need to delete log files
rm -r *.log

# Kill all tmux sessions except for current one
tmux kill-server # kills all sessions
tmux kill-session -a # kills all sessions except current one (attached)
tmux kill-session -t 13 # kills a specific session

    
# Print specific lines from a file
awk '/subject/ {print}' sessionconcMOV_formatted.txt


# ------------------------------------
# ----------- QUNEX COMMANDS ----------
# ------------------------------------

# -- Steps to set up QuNex environment the first time you use it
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
map_raw_data  # 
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
compute_bold_stats  # Quantitative QC
create_stats_report #  Quantitative QC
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


# -- After running create_study, make sure that the following curl calls are executed to populate the raw data folder: 
# -- Note that you need to obtain the accession numbers from XNAT. To do this, go to Browse --> Data --> MR Sessions. From there, edit the columns and download the csv file
# -- Add columns the following columns: MR ID, Date, Subject, Session (i.e., Subject Accession Number). Use several tmux windows to speed up the process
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





# -- How to create mapping files when order/number of scans collected is not the same across subjects
# First, run map_raw_data and import_dicom to generate a session.txt file for each subject. 
# Second, create multiple files with the same content and different names
Sessions=('0CD703D8MOV' '2D4F1A3FMOV' '322873DBMOV' '3FE06F21MOV' '464A8A6AMOV' '4CC349CEMOV' '4F240048MOV' '517B0FF4MOV' '6318F835MOV' '66885593MOV' '66C84E7DMOV' '69A93047MOV' '74A071C7MOV' '77272AFAMOV' '79D18573MOV' '79E1C3DCMOV' '7DCC3558MOV' '7E280E50MOV' '88452458MOV' '8FE71FB4MOV' '909B4DFCMOV' '911334BCMOV' '9343ED99MOV' '9ACD9827MOV' '9C60314AMOV' '9F9FEE9DMOV' 'A1D54FA7MOV' 'A5132BBBMOV' 'A7320F89MOV' 'B03B899FMOV' 'CF4DF134MOV' 'D17FA3E9MOV' 'D42AAB7FMOV' 'DB5C398BMOV' 'DC485224MOV' 'E0AB0EE6MOV' 'E894F81EMOV' 'fNIRS001MOV') # Items to copy
MappingFile='fMRI_fNIRS_mapping_templateMOV.txt'  # Copy from this file

Sessions=('09D5A7DETASK' '0CD703D8TASK' '2A780BC0TASK' '2D4F1A3FTASK' '322873DBTASK' '3FE06F21TASK' '464A8A6ATASK' '4CC349CETASK' '4F240048TASK' '517B0FF4TASK' '6318F835TASK' '66885593TASK' '66C84E7DTASK' '69A93047TASK' '74A071C7TASK' '77272AFATASK' '79D18573TASK' '7DCC3558TASK' '7E280E50TASK' '88452458TASK' '8FE71FB4TASK' '909B4DFCTASK' '911334BCTASK' '9343ED99TASK' '9ACD9827TASK' '9C60314ATASK' '9F9FEE9DTASK' 'A5132BBBTASK' 'A7320F89TASK' 'B03B899FTASK' 'CF4DF134TASK' 'D17FA3E9TASK' 'D42AAB7FTASK' 'DB5C398BTASK' 'DC485224TASK' 'E0AB0EE6TASK' 'E894F81ETASK') # Items to copy
MappingFile='fMRI_fNIRS_mapping_templateTASK.txt'  # Copy from this file

for x in "${Sessions[@]}"; do 
  cp "$MappingFile" "fMRI_fNIRS_mapping_$x.txt"
done

# Third, move subject-specific dicom names and numbers to a sessionconc.txt file
cat *MOV/session.txt > sessionconcMOV.txt
cat *TASK/session.txt > sessionconcTASK.txt

Sessions=('0CD703D8MOV' '2D4F1A3FMOV' '322873DBMOV' '3FE06F21MOV' '464A8A6AMOV' '4CC349CEMOV' '4F240048MOV' '517B0FF4MOV' '6318F835MOV' '66885593MOV' '66C84E7DMOV' '69A93047MOV' '74A071C7MOV' '77272AFAMOV' '79D18573MOV' '79E1C3DCMOV' '7DCC3558MOV' '7E280E50MOV' '88452458MOV' '8FE71FB4MOV' '909B4DFCMOV' '911334BCMOV' '9343ED99MOV' '9ACD9827MOV' '9C60314AMOV' '9F9FEE9DMOV' 'A1D54FA7MOV' 'A5132BBBMOV' 'A7320F89MOV' 'B03B899FMOV' 'CF4DF134MOV' 'D17FA3E9MOV' 'D42AAB7FMOV' 'DB5C398BMOV' 'DC485224MOV' 'E0AB0EE6MOV' 'E894F81EMOV' 'fNIRS001MOV') 
for x in "${Sessions[@]}"; do 
  grep "$x" sessionconcMOV_formatted.txt -A9 >> fMRI_fNIRS_mapping_$x.txt
done



Sessions=('09D5A7DETASK' '0CD703D8TASK' '2A780BC0TASK' '2D4F1A3FTASK' '322873DBTASK' '3FE06F21TASK' '464A8A6ATASK' '4CC349CETASK' '4F240048TASK' '517B0FF4TASK' '6318F835TASK' '66885593TASK' '66C84E7DTASK' '69A93047TASK' '74A071C7TASK' '77272AFATASK' '79D18573TASK' '7DCC3558TASK' '7E280E50TASK' '88452458TASK' '8FE71FB4TASK' '909B4DFCTASK' '911334BCTASK' '9343ED99TASK' '9ACD9827TASK' '9C60314ATASK' '9F9FEE9DTASK' 'A5132BBBTASK' 'A7320F89TASK' 'B03B899FTASK' 'CF4DF134TASK' 'D17FA3E9TASK' 'D42AAB7FTASK' 'DB5C398BTASK' 'DC485224TASK' 'E0AB0EE6TASK' 'E894F81ETASK') 
for x in "${Sessions[@]}"; do 
  grep "$x" sessionconcTASK_formatted.txt -A9 >> fMRI_fNIRS_mapping_$x.txt
done





#-- How to create fidl files for all subjects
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



# --------------------------------------------
# ------------- HCP PIPELINES ----------------
# --------------------------------------------
# -- Set the name of the study
export STUDY_NAME="fMRI_fNIRS" 


# -- Set your working directory
 export WORK_DIR="${HOME}/project/Studies"
 
 
# -- Location of previously prepared data
export RAW_DATA="${WORK_DIR}/${STUDY_NAME}/sessions/inbox/MR"


# -- Batch parameters file         
# -- This file needs to be added after create_study is executed and after the study_name variable is used in QuNex to generate the folder structure using create_study 
export INPUT_BATCH_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_batch.txt"

# -- Mapping file  
# -- This required special attention to ensure that the correct T1w file is referenced from the sessions.txt 
# -- This file needs to be added after create_study is executed and after the study_name variable is used in QuNex to generate the folder structure using create_study
#export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_2D4F1A3FTASK.txt"


export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_09D5A7DETASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_0CD703D8MOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_0CD703D8TASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_2A780BC0TASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_2D4F1A3FMOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_2D4F1A3FTASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_322873DBMOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_322873DBTASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_3FE06F21MOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_3FE06F21TASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_464A8A6AMOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_464A8A6ATASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_4CC349CEMOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_4CC349CETASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_4F240048MOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_4F240048TASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_517B0FF4MOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_517B0FF4TASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_6318F835MOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_6318F835TASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_66885593MOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_66885593TASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_66C84E7DMOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_66C84E7DTASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_69A93047MOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_69A93047TASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_74A071C7MOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_74A071C7TASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_77272AFAMOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_77272AFATASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_79D18573MOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_79D18573TASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_79E1C3DCMOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_7DCC3558MOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_7DCC3558TASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_7E280E50MOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_7E280E50TASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_88452458MOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_88452458TASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_8FE71FB4MOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_8FE71FB4TASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_909B4DFCMOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_909B4DFCTASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_911334BCMOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_911334BCTASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_9343ED99MOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_9343ED99TASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_9ACD9827MOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_9ACD9827TASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_9C60314AMOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_9C60314ATASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_9F9FEE9DMOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_9F9FEE9DTASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_A1D54FA7MOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_A5132BBBMOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_A5132BBBTASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_A7320F89MOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_A7320F89TASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_B03B899FMOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_B03B899FTASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_CF4DF134MOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_CF4DF134TASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_D17FA3E9MOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_D17FA3E9TASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_D42AAB7FMOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_D42AAB7FTASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_DB5C398BMOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_DB5C398BTASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_DC485224MOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_DC485224TASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_E0AB0EE6MOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_E0AB0EE6TASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_E894F81EMOV.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_E894F81ETASK.txt"
# export INPUT_MAPPING_FILE="${WORK_DIR}/${STUDY_NAME}/sessions/specs/fMRI_fNIRS_mapping_fNIRS001MOV.txt"

# -- Sessions to run
#export SESSIONS="09D5A7DETASK, 0CD703D8MOV, 0CD703D8TASK, 2A780BC0TASK, 2D4F1A3FMOV, 2D4F1A3FTASK, 322873DBMOV, 322873DBTASK, 3FE06F21MOV, 3FE06F21TASK, 464A8A6AMOV, 464A8A6ATASK, 4CC349CEMOV, 4CC349CETASK, 4F240048MOV, 4F240048TASK, 517B0FF4MOV, 517B0FF4TASK, 6318F835MOV, 6318F835TASK, 66885593MOV, 66885593TASK, 66C84E7DMOV, 66C84E7DTASK, 69A93047MOV, 69A93047TASK, 74A071C7MOV, 74A071C7TASK, 77272AFAMOV, 77272AFATASK, 79D18573MOV, 79D18573TASK, 79E1C3DCMOV, 7DCC3558MOV, 7DCC3558TASK, 7E280E50MOV, 7E280E50TASK, 88452458MOV, 88452458TASK, 8FE71FB4MOV, 8FE71FB4TASK, 909B4DFCMOV, 909B4DFCTASK, 911334BCMOV, 911334BCTASK, 9343ED99MOV, 9343ED99TASK, 9ACD9827MOV, 9ACD9827TASK, 9C60314AMOV, 9C60314ATASK, 9F9FEE9DMOV, 9F9FEE9DTASK, A1D54FA7MOV, A5132BBBMOV, A5132BBBTASK, A7320F89MOV, A7320F89TASK, B03B899FMOV, B03B899FTASK, CF4DF134MOV, CF4DF134TASK, D17FA3E9MOV, D17FA3E9TASK, D42AAB7FMOV, D42AAB7FTASK, DB5C398BMOV, DB5C398BTASK, DC485224MOV, DC485224TASK, E0AB0EE6MOV, E0AB0EE6TASK, E894F81EMOV, E894F81ETASK, fNIRS001MOV"

export SESSIONS="2D4F1A3FTASK"
export SESSIONS="0CD703D8MOV"

export SESSIONS="09D5A7DETASK"
# export SESSIONS="0CD703D8MOV"
# export SESSIONS="0CD703D8TASK"
# export SESSIONS="2A780BC0TASK"
# export SESSIONS="2D4F1A3FMOV"
# export SESSIONS="2D4F1A3FTASK"
# export SESSIONS="322873DBMOV"
# export SESSIONS="322873DBTASK"
# export SESSIONS="3FE06F21MOV"
# export SESSIONS="3FE06F21TASK"
# export SESSIONS="464A8A6AMOV"
# export SESSIONS="464A8A6ATASK"
# export SESSIONS="4CC349CEMOV"
# export SESSIONS="4CC349CETASK"
# export SESSIONS="4F240048MOV"
# export SESSIONS="4F240048TASK"
# export SESSIONS="517B0FF4MOV"
# export SESSIONS="517B0FF4TASK"
# export SESSIONS="6318F835MOV"
# export SESSIONS="6318F835TASK"
# export SESSIONS="66885593MOV"
# export SESSIONS="66885593TASK"
# export SESSIONS="66C84E7DMOV"
# export SESSIONS="66C84E7DTASK"
# export SESSIONS="69A93047MOV"
# export SESSIONS="69A93047TASK"
# export SESSIONS="74A071C7MOV"
# export SESSIONS="74A071C7TASK"
# export SESSIONS="77272AFAMOV"
# export SESSIONS="77272AFATASK"
# export SESSIONS="79D18573MOV"
# export SESSIONS="79D18573TASK"
# export SESSIONS="79E1C3DCMOV"
# export SESSIONS="7DCC3558MOV"
# export SESSIONS="7DCC3558TASK"
# export SESSIONS="7E280E50MOV"
# export SESSIONS="7E280E50TASK"
# export SESSIONS="88452458MOV"
# export SESSIONS="88452458TASK"
# export SESSIONS="8FE71FB4MOV"
# export SESSIONS="8FE71FB4TASK"
# export SESSIONS="909B4DFCMOV"
# export SESSIONS="909B4DFCTASK"
# export SESSIONS="911334BCMOV"
# export SESSIONS="911334BCTASK"
# export SESSIONS="9343ED99MOV"
# export SESSIONS="9343ED99TASK"
# export SESSIONS="9ACD9827MOV"
# export SESSIONS="9ACD9827TASK"
# export SESSIONS="9C60314AMOV"
# export SESSIONS="9C60314ATASK"
# export SESSIONS="9F9FEE9DMOV"
# export SESSIONS="9F9FEE9DTASK"
# export SESSIONS="A1D54FA7MOV"
# export SESSIONS="A5132BBBMOV"
# export SESSIONS="A5132BBBTASK"
# export SESSIONS="A7320F89MOV"
# export SESSIONS="A7320F89TASK"
# export SESSIONS="B03B899FMOV"
# export SESSIONS="B03B899FTASK"
# export SESSIONS="CF4DF134MOV"
# export SESSIONS="CF4DF134TASK"
# export SESSIONS="D17FA3E9MOV"
# export SESSIONS="D17FA3E9TASK"
# export SESSIONS="D42AAB7FMOV"
# export SESSIONS="D42AAB7FTASK"
# export SESSIONS="DB5C398BMOV"
# export SESSIONS="DB5C398BTASK"
# export SESSIONS="DC485224MOV"
# export SESSIONS="DC485224TASK"
# export SESSIONS="E0AB0EE6MOV"
# export SESSIONS="E0AB0EE6TASK"
# export SESSIONS="E894F81EMOV"
# export SESSIONS="E894F81ETASK"
# export SESSIONS="fNIRS001MOV"
# 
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

#export RUNTURNKEY_STEPS="create_study"   # This is the first run_turnkey step that needs to be executed prior to continuing. After this step is done, the XNAT raw data needs to be populated and the mapping file and the batch file need to be prepared prior to continuing with map_raw_data
z
export RUNTURNKEY_STEPS="create_session_info, setup_hcp, create_batch" # This step can be executed after create_study has been run, data has been transferred from XNAT into the appropriate raw data location and the input batch and mapping files were staged. In  other words, map_raw_data cannot be executed if there is no data inside the study folder location. This step has to be completed manually as commented in lines 33 and 34 above.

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
  --sessionsfoldername="sessions" \
  --turnkeytype="${RUNTURNKEY_TYPE}" \
  --container="${QUNEX_CONTAINER}" \
  --overwrite="yes" \
  --turnkeysteps="${RUNTURNKEY_STEPS}" \
  --parsessions="1" \
  --scheduler="SLURM,time=23:59:00,ntasks=1,cpus-per-task=1,mem-per-cpu=8000,partition=day"


# -- Important to execute the following steps in all sessions together in order to create a unified batch file: create_study,map_raw_data,import_dicom,create_session_info,setup_hcp,create_batch
# -- For each step, check logs on this folder to make sure step run correctly: ${STUDYFOLDER}/processing/logs
# -- In parallel, it is helpful to look at the QuNex help on the shell qx <command name>
# -- Run QC on T1w, T2w, BOLD volume and surface: run_qc run_qc_bold hcpd run_qc_dwi dwi_legacy run_qc_dwi_legacy dwi_eddy_qc run_qc_dwi_eddy 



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




# --- Running QC
                     #run_qc_t1w run_qc_t2w run_qc_myelin hcp_fmri_volume hcp_fmri_surface run_qc_bold hcpd run_qc_dwi dwi_legacy run_qc_dwi_legacy dwi_eddy_qc run_qc_dwi_eddy 
                     #dwi_dtifit run_qc_dwi_dtifit dwi_bedpostx_gpu run_qc_dwi_process run_qc_dwi_bedpostx dwi_pre_tractography dwi_parcellate 
                     #dwi_seed_tractography_dense run_qc_custom map_hcp_data create_bold_brain_masks compute_bold_stats create_stats_report 
                     #extract_nuisance_signal preprocess_bold preprocess_conc general_plot_bold_timeseries bold_parcellation parcellate_bold 
                     #compute_bold_fc_seed compute_bold_fc_gbc run_qc_bold_fc 


export RUNTURNKEY_STEPS="run_qc_t1w,run_qc_t2w"
This is in the help for qunex runTurnkey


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
  
  
  
# --------------------------------------------
# --------------- OLDER CODE ------------------
# --------------------------------------------

# -- How to create mapping files across subjects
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
