#!/bin/bash

# Parse command-line options
while getopts "c:t:" opt; do
  case $opt in
    c) CONFIG=$OPTARG;; # target config (C, Al, Cu, Sn or Pb)
    t) TARGET=$OPTARG;; # s or l (solid or LD2)
    \?) echo "Invalid option: -$OPTARG" >&2;;
  esac
done

TARGET=$1
BANKS="dc_fmt"

WORKFLOW_NAME="rge_simul_tuples_${TARGET}_${BANKS}"

# Create workflow
swif2 create $WORKFLOW_NAME

# Loop over job numbers from file and add jobs to workflow
#while read -r JOB_NUMBER; do
INPUT_CMD=""
for work_path in $(ls /work/clas12/rg-e/simulation-test/torus-1/${CONFIG}_D2/${TARGET}/*); do
    FILENAME=$(basename "$work_path")
    # Append an -input flag for EVERY file to the command string
    INPUT_CMD="$INPUT_CMD -input job_${CONFIG}_${TARGET}/${FILENAME} file:${work_path}" #Change later to job number (maybe)
done
swif2 add-job $WORKFLOW_NAME \
    -name job_${CONFIG}_${TARGET} \
    -partition production \
    -time 10h \
    -ram 6g \
    -disk 1g \
    -shell /bin/bash \
    "/work/clas12/rg-e/antorad/clas12-rge-analysis/make_root_files_simul_wf.sh -a -b $BANKS -j 1 -c $CONFIG -t $TARGET"
#done < job_list_simul.txt

# Run workflow
swif2 run $WORKFLOW_NAME

simulation-test/torus-1/C_D2/solid/