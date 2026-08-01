# xG Shot Analysis Project

The idea of this project is to compute a number of metrics that aren't immediately obvious when looking at an xG number. Two 0.5 xG chances yield a very different distribution of possible results to ten 0.1 xG chances, or a hundred 0.01 xG chances, even though all 3 scenarios have the same total xG and look the same on a rating app.



xg\_main pulls shot-by-shot xG straight from Sofascore (see Data source below) and computes the distribution of probabilities of each number of goals for each team. Based on these probabilities, it creates a couple visualizations to represent possible outcomes. Another interesting metric is xG/90 while drawing/losing, the idea is to not punish teams who choose to sit back after scoring their first goal. A team that generates 1 xG in 20 minutes, scores, and then sits back for the next 70 should not be represented as being the same as a team that created 1 xG despite being behind the entire game.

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

## Data source

Shot data comes from Sofascore, pulled by `sofascore_pull/fetch_match_shots.py`, which writes the CSV format above. This replaced manual entry into a published Google Sheet.

One-time setup:

```bash
pip install -r sofascore_pull/requirements.txt
```

The first run may be slow — the scraper drives a headless browser to get past Cloudflare, since plain requests to Sofascore's API get blocked.

Two things it handles that are easy to get wrong:

* **Minute excludes stoppage time**, matching the 45/90 convention above. Folding added time in would break things, because `prepare_shot_table` re-sorts by Minute — a 45+5 shot written as minute 50 would land after genuine second-half shots at 46-49.
* **Shots are ordered by (time, addedTime), not timeSeconds.** timeSeconds looks like the obvious chronological key but first-half stoppage keeps counting past the 2700s mark and overlaps the second half. In match 14025042 a 45+3 goal has timeSeconds=2823 while a real 47' shot has 2784, so sorting on it silently scrambles the running scoreline.

Caveat: this is an unofficial endpoint. It can rate-limit, change shape, or block without notice, and Sofascore does not run its xG model on every competition. Spot-check the printed per-team totals against sofascore.com before posting anything derived from them.

## Run

Set the match id at the top of xg\_main (from the Sofascore URL, `.../id:14025042` → `14025042`) and run it:

```matlab
match_id = 14025042;
fetch_from_sofascore = true;   % false = reuse the CSV on disk, no re-scrape
```

To find a match id by team instead:

```bash
python sofascore_pull/fetch_match_shots.py --league "England Premier League" \
    --season "25/26" --team Tottenham
```

League names must match ScraperFC's `comps.yaml` exactly — it's "England Premier League", not "Premier League".

The code creates a folder with the visualizations and a csv.

## Match outputs (xg\_main)

* Goal probability bars, scoreline heatmap, summary table (as before)
* **Win probability timeline**: minute-by-minute P(win/draw/loss) at full time, given the current score and the xG of the remaining shots. Note this is a hindsight model: "remaining chances" are the shots that were actually taken later, not a forecast. At minute 0 it matches the pre-match win probabilities; at full time it collapses to the actual result.
* **Pivotal chances** (pivotal\_chances.csv + console): every shot ranked by xPoints swing, i.e. the difference in the shooting team's expected points between scoring and missing that chance, holding the rest of the match fixed.
* **Deserved state timeline**: P(each team is ahead *at that moment*) based only on the chances created so far, ignoring who actually scored. Starts at 100% level and ends at the distribution implied by the full match — so it ends exactly where the win probability timeline starts. The two are mirror images and the gap between them is the story. Note this is a *deserved-state* chart, not a win probability chart: a team that scored twice from nothing still shows as probably level, by design.

## Season outputs (xg\_season\_main)

* **Season points distribution**: exact distribution of total points implied by the chances created in every match (convolution of per-match win/draw/loss point distributions), with the actual points total marked and reported as a percentile. This is the headline "how much variance is in our results" chart.
* **Luck ledger**: cumulative (actual points − xPoints) and cumulative (goals − xG) for and against, match by match, showing when over/underperformance happened.
* **Result justice columns** in match\_by\_match\_summary.csv: probability of the actual result class, probability of a result at least as good, and at least as bad. The console prints the luckiest and unluckiest results of the season.

## Next up

**Full season analysis on Sofascore data.** `xg_main` is on the Sofascore pipeline; `xg_season_main` and `season_analysis/` are still on the old Google Sheet path (`sa_discover_sheets`). Porting them needs a batch fetch — pull every match in a season in one pass and cache the results to disk, so re-running a plot doesn't re-hit the API. This is the gate on the charts below, and it also avoids getting rate-limited while iterating on visuals.

**Charts that need that season data:**

* **Game-state xG scatter, whole league** — xG/90 while ahead vs xG/90 while level-or-behind, one point per team. Note the quadrants are easy to get backwards: *low* creation while ahead (left side) is the "eases off once ahead" behaviour, while *high* creation while ahead with low creation when level (bottom right) is "piles on with a lead, blunt when level/behind". Caveat: leading correlates with weaker opponents and with opponents pushing up, so the right-hand side partly reflects who you were beating rather than pure intent.
* **Set-piece dependency** — the Sofascore shotmap tags each shot with a `situation` (set-piece, assisted, fast-break, regular). xG by situation per team is a direct read on coaching tendency.
* **League luck table** — `calculate_result_justice` already computes this per match; ranking all 20 teams by actual points minus xPoints is a short step from what exists.

**Available in the shotmap but not yet used:** `xgot` (expected goals on target). `xgot - xg` is finishing quality on the attacking side and keeper overperformance on the defending side. Works per-match, so it needs no new infrastructure.

## 

