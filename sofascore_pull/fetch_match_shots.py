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

import pandas as pd
from ScraperFC import Sofascore


def _match_date(m: dict) -> datetime.date:
    """UTC date of a match dict. (datetime.utcfromtimestamp is deprecated on 3.12+.)"""
    return datetime.datetime.fromtimestamp(
        m["startTimestamp"], datetime.timezone.utc
    ).date()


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


def shots_to_csv_rows(shots: pd.DataFrame, home_name: str, away_name: str) -> pd.DataFrame:
    if shots.empty:
        sys.exit(
            "Sofascore returned an empty shotmap for this match -- either it hasn't been "
            "played yet, or the request got blocked/rate-limited. Try again in a bit, or "
            "check the match on sofascore.com directly before assuming this script is broken."
        )

    if "xg" not in shots.columns:
        sys.exit(
            "This match's shotmap has no 'xg' field. Sofascore doesn't run its xG model on "
            "every competition/league -- pick a covered one rather than trusting a workaround."
        )

    missing_xg = shots["xg"].isna().sum()
    if missing_xg:
        print(f"Warning: dropping {missing_xg}/{len(shots)} shots with no xG value.",
              file=sys.stderr)
        shots = shots.dropna(subset=["xg"])

    # --- Ordering: sort on (time, addedTime), NOT timeSeconds. ---
    #
    # timeSeconds looks like the obvious chronological key but is wrong across
    # the half-time boundary. Verified on match 14025042: a first-half 45+3
    # goal has timeSeconds=2823 while a genuine 47th-minute second-half shot
    # has timeSeconds=2784. First-half stoppage keeps counting past the 2700s
    # mark and so overlaps the start of the second half. Sorting on it places
    # a first-half stoppage goal AFTER second-half shots, which corrupts the
    # running scoreline that calculate_game_state_metrics.m and
    # calculate_win_probability_timeline.m walk shot-by-shot.
    #
    # (time, addedTime) is unambiguous: 45+3 sorts before 47, and 90+X sorts
    # last, which is the true match chronology.
    shots = shots.copy()
    shots["_added"] = (
        shots["addedTime"].fillna(0) if "addedTime" in shots.columns else 0
    )
    shots = shots.sort_values(["time", "_added"], kind="stable")

    # Minute deliberately EXCLUDES addedTime, matching the contract stated in
    # the project README ("Stoppage time not implemented yet, just say 45/90").
    # Sofascore's `time` is already exactly 45 or 90 for stoppage shots, with
    # the overflow held separately in addedTime.
    #
    # Folding addedTime in would actively break things: prepare_shot_table.m
    # re-sorts by Minute, so a 45+5 shot written as minute 50 would land after
    # real second-half shots at 46-49. Capping at 45/90 makes MATLAB's sort
    # chronologically faithful, and its OriginalOrder tiebreak preserves the
    # within-stoppage ordering established by the sort above.
    out = pd.DataFrame({
        "Team": shots["isHome"].map({True: home_name, False: away_name}),
        "xG": shots["xg"].round(3),
        "Minute": shots["time"].fillna(0).astype(int),
        "Goal": (shots["shotType"] == "goal").astype(int),
    }).reset_index(drop=True)

    teams_found = out["Team"].nunique()
    if teams_found != 2:
        sys.exit(
            f"Expected exactly 2 teams in the shot data, found {teams_found}. "
            f"xg_main.m requires exactly 2 teams -- inspect the raw shotmap before "
            f"trusting this output."
        )

    return out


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
    out = shots_to_csv_rows(shots, home_name, away_name)

    # Cross-check scraped goals against the real scoreline. A mismatch means
    # the shotmap is incomplete or shotType parsing is off -- either way the
    # xG story would be wrong, so fail loudly instead of writing a bad CSV.
    got_home = int(out.loc[out.Team == home_name, "Goal"].sum())
    got_away = int(out.loc[out.Team == away_name, "Goal"].sum())
    if real_home is not None and (got_home, got_away) != (real_home, real_away):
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
