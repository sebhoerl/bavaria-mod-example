#!/bin/bash

#SBATCH --partition cpu
#SBATCH --mem 24g
#SBATCH --mincpus 24
#SBATCH --time 2-00:00:00
#SBATCH --output logs/feeder_fleetpy_output.log
#SBATCH --error logs/feeder_fleetpy_error.log
#SBATCH --job-name tum-feeder-fleetpy

set -e

# find a random open port
port=$(
  python -c "import socket; s = socket.socket(); s.bind(('', 0)); print(s.getsockname()[1]); s.close()"
)

# run the simulation as a background process, pass the random port; note that we use the feeder config in this case!
mamba run --live-stream -n tum java -Xmx20g \
  -cp build/bavaria/target/bavaria-2.0.0.jar \
  org.eqasim.bavaria.RunSimulationWithFleetPy \
  --config-path data/cut_config_with_feeder.xml \
  --config:controller.outputDirectory output/feeder_fleetpy \
  --remote-port ${port} &

# save the process id of the matsim run
pid_matsim=$!

# run the dispatcher, pass the random port
mamba run --live-stream -n tum \
  python3 rejecting_dispatcher.py data/cut_network.xml.gz ${port}

# save the process id of the dispatcher
pid_fleetpy=$!

# wait until the processes exit
wait
