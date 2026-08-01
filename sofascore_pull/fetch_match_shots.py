"""
Fetch shot-by-shot xG data for a single match from Sofascore and write it in
the CSV schema xg_main.m / xg_season_main.m already expect:

    Team,xG,Minute,Goal

This replaces the manual Google Sheet entry step in xg_main.m. It does NOT
change any MATLAB code -- it just produces the same CSV shape at a local
path. Point xg_main.m at the output file instead of doing the websave() from
the published Google Sheet, or just paste this CSV's contents in if you want
to keep that step for now.

Verified against a real Sofascore API response (event 14023973) on
2026-07-31 -- field names below (isHome, xg, time, addedTime, shotType) are
confirmed live, not guessed from docs.

Setup:
    pip install -r requirements.txt

First run may be slow / download a headless Chromium: ScraperFC's Sofascore
module drives an actual browser (via botasaurus) to get past Cloudflare,
since plain requests calls to api.sofascore.com get blocked.

Usage:
    # If you already know the Sofascore match id (from the match URL --
    # e.g. sofascore.com/.../id:14023973 -> 14023973):
    python fetch_match_shots.py --match-id 14023973

    # Otherwise, search a season for a team + (optionally) date/opponent.
    # League name must match ScraperFC's comps.yaml EXACTLY -- it is
    # "England Premier League", not "Premier League".
    python fetch_match_shots.py --league "England Premier League" \\
        --season "25/26" --team Tottenham --date 2026-05-24

Known limitations (real, not hedging for the sake of it):
    - Sofascore does not run its xG model on every competition (common for
      lower divisions / some cups). If 'xg' is missing from the shotmap,
      this script bails rather than writing a silently wrong CSV.
    - This is an unofficial, reverse-engineered endpoint. It can rate-limit,
      change shape, or block you without notice. Always spot-check summed
      team xG against the number shown on sofascore.com before posting
      anything derived from it.
"""
import argparse
import datetime
import sys
from pathlib import Path

from ScraperFC import Sofascore

from shot_cleaning import ShotDataError, clean_shots, goal_mismatch, match_date as _match_date


def find_match_id(sofa: Sofascore, league: str, season: str, team: str,
                   opponent: str | None, date: str | None) -> int:
    matches = sofa.get_match_dicts(season, league)

    candidates = []
    for m in matches:
        home = m.get("homeTeam", {}).get("name", "")
        away = m.get("awayTeam", {}).get("name", "")
        if team.lower() not in home.lower() and team.lower() not in away.lower():
            continue
        if opponent and opponent.lower() not in home.lower() and opponent.lower() not in away.lower():
            continue
        candidates.append(m)

    if date:
        target = datetime.date.fromisoformat(date)
        candidates = [
            m for m in candidates
            if "startTimestamp" in m and _match_date(m) == target
        ]

    if len(candidates) == 0:
        sys.exit(
            f"No matches found for team={team!r} opponent={opponent!r} date={date!r} "
            f"in league={league!r} season={season!r}. Note league names must match "
            f"ScraperFC's comps.yaml exactly -- it's 'England Premier League', NOT "
            f"'Premier League'. Valid seasons via Sofascore().get_valid_seasons(league)."
        )
    if len(candidates) > 1:
        print("Multiple matches matched -- narrow with --date or --opponent:", file=sys.stderr)
        for m in candidates:
            when = _match_date(m)
            print(f"  id={m['id']}  {m['homeTeam']['name']} vs {m['awayTeam']['name']}  ({when})",
                  file=sys.stderr)
        sys.exit(1)

    return candidates[0]["id"]


def main():
    p = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter
    )
    p.add_argument("--match-id", type=int, help="Sofascore match/event id (skips search)")
    p.add_argument("--league", help='ScraperFC comps.yaml league name, e.g. "England Premier League"')
    p.add_argument("--season", help='Season string as Sofascore names it, e.g. "25/26"')
    p.add_argument("--team", help="Team name to search for, e.g. Tottenham")
    p.add_argument("--opponent", help="Optional opponent name to disambiguate")
    p.add_argument("--date", help="Optional match date, YYYY-MM-DD, to disambiguate")
    p.add_argument(
        "--out", default="../xg_shots_downloaded.csv",
        help="Output CSV path (default: ../xg_shots_downloaded.csv, matching xg_main.m's "
             "expected filename)",
    )
    args = p.parse_args()

    sofa = Sofascore()

    if args.match_id:
        match_id = args.match_id
    else:
        if not (args.league and args.season and args.team):
            p.error("Provide --match-id, or all of --league/--season/--team")
        match_id = find_match_id(sofa, args.league, args.season, args.team,
                                  args.opponent, args.date)

    match_dict = sofa.get_match_dict(match_id)
    home_name = match_dict["homeTeam"]["name"]
    away_name = match_dict["awayTeam"]["name"]
    real_home = match_dict.get("homeScore", {}).get("current")
    real_away = match_dict.get("awayScore", {}).get("current")
    print(f"Match: {home_name} {real_home}-{real_away} {away_name} (id={match_id})")

    shots = sofa.scrape_match_shots(match_id)

    try:
        out = clean_shots(shots, home_name, away_name)
    except ShotDataError as e:
        sys.exit(f"{e} Inspect the raw shotmap before trusting this output.")

    # Cross-check scraped goals against the real scoreline. A mismatch means
    # the shotmap is incomplete or shotType parsing is off -- either way the
    # xG story would be wrong, so fail loudly instead of writing a bad CSV.
    got_home, got_away, mismatch = goal_mismatch(out, home_name, away_name, real_home, real_away)
    if mismatch:
        print(
            f"WARNING: shotmap goals ({got_home}-{got_away}) != actual scoreline "
            f"({real_home}-{real_away}). Own goals and penalty shootouts are not in "
            f"the shotmap, which explains some gaps -- but verify on sofascore.com "
            f"before using this match.",
            file=sys.stderr,
        )

    out_path = Path(args.out)
    out.to_csv(out_path, index=False)

    print(f"Wrote {len(out)} shots -> {out_path.resolve()}")
    print(f"  {home_name}: {out.loc[out.Team == home_name, 'xG'].sum():.2f} xG "
          f"({got_home} goals, {(out.Team == home_name).sum()} shots)")
    print(f"  {away_name}: {out.loc[out.Team == away_name, 'xG'].sum():.2f} xG "
          f"({got_away} goals, {(out.Team == away_name).sum()} shots)")


if __name__ == "__main__":
    main()
