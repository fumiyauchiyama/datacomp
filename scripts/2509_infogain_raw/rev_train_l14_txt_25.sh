#!/bin/sh
#PBS -q rt_HF
#PBS -l select=1
#PBS -l walltime=3:00:00
#PBS -P gag51404

cd /groups/gag51404/fumiyau/repos/datacomp

eval "$(/groups/gag51404/fumiyau/anaconda3/bin/conda shell.bash hook)" 

conda activate datacomp

module load cuda/11.8/11.8.0
module load cudnn/9.5/9.5.1
module load nccl/2.23/2.23.4-1

unset CUDA_VISIBLE_DEVICES

torchrun --nproc_per_node 8 \
    train.py \
    --scale small \
    --data_dir out/250911_infogain_raw_rev/subsets/ig_l14_txt_25 \
    --output_dir out/250911_infogain_raw_rev/train/20250911 \
    --exp_name ig_250911_rev_small_l14_txt_25