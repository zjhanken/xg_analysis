# xG Shot Analysis Project

The idea of this project is to compute a number of metrics that aren't immediately obvious when looking at an xG number. Two 0.5 xG chances yield a very different distribution of possible results to ten 0.1 xG chances, or a hundred 0.01 xG chances, even though all 3 scenarios have the same total xG and look the same on a rating app.



This code takes a csv link as input in xg\_main and computes the distribution of probabilities of each number of goals for each team. Based on these probabilities, it creates a couple visualizations to represent possible outcomes. Another interesting metric is xG/90 while drawing/losing, the idea is to not punish teams who choose to sit back after scoring their first goal. A team that generates 1 xG in 20 minutes, scores, and then sits back for the next 70 should not be represented as being the same as a team that created 1 xG despite being behind the entire game.

## CSV format

```csv
Team,xG,Minute,Goal
Arsenal,0.12,4,0
Liverpool,0.08,10,0
Arsenal,0.35,22,1
Liverpool,0.20,31,0
```

Notes:



* Goal is either 0 or 1 based on if the shot was scored.
* Make sure team names are the same
* Stoppage time not implemented yet, just say 45/90

## Run

Paste the csv link into xg\_main and run it. The code will create a folder with the visualizations and a csv

## Match outputs (xg\_main)

* Goal probability bars, scoreline heatmap, summary table (as before)
* **Win probability timeline**: minute-by-minute P(win/draw/loss) at full time, given the current score and the xG of the remaining shots. Note this is a hindsight model: "remaining chances" are the shots that were actually taken later, not a forecast. At minute 0 it matches the pre-match win probabilities; at full time it collapses to the actual result.
* **Pivotal chances** (pivotal\_chances.csv + console): every shot ranked by xPoints swing, i.e. the difference in the shooting team's expected points between scoring and missing that chance, holding the rest of the match fixed.

## Season outputs (xg\_season\_main)

* **Season points distribution**: exact distribution of total points implied by the chances created in every match (convolution of per-match win/draw/loss point distributions), with the actual points total marked and reported as a percentile. This is the headline "how much variance is in our results" chart.
* **Luck ledger**: cumulative (actual points − xPoints) and cumulative (goals − xG) for and against, match by match, showing when over/underperformance happened.
* **Result justice columns** in match\_by\_match\_summary.csv: probability of the actual result class, probability of a result at least as good, and at least as bad. The console prints the luckiest and unluckiest results of the season.

## 

