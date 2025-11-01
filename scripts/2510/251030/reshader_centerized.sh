#!/bin/sh
#PBS -q rt_HC
#PBS -l select=1
#PBS -l walltime=24:00:00
#PBS -P gag51404

cd /groups/gag51404/fumiyau/repos/datacomp

eval "$(/groups/gag51404/fumiyau/anaconda3/bin/conda shell.bash hook)" 

conda activate datacomp

export EXP_NAME=251030_centerized

python resharder.py -i /groups/gag51404/datasets/datacomp/small/shards -o "out/${EXP_NAME}/subsets/ig_l14_txt_25" -s "out/${EXP_NAME}/selection/ig_l14_txt_25.npy"
python resharder.py -i /groups/gag51404/datasets/datacomp/small/shards -o "out/${EXP_NAME}/subsets/ig_l14_txt_50" -s "out/${EXP_NAME}/selection/ig_l14_txt_50.npy"
python resharder.py -i /groups/gag51404/datasets/datacomp/small/shards -o "out/${EXP_NAME}/subsets/ig_l14_img_25" -s "out/${EXP_NAME}/selection/ig_l14_img_25.npy"
python resharder.py -i /groups/gag51404/datasets/datacomp/small/shards -o "out/${EXP_NAME}/subsets/ig_l14_img_50" -s "out/${EXP_NAME}/selection/ig_l14_img_50.npy"