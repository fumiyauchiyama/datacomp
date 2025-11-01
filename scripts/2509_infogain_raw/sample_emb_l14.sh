#!/bin/sh
#PBS -q rt_HC
#PBS -l select=1
#PBS -l walltime=1:00:00
#PBS -P gag51404

cd /groups/gag51404/fumiyau/repos/datacomp

eval "$(/groups/gag51404/fumiyau/anaconda3/bin/conda shell.bash hook)" 

conda activate datacomp

export PYTHONPATH="$PYTHONPATH:/groups/gag51404/fumiyau/repos/datacomp"

python baselines/sample_embeddings.py \
    --metadata_dir /groups/gag51404/datasets/datacomp/small/metadata \
    --save_path /groups/gag51404/fumiyau/repos/datacomp/out/250911_infogain_raw/small_l14_sample \
    --arch l14 \
    --sample_ratio 0.001 \
    --disable_caption_filtering