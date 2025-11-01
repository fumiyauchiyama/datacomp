#!/bin/sh
#PBS -q rt_HC
#PBS -l select=1
#PBS -l walltime=24:00:00
#PBS -P gag51404

cd /groups/gag51404/fumiyau/repos/datacomp

eval "$(/groups/gag51404/fumiyau/anaconda3/bin/conda shell.bash hook)" 

conda activate datacomp

export DATA_DIR=/groups/gag51404/fumiyau/repos/datacomp/out
export EXP_NAME=251030_centerized

python baselines.py \
    --metadata_dir "${DATA_DIR}/${EXP_NAME}/metadata/small" \
    --save_path "${DATA_DIR}/${EXP_NAME}/selection/ig_l14_img_25.npy" \
    --name info_gain \
    --ig_fraction 0.25 \
    --ig_arch l14 \
    --ig_target img

python baselines.py \
    --metadata_dir "${DATA_DIR}/${EXP_NAME}/metadata/small" \
    --save_path "${DATA_DIR}/${EXP_NAME}/selection/ig_l14_img_50.npy" \
    --name info_gain \
    --ig_fraction 0.5 \
    --ig_arch l14 \
    --ig_target img

python baselines.py \
    --metadata_dir "${DATA_DIR}/${EXP_NAME}/metadata/small" \
    --save_path "${DATA_DIR}/${EXP_NAME}/selection/ig_l14_txt_25.npy" \
    --name info_gain \
    --ig_fraction 0.25 \
    --ig_arch l14 \
    --ig_target txt

python baselines.py \
    --metadata_dir "${DATA_DIR}/${EXP_NAME}/metadata/small" \
    --save_path "${DATA_DIR}/${EXP_NAME}/selection/ig_l14_txt_50.npy" \
    --name info_gain \
    --ig_fraction 0.5 \
    --ig_arch l14 \
    --ig_target txt