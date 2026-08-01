function m = sa_analyze_match(shots, main_name, opp_name, match_label, match_length_minutes, response_window_minutes, big_chance_xg)
    % Deep per-match analysis from the main team's perspective.
    % Everything downstream (plots, season aggregates, interesting numbers)
    % is derived from the struct this returns.

    is_main = shots.Team == main_name;

    xg_for_values = shots.xG(is_main);
    xg_against_values = shots.xG(~is_main);

    pmf_for = sa_poisson_binomial_pmf(xg_for_values);
    pmf_against = sa_poisson_binomial_pmf(xg_against_values);

    [prob_win, prob_draw, prob_loss] = sa_outcome_probs(0, 0, xg_for_values, xg_against_values);

    goals_for = sum(shots.Goal(is_main));
    goals_against = sum(shots.Goal(~is_main));

    if goals_for > goals_against
        actual_points = 3;
        result_char = "W";
        prob_actual = prob_win;
        prob_or_better = prob_win;
        prob_or_worse = 1;
    elseif goals_for == goals_against
        actual_points = 1;
        result_char = "D";
        prob_actual = prob_draw;
        prob_or_better = prob_win + prob_draw;
        prob_or_worse = prob_draw + prob_loss;
    else
        actual_points = 0;
        result_char = "L";
        prob_actual = prob_loss;
        prob_or_better = 1;
        prob_or_worse = prob_loss;
    end

    % ------------------------------------------------------------
    % Chronological walk: game-state splits, first goal, swings
    % ------------------------------------------------------------

    num_shots = height(shots);

    score_for = 0;
    score_against = 0;
    last_time = 0;

    minutes_state = struct('Winning', 0, 'Drawing', 0, 'Losing', 0);
    xg_for_state = struct('Winning', 0, 'Drawing', 0, 'Losing', 0);
    xg_against_state = struct('Winning', 0, 'Drawing', 0, 'Losing', 0);

    ever_winning = false;
    ever_losing = false;

    first_goal_team = "none";
    first_goal_minute = NaN;

    goal_minutes_for = [];
    goal_minutes_against = [];

    max_swing = 0;
    max_swing_minute = NaN;
    max_swing_team = "";
    max_swing_xg = NaN;
    max_swing_goal = NaN;

    for i = 1:num_shots
        shot_time = min(max(shots.Minute(i), 0), match_length_minutes);
        elapsed = max(shot_time - last_time, 0);

        state = local_state_name(score_for, score_against);
        minutes_state.(state) = minutes_state.(state) + elapsed;

        shot_xg = shots.xG(i);
        shot_goal = shots.Goal(i);
        shot_is_main = is_main(i);

        if shot_is_main
            xg_for_state.(state) = xg_for_state.(state) + shot_xg;
        else
            xg_against_state.(state) = xg_against_state.(state) + shot_xg;
        end

        % xPoints swing for this shot (scored vs missed, rest of match fixed).
        future_mask = (1:num_shots)' > i;
        future_for = shots.xG(future_mask & is_main);
        future_against = shots.xG(future_mask & ~is_main);

        if shot_is_main
            [pw_s, pd_s, ~] = sa_outcome_probs(score_for + 1, score_against, future_for, future_against);
            [pw_m, pd_m, ~] = sa_outcome_probs(score_for, score_against, future_for, future_against);
            swing = (3 * pw_s + pd_s) - (3 * pw_m + pd_m);
        else
            [~, pd_s, pl_s] = sa_outcome_probs(score_for, score_against + 1, future_for, future_against);
            [~, pd_m, pl_m] = sa_outcome_probs(score_for, score_against, future_for, future_against);
            swing = (3 * pl_s + pd_s) - (3 * pl_m + pd_m);
        end

        if swing > max_swing
            max_swing = swing;
            max_swing_minute = shot_time;
            max_swing_team = string(shots.Team(i));
            max_swing_xg = shot_xg;
            max_swing_goal = shot_goal;
        end

        if shot_goal == 1
            if first_goal_team == "none"
                if shot_is_main
                    first_goal_team = "for";
                else
                    first_goal_team = "against";
                end
                first_goal_minute = shot_time;
            end

            if shot_is_main
                score_for = score_for + 1;
                goal_minutes_for = [goal_minutes_for; shot_time];
            else
                score_against = score_against + 1;
                goal_minutes_against = [goal_minutes_against; shot_time];
            end
        end

        ever_winning = ever_winning || (score_for > score_against);
        ever_losing = ever_losing || (score_for < score_against);

        last_time = max(last_time, shot_time);
    end

    remaining = max(match_length_minutes - last_time, 0);
    state = local_state_name(score_for, score_against);
    minutes_state.(state) = minutes_state.(state) + remaining;

    % ------------------------------------------------------------
    % Response windows: xG in the N minutes after scoring / conceding
    % ------------------------------------------------------------

    resp_after_scoring = local_window_xg(shots, is_main, goal_minutes_for, ...
        response_window_minutes, match_length_minutes);
    resp_after_conceding = local_window_xg(shots, is_main, goal_minutes_against, ...
        response_window_minutes, match_length_minutes);

    % ------------------------------------------------------------
    % Chance concentration
    % ------------------------------------------------------------

    variance_for = sum(xg_for_values .* (1 - xg_for_values));

    if ~isempty(xg_for_values) && sum(xg_for_values) > 0
        variance_per_xg = variance_for / sum(xg_for_values);
        big_chance_share = sum(xg_for_values(xg_for_values >= big_chance_xg)) / sum(xg_for_values);
    else
        variance_per_xg = NaN;
        big_chance_share = NaN;
    end

    % ------------------------------------------------------------
    % Assemble
    % ------------------------------------------------------------

    m.Label = string(match_label);
    m.Opponent = string(opp_name);

    m.XGFor = sum(xg_for_values);
    m.XGAgainst = sum(xg_against_values);
    m.ShotsFor = length(xg_for_values);
    m.ShotsAgainst = length(xg_against_values);
    m.GoalsFor = goals_for;
    m.GoalsAgainst = goals_against;

    m.PMFFor = pmf_for;
    m.PMFAgainst = pmf_against;

    m.ProbWin = prob_win;
    m.ProbDraw = prob_draw;
    m.ProbLoss = prob_loss;
    m.XPoints = 3 * prob_win + prob_draw;
    m.ActualPoints = actual_points;
    m.Result = result_char;

    m.ProbActualResultClass = prob_actual;
    m.ProbResultOrBetter = prob_or_better;
    m.ProbResultOrWorse = prob_or_worse;

    m.CleanSheetProb = pmf_against(1);
    m.FailToScoreProb = pmf_for(1);

    m.VarianceFor = variance_for;
    m.VariancePerXG = variance_per_xg;
    m.BigChanceShare = big_chance_share;
    m.BigChanceCount = sum(xg_for_values >= big_chance_xg);

    m.MinutesWinning = minutes_state.Winning;
    m.MinutesDrawing = minutes_state.Drawing;
    m.MinutesLosing = minutes_state.Losing;

    m.XGFor_Winning = xg_for_state.Winning;
    m.XGFor_Drawing = xg_for_state.Drawing;
    m.XGFor_Losing = xg_for_state.Losing;

    m.XGAgainst_Winning = xg_against_state.Winning;
    m.XGAgainst_Drawing = xg_against_state.Drawing;
    m.XGAgainst_Losing = xg_against_state.Losing;

    m.EverWinning = ever_winning;
    m.EverLosing = ever_losing;

    m.FirstGoal = first_goal_team;
    m.FirstGoalMinute = first_goal_minute;

    m.RespAfterScoring_XGFor = resp_after_scoring.XGFor;
    m.RespAfterScoring_XGAgainst = resp_after_scoring.XGAgainst;
    m.RespAfterScoring_Minutes = resp_after_scoring.Minutes;

    m.RespAfterConceding_XGFor = resp_after_conceding.XGFor;
    m.RespAfterConceding_XGAgainst = resp_after_conceding.XGAgainst;
    m.RespAfterConceding_Minutes = resp_after_conceding.Minutes;

    m.MaxSwing = max_swing;
    m.MaxSwingMinute = max_swing_minute;
    m.MaxSwingTeam = max_swing_team;
    m.MaxSwingXG = max_swing_xg;
    m.MaxSwingGoal = max_swing_goal;

    m.XGForValues = xg_for_values;
    m.XGAgainstValues = xg_against_values;
end


function state = local_state_name(score_for, score_against)
    if score_for > score_against
        state = 'Winning';
    elseif score_for == score_against
        state = 'Drawing';
    else
        state = 'Losing';
    end
end


function resp = local_window_xg(shots, is_main, trigger_minutes, window_minutes, match_length_minutes)
    % xG for/against inside the union of (t, t + window] intervals after
    % each trigger goal. Overlapping windows are merged so no time or shot
    % is counted twice.

    resp.XGFor = 0;
    resp.XGAgainst = 0;
    resp.Minutes = 0;

    if isempty(trigger_minutes)
        return;
    end

    starts = sort(trigger_minutes(:));
    ends = min(starts + window_minutes, match_length_minutes);

    % Merge overlapping intervals.
    merged_starts = starts(1);
    merged_ends = ends(1);

    for i = 2:length(starts)
        if starts(i) <= merged_ends(end)
            merged_ends(end) = max(merged_ends(end), ends(i));
        else
            merged_starts(end + 1) = starts(i); %#ok<AGROW>
            merged_ends(end + 1) = ends(i); %#ok<AGROW>
        end
    end

    resp.Minutes = sum(merged_ends - merged_starts);

    shot_minutes = min(max(shots.Minute, 0), match_length_minutes);

    in_window = false(height(shots), 1);

    for i = 1:length(merged_starts)
        in_window = in_window | ...
            (shot_minutes > merged_starts(i) & shot_minutes <= merged_ends(i));
    end

    resp.XGFor = sum(shots.xG(in_window & is_main));
    resp.XGAgainst = sum(shots.xG(in_window & ~is_main));
end
