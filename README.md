

# Escape the Castle: Reinforcement Learning Game

**Escape the Castle** is an interactive grid-based survival game and Q-learning reinforcement learning project. You (or a trained AI agent) navigate a 7×7 castle grid to reach the exit while avoiding traps, managing health, and deciding whether to fight or hide from four patrolling guards.

Designed for both players who want to jump right into the game and beginners looking to understand how tabular Q-learning trains an autonomous agent from scratch.

<img width="330" height="343" alt="Screenshot 2026-11-26 at 9 29 15 PM" src="https://github.com/user-attachments/assets/a1bef400-fa00-4e0d-b41f-fb394cd44a90" />

---

## Getting Started

You do not need any machine learning background to play the interactive game. Follow these steps to set up and launch it locally.

### Prerequisites
* Python 3.8 or higher
* `pip` package manager

### Installation

1. **Clone the repository:**
   ```bash
   git clone [https://github.com/shlok12343/Q_learning_project.git](https://github.com/shlok12343/Q_learning_project.git)
   cd Q_learning_project

```

2. **Install the required packages:**
```bash
python3 -m pip install -r requirements.txt

```


> **Note for AI Training & Evaluation:** `requirements.txt` installs the packages needed to run the playable game (`pygame`, `gym`, `numpy`, `tqdm`). If you plan to train or evaluate the Q-learning agent, install the plotting and data analysis dependencies as well:
> ```bash
> python3 -m pip install matplotlib seaborn pandas
> 
> ```
> 
> 


3. **Launch the interactive game:**
```bash
python3 code/vis_gym.py

```



---

## How to Play

### Objective

You spawn at a random starting tile inside a **7×7 castle grid**. Your goal is to survive and reach the exit located at the bottom-right corner at coordinates **(6, 6)**.

### Environment & Hazards

* **Guards (G1–G4):** Four guards patrol the castle. Encountering a guard forces a tactical decision: fight, hide, or attempt to slip past.
* **Traps:** Hidden or hazardous tiles that penalize your health and score if triggered.
* **Healing Stations:** Specific tiles on the grid where you can restore health when available.

### Keyboard Controls

| Key | Action | Description |
| --- | --- | --- |
| **W / A / S / D** | Move | Move Up, Left, Down, or Right across the grid |
| **F** | Fight | Engage a guard in combat |
| **H** | Hide | Attempt to hide from a nearby guard |
| **E** | Heal | Restore health when standing on an active healing tile |
| **Space** | Wait | Stay on your current tile for one turn |
| **R** | Restart | Reset the board and start a new episode |

---

## How the AI Works

In addition to manual play, this project implements a **Tabular Q-Learning** agent that learns how to escape the castle through trial and error.

* **Limited Perception (State Space):** Rather than seeing the entire 7×7 map at once, the agent perceives a **3×3 local observation window** centered on its current position, combined with its health and status indicators.
* **Action Space:** At every step, the agent chooses from the exact same actions available to a human player (Move Up/Down/Left/Right, Fight, Hide, Heal, or Wait).
* **Rewards:** The environment guides learning through numerical feedback—awarding positive points for reaching the `(6, 6)` exit or surviving encounters, and applying negative penalties for taking trap damage, losing fights, or wasting turns.
* **The Q-Table & Exploration:** The agent stores expected future rewards for every `(State, Action)` pair in a lookup table called a **Q-table**. Early in training, the agent explores randomly (high $\epsilon$). Over hundreds of thousands of episodes, $\epsilon$ decays, shifting the agent from random exploration to exploiting the highest-reward strategies it has discovered.

---

## Training and Evaluating the AI

You can train a new Q-learning agent from scratch or watch one of the repository's pretrained models play.

### Train a New Agent

```bash
python3 code/Q_learning.py train

```

* **Configuration:** Training parameters are defined directly inside `code/Q_learning.py` rather than via command-line flags. By default, the script is configured for `1,000` episodes with an epsilon decay rate of `0.99`. To replicate the long-run benchmarks, update the episode count (e.g., `1000000`) and decay rate (`0.999999`) in the source file before running.
* **Outputs:** Training automatically saves the resulting Q-table file along with reward and action-distribution plots.

### Evaluate a Pretrained Agent

The repository includes pretrained Q-tables across multiple training horizons (`1,000`, `10,000`, `100,000`, `1,000,000`, and `5,000,000` episodes). To watch the saved model run:

```bash
python3 code/Q_learning.py gui

```

> **Heads Up:** `Q_learning.py` loads the Q-table matching the episode count and decay rate configured in the script and executes **10,000 evaluation episodes**. Running this with the GUI enabled will take considerable time to complete.

---

## Training Results

### Learning Progression (100,000 Episodes)

<img width="1200" height="600" alt="rewards_plot_100000_0 99999" src="https://github.com/user-attachments/assets/7d67a709-b213-483b-9cf4-dd23a046f3b2" />


* **Axes:** The horizontal axis tracks training episodes from `0` to `100,000`; the vertical axis shows total cumulative reward per episode.
* **Trend:** While individual episode scores fluctuate due to random spawn locations and guard movements, the **100-episode running average** climbs steadily, converging toward **~9,500–10,000 reward**.
* **Takeaway:** A rising average reward confirms that the agent successfully learns behaviors favored by the reward function (such as healing and avoiding traps), though a high reward score alone does not guarantee a 100% exit rate on every map layout.

### Learned Behavior & Action Distribution

* **What It Shows:** This heatmap visualizes how frequently the trained agent selects specific actions across key game contexts—such as standing on healing tiles or encountering individual guards (**G1–G4**).
* **Takeaway:** Rather than choosing actions uniformly at random, the fully trained policy develops distinct situational preferences, selectively triggering **Heal** on recovery tiles and choosing between **Fight** and **Hide** depending on the specific guard encounter.

---

## Troubleshooting & Project Files

### Common Issues

* **`ModuleNotFoundError` for `matplotlib`, `seaborn`, or `pandas`:** These libraries are required by `Q_learning.py` for generating evaluation plots and tables, but are not listed in `requirements.txt`. Install them via `python3 -m pip install matplotlib seaborn pandas`.
* **File Not Found during `gui` evaluation:** Ensure the episode count and epsilon decay variables at the top of `code/Q_learning.py` match one of the existing pretrained Q-table filenames in your directory.
* **Slow Evaluation:** Because evaluation loops through 10,000 episodes by default, temporarily lower the evaluation episode count in `code/Q_learning.py` if you only want a quick visual demo.

### Repository Structure

| File / Folder | Purpose |
| --- | --- |
| `code/vis_gym.py` | Launches the interactive Pygame window for manual human gameplay. |
| `code/Q_learning.py` | Implements the tabular Q-learning training loop, evaluation runner, and plot generation. |
| `code/ReadMe.txt` | Original project notes and early design overview. |
| `requirements.txt` | Core Python dependencies needed to run the Pygame environment. |
| `rewards_plot_*.png` | Saved reward progression graphs generated after training runs. |
| `action_dist_*.png` | Saved heatmaps showing the agent's action choices across game states. |
