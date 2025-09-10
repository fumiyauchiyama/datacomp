#!/bin/sh
#PBS -q rt_HC
#PBS -l select=1
#PBS -l walltime=24:00:00
#PBS -P gag51404

cd /groups/gag51404/fumiyau/repos/datacomp

eval "$(/groups/gag51404/fumiyau/anaconda3/bin/conda shell.bash hook)" 

conda activate datacomp

python baselines.py \
    --metadata_dir /groups/gag51404/fumiyau/repos/datacomp/out/infogain/metadata/small \
    --save_path /groups/gag51404/fumiyau/repos/datacomp/out/infogain_clipscore/selection/ig_clipscore_l14_txt_25.npy \
    --name info_gain \
    --ig_fraction 0.25 \
    --ig_arch l14 \
    --ig_target txt \
    --clip_score_fraction 0.3