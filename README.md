# Bavaria MOD

## Updates
- I needed to pull some updates of eqasim that have been done in the meantime into `bavaria-main` to bring everything to the same state.
- The best is that you also merge the latest updates from `bavaria-main` into your working branch.
- This may involve some changes. In case there are any cryptic changes in the structure of the estimators (but I'm not sure there will even be any), let's have a look together. There have been some slight changes slightly to automatically integrate flexibly configurable transport policies.
- Note that during this update **the version number of eqasim has changed**. So if you use the updated code to package your `jar`, it will have the prefix `2.0.0` (instead of `1.5.0` before)!

## New branch
- To contain the MOD simulation code, I created a new branch called `bavaria-mod`. 
- It has a new repository in the Maven dependencies, which is based on [Jitpack](https://www.jitpack.io) and includes an automatic build of the [matsim-fleetpy](https://github.com/sebhoerl/matsim-fleetpy) repository
- The `matsim-fleetpy` dependency has been added to the main `pom/xml` in `bavaria-mod`, this way the code from there is now available for Bavaria

## Running a fleet simulation (before)
- When looking at the code I noticed that there is already a `RunFleetSimulation` script in the `bavaria-main` branch. This is what I used to create the DRT simulations and videos for the MINGA simulation that I did after finishing the baseline model.
- The advantage is that everything is self-contained, except for the fleet file (with the vehicles, seats, their initial locations, etc.) that needs to be provided externally.
- However, Tarek has streamlined things a bit so that in principle you don't even need to touch the code to run a DRT simulation, everything can be set up in the `config.xml`. In practice, we still need code modification, because we want to run it with Fleetpy.

## Running a fleet simulation (now)

So I propose the following procedure which is documented generically here:
https://github.com/eqasim-org/eqasim-java/blob/develop/docs/on_demand_mobility.md

- Put your (cut) scenario in place
- Create your fleet using the `CreateDrtVehicles` run script, for instance

```
java -cp ... org.eqasim.core.simulation.modes.drt.utils.CreateDrtVehicles \
  --network-path my_network.xml.gz \
  --output-vehicles-path my_fleet.xml \ # this is the fleet file that will be generated
  --vehicles-number 100 \ # number of vehicles you want create
  --vehicles-capacity 8 \ # seats of each vehicle
```

Have a look at the documentation above for additional options. Also, have a look at the resulting fleet file, it shows you the structure and then you could also write your own code to create such a file with dedicated seat counts per vehicle, etc. This script is just a starting point.

- Update your baseline configuration to make use of DRT using `AdaptConfigForDrt`

```
java -cp ... org.eqasim.core.simulation.modes.drt.utils.AdaptConfigForDrt \
  --input-config-path my_initial_config.xml \
  --output-config-path my_updated_config_with_drt.xml.xml \ # this is the new config file that you'll use
  --vehicles-paths my_fleet.xml # see above
```

This service is available free-floating in the whole simulation. Let's discuss specifically for how to restrict it to a specific operating area, define specific stop points, etc. Have a look at the documentation (see above) for other parameters that you can pass to this script.

- Run, as you usually would, but with the updated `config.xml` and the latest JAR (built from `bavaria-main`). You should see a couple of additional output files for analysis: https://github.com/eqasim-org/eqasim-java/blob/develop/docs/on_demand_mobility.md#analysis

## Running a fleet simulation (with fleetpy)

- Once this runs with the default dispatching algorithm, let's try with fleetpy.
- For this, you now need to use the `bavaria-mod` branch, which is basically `bavaria-main` with some little additions, mainly the `org.eqasim.bavaria.RunSimulationWithFleetPy` script.
- Run this simulation as you would any other, just with `RunSimulationWithFleetPy` instead of `RunSimulation`
- However, you have to supply an addition parameter `--remote-port 9001` that describes at which port the dispatching plugin will wait for instructions from FleetPy
- The same analysis outputs as before should be produced

## Running a feeder service

Again, most of it is documented in  
https://github.com/eqasim-org/eqasim-java/blob/develop/docs/on_demand_mobility.md

- On top of your generated `my_updated_config_with_drt.xml.xml` you need to run the `AdaptConfigForFeederDrt` script. It will transform your DRT service into a feeder service.

```
java -cp ... org.eqasim.core.simulation.modes.feeder_drt.utils.AdaptConfigForFeederDrt \
  --input-config-path my_updated_config_with_drt.xml \
  --output-config-path my_updated_config_with_feeder.xml # this is the new config file that you'll use
```

- You can control which PT transport modes are eligible to be fed using `--access-egress-transit-stop-modes rail,bus,tram`
- You can select specific stops by passing `--access-egress-transit-stop-ids XYZABC52`
- As usual, these things can also be modified in the generated `config.xml`, have a look in the documentation above for the right format

## Choice model

If you look in the `bavaria-mod` branch of `eqasim-java`, you will see that there is a `BavariaDrtUtilityEstimator` and a `BavariaDrtCostModel`. They are already registered in the choice model and use, because they are set into the config using the `AdaptConfigForDrt` script above (see in the SLURM script).

- Right now, `BavariaDrtCostModel` always returns zero. No specific cost model has been implemented.
- Right now, `BavariaDrtUtilityEstimator` delegates back to the default `DrtUtilityEstimator`. See there for the components that are valued (travel time, waiting time, access/egress time, cost, asc). These values can be configured in the `drt` field of the standard `ModeParameters` (and thus as well in the `BavariaModeParameters`). However, right now all the parameters remain at their default values, which is zero. So effectively, right now, each DRT trip obtains a utility of zero.

## Use case example

I tested all of this on our SLURM cluster, the run scripts are attached here.

Note that I have a mamba environment on the SLURM cluster called "tum", there I have all the Python dependencies for the test dispatcher *and* the Java VM installed inside. So I start everything (Python, Java) always from within this environment.

My folder structure is as follows:

```
use_case/
  build/
  data/
    area.gpkg
  logs/
  output/
  rejecting_dispatcher.py
```

Note that in `build` I was cloning eqasim, i.e.

```bash
git clone https://github.com/eqasim-org/eqasim-java.git
```

Also, I was putting the `area.gpkg` in the `data/` folder. It is just a shape of an area somewhere outside of Munich, including some commuter line.

**submit_01_build.sh**: Submit this task to maven-build the bavaria jar from the cloned eqasim repository. It will automatically check out the right branch.

**submit_02_cut.sh**: This script cuts out the small area from (1) the population input and (2) results from a Bavaria-wide baseline simulation. The paths need to be adjusted inside of this script. The cut scenario will be put into `data/`.

**submit_03_drt_default.sh**: The script will create an updated config as described above and then run a DRT simulation for the area using the standard DRT algorithm of MATSim. The outputs will be in `output/drt_default`. Running this takes less than 2h, based on a 1% baseline simulation of Bavaria.

**submit_04_feeder_default.sh**: The script will run the same scenario but with DRT as a feeder. This runs even quicker as there are much fewer requests. The script can be started once the previous one has finished the first iteration (check output data).

**submit_05_drt_fleetpy.sh**: This script will start both MATSim and in parallel an example dispatcher (`rejecting_dispatcher.py`). For that, it first finds a random open port, then starts MATSim with the remote dispatcher to listen at that port and lets the Python dispatcher connect at that port. This runs much longer as the dispatcher is not very efficient. Can be started once the base DRT simulation has done one iteration (ie the configs are created). Output will be in `output/drt_fleetpy`.

**submit_05_drt_fleetpy.sh**: Same, but for feeder. Can be started once the base feeder simulation is running (ie config is generated). Output in `output/feeder_fleetpy`.

**Outputs**

When running the simulations, have a look at `eqasim_termination.html`, there you see the current progress.

Here is a plot of the test study area with the resulting trips from the DRT and the feeder simulation (created using `Plotting.ipynb`). The feeder is currently configured to serve *any* public transport, including busses. This is why the trips are everywhere. However, with 1% population sampling and this small perimeter, I'm not sure if there will be a lot of transit trips only connecting these two small towns, so the perimeter should be larger.

![](output.png "a title")
