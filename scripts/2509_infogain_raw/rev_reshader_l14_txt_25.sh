#!/bin/sh
#PBS -q rt_HC
#PBS -l select=1
#PBS -l walltime=24:00:00
#PBS -P gag51404

cd /groups/gag51404/fumiyau/repos/datacomp

eval "$(/groups/gag51404/fumiyau/anaconda3/bin/conda shell.bash hook)" 

conda activate datacomp

python resharder.py -i /groups/gag51404/datasets/datacomp/small/shards -o out/250911_infogain_raw_rev/subsets/ig_l14_txt_25 -s out/250911_infogain_raw_rev/selection/ig_rev_l14_txt_25.npy