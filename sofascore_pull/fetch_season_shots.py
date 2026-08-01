"""
Batch-fetch shot-by-shot xG for every finished match in a league season from
Sofascore, and cache it to disk. This is the prerequisite for anything
league-wide (game-state scatter across all teams, a league luck table, a
"deserved table" updated weekly) -- those need every team's matches, not one
match at a time via fetch_match_shots.py.

Designed around three constraints that matter for hitting an unofficial,
reverse-engineered API ~380 times:

1. Resumable. Re-running only fetches matches not already cached (or ones
   that previously failed). A full season is a lot of requests through a
   real headless browser (ScraperFC drives one to get past Cloudflare) --
   you do not want a network hiccup on match #350 to mean starting over.
   The manifest is written to disk after EVERY match, not just at the end,
   so a crash at #350 leaves the first 349 both scraped and recorded.
2. Polite. Sleeps between requests by default. This endpoint can rate-limit
   or block without notice; there is no ToS-blessed pace to follow, so this
   errs slow rather than fast.
3. Honest about partial failure. Every match's outcome (ok / no xG data /
   goal mismatch / error) is recorded in the manifest, not just silently
   dropped -- a league-wide chart built on a season with 40 silently-missing
   matches is worse than one that says so.

Output layout under --out-dir (default: sofascore_pull/season_cache/<league>_<season>/):
    matches/<match_id>_<home>_vs_<away>.csv   -- one shot-level CSV per match,
                                                  same Team,xG,Minute,Goal
                                                  schema as fetch_match_shots.py
    manifest.csv                              -- one row per match: id, teams,
                                                  date, real score, scraped
                                                  score, status, xG totals

Usage:
    python fetch_season_shots.py --league "England Premier League" --season "25/26"

    # Test on a handful of matches before committing to a full run:
    python fetch_season_shots.py --league "England Premier League" --season "25/26" --limit 5

    # Re-fetch matches that previously failed or are missing, skip the rest:
    python fetch_season_shots.py --league "England Premier League" --season "25/26"

    # Force re-fetching everything, including matches already cached ok:
    python fetch_season_shots.py --league "England Premier League" --season "25/26" --force
"""
import argparse
import sys
import time
from pathlib import Path

import pandas as pd
from ScraperFC import Sofascore

from shot_cleaning import ShotDataError, clean_shots, goal_mismatch, match_date


def sanitize(name: str) -> str:
    keep = "".join(c if c.isalnum() else "_" for c in name)
    while "__" in keep:
        keep = keep.replace("__", "_")
    return keep.strip("_")


def load_manifest(manifest_path: Path) -> pd.DataFrame:
    if manifest_path.exists():
        return pd.read_csv(manifest_path)
    return pd.DataFrame(columns=[
        "MatchId", "Date", "HomeTeam", "AwayTeam", "Status",
        "RealHomeGoals", "RealAwayGoals", "ScrapedHomeGoals", "ScrapedAwayGoals",
        "HomeXG", "AwayXG", "NumShots", "ShotFile", "Note",
    ])


def main():
    p = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter
    )
    p.add_argument("--league", required=True,
                    help='ScraperFC comps.yaml league name, e.g. "England Premier League"')
    p.add_argument("--season", required=True, help='Season string, e.g. "25/26"')
    p.add_argument("--out-dir", default=None,
                    help="Cache directory (default: season_cache/<league>_<season>/)")
    p.add_argument("--sleep", type=float, default=2.0,
                    help="Seconds to sleep between requests (default: 2.0). This is an "
                         "unofficial endpoint -- do not set this to 0 for a full-season run.")
    p.add_argument("--limit", type=int, default=None,
                    help="Only process the first N matches -- use this to test before "
                         "committing to a full run.")
    p.add_argument("--force", action="store_true",
                    help="Re-fetch matches even if already cached with status ok.")
    args = p.parse_args()

    if args.out_dir:
        out_dir = Path(args.out_dir)
    else:
        out_dir = Path(__file__).parent / "season_cache" / f"{sanitize(args.league)}_{sanitize(args.season)}"

    matches_dir = out_dir / "matches"
    matches_dir.mkdir(parents=True, exist_ok=True)
    manifest_path = out_dir / "manifest.csv"

    manifest = load_manifest(manifest_path)
    done_ids = set(manifest.loc[manifest.Status == "ok", "MatchId"]) if not args.force else set()

    sofa = Sofascore()

    print(f"Discovering matches: {args.league} {args.season} ...")
    all_matches = sofa.get_match_dicts(args.season, args.league)
    finished = [m for m in all_matches if m.get("status", {}).get("type") == "finished"]
    print(f"{len(all_matches)} total, {len(finished)} finished.")

    if args.limit:
        finished = finished[:args.limit]
        print(f"--limit set: processing first {len(finished)} finished matches.")

    to_fetch = [m for m in finished if m["id"] not in done_ids]
    print(f"{len(to_fetch)} to fetch ({len(finished) - len(to_fetch)} already cached ok).")

    manifest_rows = {int(row["MatchId"]): row.to_dict() for _, row in manifest.iterrows()}

    n_ok, n_fail = 0, 0

    for i, m in enumerate(to_fetch, 1):
        match_id = m["id"]
        home_name = m["homeTeam"]["name"]
        away_name = m["awayTeam"]["name"]
        real_home = m.get("homeScore", {}).get("current")
        real_away = m.get("awayScore", {}).get("current")
        try:
            date_str = str(match_date(m))
        except Exception:
            date_str = ""

        label = f"{home_name} vs {away_name}"
        print(f"[{i}/{len(to_fetch)}] {label} (id={match_id}) ...", end=" ", flush=True)

        row = {
            "MatchId": match_id, "Date": date_str, "HomeTeam": home_name, "AwayTeam": away_name,
            "Status": "error", "RealHomeGoals": real_home, "RealAwayGoals": real_away,
            "ScrapedHomeGoals": None, "ScrapedAwayGoals": None,
            "HomeXG": None, "AwayXG": None, "NumShots": None, "ShotFile": None, "Note": "",
        }

        try:
            shots = sofa.scrape_match_shots(match_id)
            out = clean_shots(shots, home_name, away_name)
            got_home, got_away, mismatch = goal_mismatch(out, home_name, away_name, real_home, real_away)

            shot_filename = f"{match_id}_{sanitize(home_name)}_vs_{sanitize(away_name)}.csv"
            out.to_csv(matches_dir / shot_filename, index=False)

            row.update({
                "Status": "goal_mismatch" if mismatch else "ok",
                "ScrapedHomeGoals": got_home, "ScrapedAwayGoals": got_away,
                "HomeXG": round(float(out.loc[out.Team == home_name, "xG"].sum()), 3),
                "AwayXG": round(float(out.loc[out.Team == away_name, "xG"].sum()), 3),
                "NumShots": len(out), "ShotFile": shot_filename,
                "Note": (f"scraped {got_home}-{got_away} vs real {real_home}-{real_away}"
                         if mismatch else ""),
            })
            print(row["Status"].upper())
            if row["Status"] == "ok":
                n_ok += 1
            else:
                n_fail += 1

        except ShotDataError as e:
            row["Note"] = str(e)
            print(f"SKIPPED ({e})")
            n_fail += 1
        except Exception as e:  # noqa: BLE001 -- batch run must not die on one bad match
            row["Note"] = f"{type(e).__name__}: {e}"
            print(f"ERROR ({type(e).__name__}: {e})")
            n_fail += 1

        manifest_rows[match_id] = row

        # Write after every match, not just at the end. A season is ~365
        # requests through a real browser -- if this process dies at #350,
        # the shot CSVs for the first 349 are already safe on disk, but
        # without this the manifest would still say 15 matches done, so a
        # restart would not know to skip them and would re-hit the API for
        # everything already fetched. Cheap: this file stays under 400 rows.
        pd.DataFrame(manifest_rows.values()).sort_values("Date").to_csv(manifest_path, index=False)

        if i < len(to_fetch):
            time.sleep(args.sleep)

    manifest = pd.DataFrame(manifest_rows.values()).sort_values("Date")

    print(f"\nDone. {n_ok} ok, {n_fail} not ok, this run. Manifest: {manifest_path.resolve()}")
    print(f"Season totals: {(manifest.Status == 'ok').sum()} ok / {len(manifest)} known matches.")
    if (manifest.Status != "ok").any():
        print("Non-ok matches:")
        print(manifest.loc[manifest.Status != "ok", ["MatchId", "HomeTeam", "AwayTeam", "Status", "Note"]]
              .to_string(index=False))


if __name__ == "__main__":
    main()
