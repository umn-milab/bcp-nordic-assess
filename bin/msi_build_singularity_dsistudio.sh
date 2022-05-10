#!/bin/bash -l
#SBATCH --time=00:30:00
#SBATCH --ntasks=128
#SBATCH --mem=24g
#SBATCH --tmp=24g
#SBATCH --mail-type=ALL
#SBATCH --mail-user=$USER@umn.edu
module load singularity
cd /home/shapiroe/rlaboune/lib/dsistudio
singularity pull docker://dsistudio/dsistudio:latest
