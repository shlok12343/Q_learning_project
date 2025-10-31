#!/bin/bash

# Exit immediately if a command exits with a non-zero status.
set -e

echo "Starting the experiment runner script."
echo "This will train and evaluate the Q-learning agent for 6 different hyperparameter configurations."
echo "WARNING: This process will take a very long time, possibly several hours."

# Define experiment configurations
declare -a episodes=("1000" "1000" "10000" "100000" "1000000" "5000000")
declare -a decays=("0.99" "0.999" "0.9999" "0.99999" "0.999999" "0.9999995")

# Path to the python script
SCRIPT_PATH="code/Q_learning.py"

# Store original file
cp $SCRIPT_PATH ${SCRIPT_PATH}.orig

# Create a directory for results
RESULTS_DIR="experiment_results"
mkdir -p $RESULTS_DIR

# Loop through each experiment
for i in "${!episodes[@]}"; do
  NUM_EPISODES=${episodes[$i]}
  DECAY_RATE=${decays[$i]}

  echo "------------------------------------------------------------------"
  echo "Running experiment with ${NUM_EPISODES} episodes and decay rate ${DECAY_RATE}"
  echo "------------------------------------------------------------------"

  # Update parameters in the python script. Using -i.bak for macOS compatibility.
  sed -i.bak "s/^num_episodes = .*/num_episodes = ${NUM_EPISODES}/" $SCRIPT_PATH
  sed -i.bak "s/^decay_rate = .*/decay_rate = ${DECAY_RATE}/" $SCRIPT_PATH

  # Run training
  echo "Starting training..."
  python3 $SCRIPT_PATH train

  # Run evaluation and save output
  echo "Starting evaluation..."
  # The python script waits for an Enter press. We pipe a newline to it.
  echo | python3 $SCRIPT_PATH > "${RESULTS_DIR}/results_${NUM_EPISODES}_${DECAY_RATE}.txt"

  # Move the generated plot and q-table to the results directory
  mv "rewards_plot.png" "${RESULTS_DIR}/rewards_plot_${NUM_EPISODES}_${DECAY_RATE}.png"
  mv "action_dist_${NUM_EPISODES}_${DECAY_RATE}.png" "${RESULTS_DIR}/action_dist_${NUM_EPISODES}_${DECAY_RATE}.png"
  mv "Q_table_${NUM_EPISODES}_${DECAY_RATE}.pickle" "${RESULTS_DIR}/Q_table_${NUM_EPISODES}_${DECAY_RATE}.pickle"


  echo "Experiment finished. Results saved to ${RESULTS_DIR}/results_${NUM_EPISODES}_${DECAY_RATE}.txt"
  echo ""
done

# Restore original file and clean up sed backup
mv ${SCRIPT_PATH}.orig $SCRIPT_PATH
rm ${SCRIPT_PATH}.bak

echo "All experiments completed!"
echo "You can find all outputs (text files, plots, and Q-tables) in the '${RESULTS_DIR}' directory."

