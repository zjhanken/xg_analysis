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

## 

