#!/bin/bash

#SBATCH --partition cpu
#SBATCH --mem 24g
#SBATCH --mincpus 24
#SBATCH --time 2:00:00
#SBATCH --output logs/feeder_default_output.log
#SBATCH --error logs/feeder_default_error.log
#SBATCH --job-name tum-feeder-default

set -e

# adapt the drt config so that drt becomes a feeder mode, save new config as data/cut_config_with_feeder.xml
mamba run --live-stream -n tum java -Xmx20g \
  -cp build/bavaria/target/bavaria-2.0.0.jar \
  org.eqasim.core.simulation.modes.feeder_drt.utils.AdaptConfigForFeederDrt \
  --input-config-path data/cut_config_with_drt.xml \
  --output-config-path data/cut_config_with_feeder.xml

# run the feeder simulation and save output in output/feeder_default
mamba run --live-stream -n tum java -Xmx20g \
  -cp build/bavaria/target/bavaria-2.0.0.jar \
  org.eqasim.bavaria.RunSimulation \
  --config-path data/cut_config_with_feeder.xml \
  --config:controller.outputDirectory output/feeder_default
