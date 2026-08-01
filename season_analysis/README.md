# Full Season xG Analysis (standalone)

Self-contained season analysis toolkit. Everything here is prefixed `sa_` so it can coexist with
the parent repo on the MATLAB path; nothing outside this folder is required.

## Run

Open `run_season_analysis.m`, paste your published workbook link into `published_url`, and run.
Any published link for the workbook works (`.../pub?output=csv` or `.../pubhtml`) — the script
finds the workbook overview page itself.

Unlike the parent `xg_season_main.m`, you do **not** list per-sheet gid links. The script:

1. reads the published workbook page and discovers every sheet (name + gid) automatically,
2. downloads each sheet as CSV (columns `Team,xG,Minute,Goal`, one match per sheet),
3. auto-detects the main team (the one appearing in the most sheets),
4. skips sheets that don't feature the main team (e.g. example/template sheets) or fail validation.

Matches are processed in workbook tab order, which is treated as match order.

## Outputs (`outputs/`)

Plots:

| File | What it shows |
| --- | --- |
| `*_season_points_distribution.png` | Exact distribution of season points implied by chances created (convolution of per-match W/D/L point PMFs); actual total marked with its percentile. |
| `*_luck_ledger.png` | Cumulative points−xPoints and goals−xG for/against, match by match — *when* the luck happened. |
| `*_luck_ranking.png` | Every match ranked by points−xPoints; most robbed at the bottom, biggest heists at the top. |
| `*_match_dominance.png` | Per-match xG for (up, colored by result) vs against (down) with the xG-difference line. |
| `*_rolling_form.png` | Trailing 5-match average xG for/against — underlying form without finishing variance. |
| `*_game_state_profile.png` | xG/90 created **and conceded** while losing/drawing/winning, plus minutes in each state. |
| `*_shot_quality_profile.png` | Histogram of every shot's xG (taken vs faced) and per-match volume-vs-quality scatter with iso-xG contours. |
| `*_goal_count_profile.png` | Expected vs actual number of matches scoring/conceding 0,1,2,3,4+ goals (conceding 0 = clean sheets). |

CSVs: `match_table.csv` (every per-match metric) and `season_report.csv` (all aggregates).

Console report: record vs expected record, points percentile, clean sheets and failed-to-score vs
expectation, luckiest/unluckiest results, hottest/coldest finishing, most dominant non-win and
biggest smash-and-grab, game-state xG/90 table with chase elasticity, response xG in the 15 minutes
after scoring/conceding, first-goal splits, comeback/blown-lead counts, and the single most pivotal
shot of the season by xPoints swing.

## Method notes

- Goal distributions are exact Poisson-binomial PMFs over shot xG values (shots assumed
  independent — rebound sequences slightly inflate multi-goal tails).
- Game-state splits classify each shot by the score *before* it, and split minutes by score
  between consecutive shots; matches are treated as exactly 90 minutes.
- Response windows after goals are merged when they overlap, so no shot or minute is
  double-counted.
- xPoints swing for a shot = shooting team's expected points if it scores minus if it misses,
  holding all other shots fixed (hindsight model).
