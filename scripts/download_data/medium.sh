#!/bin/sh
#PBS -q rt_HC
#PBS -l select=1
#PBS -l walltime=168:00:00
#PBS -P gag51404

cd /groups/gag51404/fumiyau/repos/datacomp

eval "$(/groups/gag51404/fumiyau/anaconda3/bin/conda shell.bash hook)" 

conda activate datacomp

python download_upstream.py \
    --scale medium \
    --data_dir /groups/gag51404/datasets/datacomp/medium \
    --download_npz