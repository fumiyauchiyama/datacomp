#!/bin/sh
#PBS -q rt_HG
#PBS -l select=1
#PBS -l walltime=1:00:00
#PBS -P gag51404

cd /groups/gag51404/fumiyau/repos/datacomp

eval "$(/groups/gag51404/fumiyau/anaconda3/bin/conda shell.bash hook)" 

conda activate datacomp

export PYTHONPATH="$PYTHONPATH:/groups/gag51404/fumiyau/repos/datacomp"

unset CUDA_VISIBLE_DEVICES

python baselines/information_gain.py \
    --mode 2509 \
    --metadata_dir /groups/gag51404/datasets/datacomp/small/metadata \
    --save_path /groups/gag51404/fumiyau/repos/datacomp/out/250911_infogain_raw/metadata/small \
    --b32_stats_path /groups/gag51404/fumiyau/repos/datacomp/out/250911_infogain_raw/small_b32_sample.npz \
    --l14_stats_path /groups/gag51404/fumiyau/repos/datacomp/out/250911_infogain_raw/small_l14_sample.npz