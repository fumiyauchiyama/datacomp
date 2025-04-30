#!/bin/sh
#PBS -q rt_HC
#PBS -l select=1
#PBS -l walltime=24:00:00
#PBS -P gag51404
#PBS -k oe

cd /groups/gag51404/fumiyau/repos/datacomp

eval "$(/groups/gag51404/fumiyau/anaconda3/bin/conda shell.bash hook)" 

conda activate datacomp

python baselines.py \
    --metadata_dir /groups/gag51404/datasets/datacomp/small/metadata \
    --save_path /groups/gag51404/fumiyau/repos/datacomp/out/test/text_based.npy \
    --name text_based
