#!/bin/sh
#PBS -q rt_HG
#PBS -l select=1
#PBS -l walltime=6:00:00
#PBS -P gag51404

cd /groups/gag51404/fumiyau/repos/datacomp

eval "$(/groups/gag51404/fumiyau/anaconda3/bin/conda shell.bash hook)" 

conda activate datacomp

module load cuda/11.8/11.8.0
module load cudnn/9.5/9.5.1
module load nccl/2.23/2.23.4-1

unset CUDA_VISIBLE_DEVICES

export ROOT_DIR=/groups/gag51404/fumiyau/repos/datacomp/out
export EXP_NAME=251030_centerized
export DATE="20251030"

python evaluate.py  --train_output_dir "${ROOT_DIR}/${EXP_NAME}/train/${DATE}/${EXP_NAME}_small_l14_img_25"
python evaluate.py  --train_output_dir "${ROOT_DIR}/${EXP_NAME}/train/${DATE}/${EXP_NAME}_small_l14_img_50"
python evaluate.py  --train_output_dir "${ROOT_DIR}/${EXP_NAME}/train/${DATE}/${EXP_NAME}_small_l14_txt_25"
python evaluate.py  --train_output_dir "${ROOT_DIR}/${EXP_NAME}/train/${DATE}/${EXP_NAME}_small_l14_txt_50"