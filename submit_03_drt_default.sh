#!/bin/bash

#SBATCH --partition cpu
#SBATCH --mem 24g
#SBATCH --mincpus 24
#SBATCH --time 2:00:00
#SBATCH --output logs/drt_default_output.log
#SBATCH --error logs/drt_default_error.log
#SBATCH --job-name tum-drt-default

set -e

# create a random vehicle fleet in data/fleet.xml
mamba run --live-stream -n tum java -Xmx20g \
  -cp build/bavaria/target/bavaria-2.0.0.jar \
  org.eqasim.core.simulation.modes.drt.utils.CreateDrtVehicles \
  --network-path data/cut_network.xml.gz \
  --output-vehicles-path data/fleet.xml \
  --vehicles-number 100 \
  --vehicles-capacity 8

# adapt the cut scenario config and save a new config as data/cut_config_with_drt.xml
mamba run --live-stream -n tum java -Xmx20g \
  -cp build/bavaria/target/bavaria-2.0.0.jar \
  org.eqasim.core.simulation.modes.drt.utils.AdaptConfigForDrt \
  --input-config-path data/cut_config.xml \
  --output-config-path data/cut_config_with_drt.xml \
  --vehicles-paths data/fleet.xml \
  --estimators BavariaDrtUtilityEstimator \
  --cost-models BavariaDrtCostModel

# run the drt simulation and save output in output/drt_default
mamba run --live-stream -n tum java -Xmx20g \
  -cp build/bavaria/target/bavaria-2.0.0.jar \
  org.eqasim.bavaria.RunSimulation \
  --config-path data/cut_config_with_drt.xml \
  --config:controller.outputDirectory output/drt_default
