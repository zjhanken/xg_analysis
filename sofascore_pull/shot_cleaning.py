"""
Shared shot-cleaning logic for Sofascore data pulls.

Used by both fetch_match_shots.py (single match) and fetch_season_shots.py
(batch, whole season). This lives in one place on purpose: the ordering bug
documented below was found by testing against a real match (14025042), and
if the fix only lived in one script, the other would quietly reintroduce it.
"""
import datetime

import pandas as pd


class ShotDataError(Exception):
    """A match's shot data can't be turned into a trustworthy CSV.

    Raised instead of sys.exit()-ing directly so batch callers (which need
    to log a bad match and move on to the next 379) can catch it, while the
    single-match CLI can still let it kill the process.
    """


def match_date(m: dict) -> datetime.date:
    """UTC date of a Sofascore match dict. (utcfromtimestamp is deprecated on 3.12+.)"""
    return datetime.datetime.fromtimestamp(
        m["startTimestamp"], datetime.timezone.utc
    ).date()


def clean_shots(shots: pd.DataFrame, home_name: str, away_name: str) -> pd.DataFrame:
    """Turn a raw scrape_match_shots() DataFrame into the Team,xG,Minute,Goal
    schema xg_main.m / xg_season_main.m expect. Raises ShotDataError on
    anything that would make the output untrustworthy rather than silently
    writing a bad CSV.
    """
    if shots.empty:
        raise ShotDataError(
            "Sofascore returned an empty shotmap -- either the match hasn't been played "
            "yet, or the request got blocked/rate-limited."
        )

    if "xg" not in shots.columns:
        raise ShotDataError(
            "No 'xg' field in this shotmap. Sofascore doesn't run its xG model on every "
            "competition/league."
        )

    # Missing xG needs different handling depending on whether the shot was a
    # goal. Verified against 4 real matches (14023971, 14025106, 14025247,
    # 14023976): each has exactly one shotType=='goal' row with xg=NaN
    # (likely own goals, which Sofascore doesn't run its xG model on since
    # they're not a created chance), and each was short by exactly that many
    # goals in the scraped-vs-real scoreline check. Across the 25/26 season
    # this affected 31/380 matches (8%) when such rows were simply dropped --
    # not noise, a real bug: dropping a NaN-xG GOAL silently deletes a real
    # goal from the scoreline, corrupting game-state tracking for that match.
    #
    # Fix: a missing-xG goal is kept and contributes 0 to the xG sum (does
    # not invent a number Sofascore itself didn't compute) but still counts
    # as the real goal event, preserving scoreline and chronology. A
    # missing-xG NON-goal is dropped as before -- it doesn't corrupt the
    # scoreline, only slightly undercounts total shot volume.
    is_goal = shots["shotType"] == "goal"
    missing_xg = shots["xg"].isna()

    drop_mask = missing_xg & ~is_goal
    if drop_mask.any():
        shots = shots.loc[~drop_mask].copy()
        missing_xg = missing_xg.loc[~drop_mask]
        is_goal = is_goal.loc[~drop_mask]

    if (missing_xg & is_goal).any():
        shots.loc[missing_xg & is_goal, "xg"] = 0.0

    if shots.empty:
        raise ShotDataError("No shots left after cleaning (every shot was a missing-xG non-goal).")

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
        raise ShotDataError(
            f"Expected exactly 2 teams in the shot data, found {teams_found}."
        )

    return out


def goal_mismatch(out: pd.DataFrame, home_name: str, away_name: str,
                   real_home, real_away):
    """Compare scraped goal counts against the real scoreline.

    Returns (got_home, got_away, mismatch: bool). A mismatch means the
    shotmap is incomplete or shotType parsing is off -- either way the xG
    story would be wrong. Own goals and penalty shootouts are not in the
    shotmap, which explains some gaps.
    """
    got_home = int(out.loc[out.Team == home_name, "Goal"].sum())
    got_away = int(out.loc[out.Team == away_name, "Goal"].sum())
    mismatch = real_home is not None and (got_home, got_away) != (real_home, real_away)
    return got_home, got_away, mismatch
