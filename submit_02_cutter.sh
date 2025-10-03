#!/bin/bash

#SBATCH --partition cpu
#SBATCH --mem 24g
#SBATCH --mincpus 24
#SBATCH --time 01:00:00
#SBATCH --output logs/cutter_output.log
#SBATCH --error logs/cutter_error.log
#SBATCH --job-name tum-cutter

# path to the generated scenario config (synthetic population pipeline)
scenario_config_path="/scratch/projet_tum/synpop/output/bavaria_1pct_config.xml"

# path to a baseline output of a Bavaria simulation
baseline_output_path="/scratch/projet_tum/baseline/output_1pct"

# cut the scenario and put the data into data/
mamba run --live-stream -n tum java -Xmx20g \
  -cp build/bavaria/target/bavaria-2.0.0.jar \
  org.eqasim.core.scenario.cutter.RunScenarioCutter \
  --config-path ${scenario_config_path} \
  --output-path data \
  --extent-path data/area.gpkg \
  --plans-path ${baseline_output_path}/output_plans.xml.gz \
  --events-path ${baseline_output_path}/output_events.xml.gz \
  --prefix cut_ --threads 24
