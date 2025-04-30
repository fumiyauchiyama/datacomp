#!/bin/sh
#PBS -q rt_HC
#PBS -l select=1
#PBS -l walltime=24:00:00
#PBS -P gag51404
#PBS -m b
#PBS -m e

cd /groups/gag51404/fumiyau/repos/datacomp

eval "$(/groups/gag51404/fumiyau/anaconda3/bin/conda shell.bash hook)" 

conda activate datacomp

python download_upstream.py \
    --scale small \
    --data_dir /groups/gag51404/datasets/datacomp/small \
    --download_npz