#!/bin/bash

#SBATCH --partition cpu
#SBATCH --mem 24g
#SBATCH --mincpus 24
#SBATCH --time 1:00:00
#SBATCH --output logs/build_output.log
#SBATCH --error logs/build_error.log
#SBATCH --job-name tum-build

set -e

# go to the cloned folder and reset everything
cd build
git reset --hard
git fetch

# pull the latest version
git checkout bavaria-mod
git pull origin bavaria-mod

# maven build
mvn clean package -Pstandalone --projects bavaria --also-make -DskipTests=True
