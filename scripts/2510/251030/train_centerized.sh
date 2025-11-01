#!/bin/sh
#PBS -q rt_HF
#PBS -l select=1
#PBS -l walltime=12:00:00
#PBS -P gag51404

cd /groups/gag51404/fumiyau/repos/datacomp

eval "$(/groups/gag51404/fumiyau/anaconda3/bin/conda shell.bash hook)" 

conda activate datacomp

module load cuda/11.8/11.8.0
module load cudnn/9.5/9.5.1
module load nccl/2.23/2.23.4-1

unset CUDA_VISIBLE_DEVICES

export EXP_NAME=251030_centerized

torchrun --nproc_per_node 8 \
    train.py \
    --scale small \
    --data_dir "out/${EXP_NAME}/subsets/ig_l14_img_25" \
    --output_dir "out/${EXP_NAME}/train/20251030" \
    --exp_name "${EXP_NAME}_small_l14_img_25"

torchrun --nproc_per_node 8 \
    train.py \
    --scale small \
    --data_dir "out/${EXP_NAME}/subsets/ig_l14_img_50" \
    --output_dir "out/${EXP_NAME}/train/20251030" \
    --exp_name "${EXP_NAME}_small_l14_img_50"

torchrun --nproc_per_node 8 \
    train.py \
    --scale small \
    --data_dir "out/${EXP_NAME}/subsets/ig_l14_txt_25" \
    --output_dir "out/${EXP_NAME}/train/20251030" \
    --exp_name "${EXP_NAME}_small_l14_txt_25"

torchrun --nproc_per_node 8 \
    train.py \
    --scale small \
    --data_dir "out/${EXP_NAME}/subsets/ig_l14_txt_50" \
    --output_dir "out/${EXP_NAME}/train/20251030" \
    --exp_name "${EXP_NAME}_small_l14_txt_50"