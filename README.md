# Escape the Castle: Reinforcement Learning Game

**Escape the Castle** is an interactive grid-based survival game and Q-learning reinforcement learning project. You (or a trained AI agent) navigate a 7×7 castle grid to reach the exit while avoiding traps, managing health, and deciding whether to fight or hide from four patrolling guards.

Designed for both players who want to jump right into the game and beginners looking to understand how tabular Q-learning trains an autonomous agent from scratch. You do not need any machine learning background to play the interactive game.

<img width="1097" height="697" alt="Screenshot 2026-12-11 at 3 50 34 PM" src="https://github.com/user-attachments/assets/80d56fd6-4d82-4b50-a366-87f099443cf0" />


> **Note on the screenshot & grid view:** The full castle grid is **7×7** with zero-based coordinates from `(0,0)` to `(6,6)`. Depending on your view or fog-of-war / local observation visibility, only part of the board may be visible at a given moment.

---

## Getting Started

Follow these steps to set up and launch the project locally.

### Prerequisites
- Python 3.10–3.13 (supported range for `numpy==2.1.3`)
- `pip` package manager

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/shlok12343/Q_learning_project.git
   cd Q_learning_project
   ```

2. **Install the required packages:**
   ```bash
   python3 -m pip install -r requirements.txt
   ```

   > **Note for AI Training & Evaluation:** `requirements.txt` installs the packages needed to run the playable game (`pygame`, `gym`, `numpy`, `tqdm`). If you plan to train or evaluate the Q-learning agent, install the plotting and data analysis dependencies as well:
   > ```bash
   > python3 -m pip install matplotlib seaborn pandas
   > ```

3. **Launch the interactive game:**
   ```bash
   python3 code/vis_gym.py
   ```

---

## How to Play

### Objective

You spawn at a random starting tile inside a **7×7 castle grid** (zero-based coordinates from `(0,0)` to `(6,6)`). Your goal is to survive and reach the exit located at the bottom-right corner at coordinates **(6, 6)**.

### Game Symbols & Visuals

| Game Object | Appearance |
| --- | --- |
| **Player** | Turquoise circle |
| **Guards** | Burgundy squares |
| **Trap** | Orange triangle |
| **Healing station** | Dark green plus sign |
| **Exit** | Yellow goal tile |

### Environment & Gameplay Rules

- **Grid Coordinates:** The grid uses zero-based indexing, running from `(0,0)` to `(6,6)`. Only part of the board may be visible at once due to fog-of-war / limited visibility.
- **Guards (G1–G4):** Four guards patrol the castle and move randomly after each player action, unless the episode has already ended.
- **Fighting & Hiding:** Fighting and hiding are available when the player and a guard occupy the **same tile** (not merely adjacent tiles). A failed hiding attempt leads to a fight.
- **Traps:** Orange triangle tiles that penalize your score and reduce your health when triggered.
- **Healing Stations:** Dark green plus-sign tiles on the grid where you can restore health when available.
- **Health System:** Health progresses from **Full → Injured → Critical**. Reaching **Critical** ends the episode in defeat. Health is displayed as text in the right-side **Game State** panel rather than as a traditional health bar.

### Keyboard Controls

| Key | Action | Description |
| --- | --- | --- |
| **W / A / S / D** | Move | Move Up, Left, Down, or Right across the grid |
| **F** | Fight | Engage a guard on your tile in combat |
| **H** | Hide | Attempt to hide from a guard on your tile |
| **E** | Heal | Restore health when standing on an active healing tile |
| **Space** | Wait | Stay on your current tile for one turn |
| **R** | Restart | Reset the board and start a new episode |

---

## How the AI Works

In addition to manual play, this project implements a **Tabular Q-Learning** agent that learns how to escape the castle through trial and error.

- **Limited Perception (State Space):** Rather than seeing the entire 7×7 map at once, the agent perceives a **3×3 local observation window** centered on its current position, combined with its health and status indicators.
- **Action Space:** At every step, the agent chooses from the exact same actions available to a human player (Move Up/Down/Left/Right, Fight, Hide, Heal, or Wait).
- **Rewards:** The environment guides learning through numerical feedback defined in `code/mdp_gym.py`. Note that **penalties can accumulate**—for example, losing a fight while **Injured** can trigger both the fight penalty and the defeat penalty.

| Event | Reward / Penalty | Health Effect |
| --- | --- | --- |
| **Reach exit** | `+10,000` | Victory |
| **Win fight** | `+100` | No health loss |
| **Lose fight** | `−10` | Lose one health level |
| **Enter trap** | `−50` | Lose one health level |
| **Heal successfully** | `+50` | Restore one health level |
| **Defeat** | `−1,000` | Episode ends |
| **Invalid action** | `−5` | None |
| **Move out of bounds** | `−5` | None |

- **The Q-Table & Exploration:** The agent stores expected future rewards for every `(State, Action)` pair in a lookup table called a **Q-table**. Early in training, the agent explores randomly (high $\epsilon$). Over hundreds of thousands of episodes, $\epsilon$ decays, shifting the agent from random exploration to exploiting the highest-reward strategies it has discovered.

---

## Training and Evaluating the AI

You can train a new Q-learning agent from scratch, run evaluation to generate metrics and plots, or watch a pretrained model play. **Training** creates the Q-table and rewards graph, whereas **evaluation** runs test episodes to compute statistics and generate the action-distribution heatmap.

### Key Concepts: Episodes & Exploration

- **Episode:** One attempt at the game, ending when the agent wins, loses (reaches Critical health), or reaches the step limit.
- **Exploration:** Occasionally trying random actions rather than always choosing the action currently believed to be best, helping the agent discover effective strategies.

### Configuring Training Parameters

Training parameters are defined directly inside `code/Q_learning.py` (around lines 236–237, e.g., `num_episodes = 1000` and `decay_rate = 0.99`) rather than passed as command-line flags.

| Parameter | Increase It | Decrease It |
| --- | --- | --- |
| `num_episodes` | More experience for the agent, but longer training | Faster training, potentially less learning |
| `decay_rate` | Exploration decreases more slowly | Exploration decreases more quickly |

### Train a New Agent

```bash
python3 code/Q_learning.py train
```

- **Configuration:** Update `num_episodes` and `decay_rate` in `code/Q_learning.py` before running if you want to test different training lengths or exploration decay schedules.
- **Outputs:** Training saves the resulting Q-table file and the rewards plot (`rewards_plot_*.png`). The action-distribution heatmap is generated during **evaluation**, not during training.

### Generate the Action-Distribution Heatmap

1. Set `num_episodes = 100000` and `decay_rate = 0.99999` in `code/Q_learning.py`.
2. From the repository root, run evaluation without the graphical interface:
   ```bash
   python3 code/Q_learning.py
   ```
3. Press **Enter** at the Q-table confirmation prompt.
4. After the **10,000 evaluation episodes** finish, the script saves `action_dist_100000_0.99999.png`.

### Evaluate a Pretrained Agent (GUI)

The repository includes pretrained Q-tables across multiple training horizons (`1,000`, `10,000`, `100,000`, `1,000,000`, and `5,000,000` episodes). To watch the saved model run:

```bash
python3 code/Q_learning.py gui
```

> **Heads Up:** `Q_learning.py` loads the Q-table matching the episode count and decay rate configured in the script and executes **10,000 evaluation episodes**. Running this with the GUI enabled will take considerable time to complete.

---

## Training Results

### Learning Progression (100,000 Episodes)

<img width="1200" height="600" alt="rewards_plot_100000_0 99999" src="https://github.com/user-attachments/assets/7d67a709-b213-483b-9cf4-dd23a046f3b2" />

- **Axes:** The horizontal axis tracks training episodes from `0` to `100,000`; the vertical axis shows total cumulative reward per episode.
- **Trend:** While individual episode scores fluctuate due to random spawn locations and guard movements, the **100-episode running average** climbs steadily, converging toward **~9,500–10,000 reward**.
- **Takeaway:** A rising average reward confirms that the agent learns higher-returning policies over training episodes, though cumulative reward alone does not guarantee winning every map layout.

### Learned Behavior & Action Distribution

![Normalized action distribution across healing locations and guard encounters](action_dist_100000_0.99999.png)

- **What It Shows:** Generated during evaluation (using the `100,000`-episode, `0.99999` decay configuration to match the rewards plot above), this heatmap shows the proportion of actions selected across contexts including healing locations and encounters with guards **G1–G4**. Each row is normalized so values represent proportions rather than raw action counts.
- **Takeaway:** Inspecting each row's proportions directly shows how the evaluated policy distributes action choices across specific healing and guard contexts rather than acting uniformly at random.

---

## Troubleshooting & Project Files

### Common Issues

- **`ModuleNotFoundError` for `matplotlib`, `seaborn`, or `pandas`:** These libraries are required by `Q_learning.py` for generating evaluation plots and tables, but are not listed in `requirements.txt`. Install them via `python3 -m pip install matplotlib seaborn pandas`.
- **File Not Found during `gui` evaluation:** Ensure the episode count and epsilon decay variables in `code/Q_learning.py` match one of the existing pretrained Q-table filenames in your directory.
- **Slow Evaluation:** Because evaluation loops through 10,000 episodes by default, temporarily lower the evaluation episode count in `code/Q_learning.py` if you only want a quick visual demo.

### Repository Structure

| File / Folder | Purpose |
| --- | --- |
| `code/vis_gym.py` | Launches the interactive Pygame window for manual human gameplay. |
| `code/Q_learning.py` | Implements the tabular Q-learning training loop, evaluation runner, and plot generation. |
| `code/mdp_gym.py` | Defines the castle environment rules, state transitions, and reward/penalty logic. |
| `code/ReadMe.txt` | Original project notes and early design overview. |
| `requirements.txt` | Core Python dependencies needed to run the Pygame environment. |
| `rewards_plot_*.png` | Saved reward progression graphs generated after training runs. |
| `action_dist_*.png` | Saved normalized action-distribution heatmaps generated during evaluation runs. |

### Credits

- Created by **shlok12343** (`Q_learning_project`).
- Course feedback and guidance from **Professor Stephens** and peer reviewers.
