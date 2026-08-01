function timeline = calculate_win_probability_timeline(shots, teamA_name, teamB_name, match_length_minutes)
    % Minute-by-minute P(win/draw/loss) at full time, given the score so far
    % and the xG of the shots still to come.
    %
    % Hindsight model: "remaining chances" are the shots that were actually
    % taken later in the match, not a forecast of shot generation. At t=0 the
    % probabilities equal the pre-match values from analyze_match; at full
    % time they collapse to 1 for the actual result class.
    %
    % Also ranks every shot by its xPoints swing: the difference in the
    % shooting team's expected points between scoring and missing that shot,
    % holding the rest of the match fixed.

    num_shots = height(shots);

    is_team_a = shots.Team == teamA_name;
    is_team_b = shots.Team == teamB_name;

    if any(~is_team_a & ~is_team_b)
        error('Unknown team found in shots table.');
    end

    scoreA = 0;
    scoreB = 0;

    % Timeline sampled at t=0, before/after every shot, and full time.
    num_points = 2 * num_shots + 2;

    minutes = zeros(num_points, 1);
    prob_a_win = zeros(num_points, 1);
    prob_draw = zeros(num_points, 1);
    prob_b_win = zeros(num_points, 1);

    swing_minute = zeros(num_shots, 1);
    swing_team = strings(num_shots, 1);
    swing_xg = zeros(num_shots, 1);
    swing_goal = zeros(num_shots, 1);
    swing_xpoints = zeros(num_shots, 1);
    prob_a_win_before = zeros(num_shots, 1);
    prob_a_win_after = zeros(num_shots, 1);

    % t = 0: all shots remaining, score 0-0.
    remaining_a = shots.xG(is_team_a);
    remaining_b = shots.xG(is_team_b);

    [pW, pD, pL] = local_outcome_probs(0, 0, remaining_a, remaining_b);

    minutes(1) = 0;
    prob_a_win(1) = pW;
    prob_draw(1) = pD;
    prob_b_win(1) = pL;

    point_idx = 1;

    for i = 1:num_shots
        shot_minute = min(max(shots.Minute(i), 0), match_length_minutes);
        shot_xg = shots.xG(i);
        shot_goal = shots.Goal(i);
        shot_is_a = is_team_a(i);

        % Remaining shots strictly after this one, per team.
        future_mask = (1:num_shots)' > i;
        future_a = shots.xG(future_mask & is_team_a);
        future_b = shots.xG(future_mask & is_team_b);

        % Probabilities immediately before the shot (shot still pending).
        pending_a = future_a;
        pending_b = future_b;

        if shot_is_a
            pending_a = [shot_xg; pending_a];
        else
            pending_b = [shot_xg; pending_b];
        end

        [pW_before, pD_before, pL_before] = local_outcome_probs( ...
            scoreA, scoreB, pending_a, pending_b);

        point_idx = point_idx + 1;
        minutes(point_idx) = shot_minute;
        prob_a_win(point_idx) = pW_before;
        prob_draw(point_idx) = pD_before;
        prob_b_win(point_idx) = pL_before;

        % xPoints swing: outcome probabilities conditional on this shot
        % scoring vs missing, with the rest of the match fixed.
        if shot_is_a
            [pW_s, pD_s, ~] = local_outcome_probs(scoreA + 1, scoreB, future_a, future_b);
            [pW_m, pD_m, ~] = local_outcome_probs(scoreA, scoreB, future_a, future_b);
            xpoints_scored = 3 * pW_s + pD_s;
            xpoints_missed = 3 * pW_m + pD_m;
        else
            [~, pD_s, pL_s] = local_outcome_probs(scoreA, scoreB + 1, future_a, future_b);
            [~, pD_m, pL_m] = local_outcome_probs(scoreA, scoreB, future_a, future_b);
            xpoints_scored = 3 * pL_s + pD_s;
            xpoints_missed = 3 * pL_m + pD_m;
        end

        swing_minute(i) = shot_minute;

        if shot_is_a
            swing_team(i) = string(teamA_name);
        else
            swing_team(i) = string(teamB_name);
        end

        swing_xg(i) = shot_xg;
        swing_goal(i) = shot_goal;
        swing_xpoints(i) = xpoints_scored - xpoints_missed;
        prob_a_win_before(i) = pW_before;

        % Resolve the shot.
        if shot_goal == 1
            if shot_is_a
                scoreA = scoreA + 1;
            else
                scoreB = scoreB + 1;
            end
        end

        [pW_after, pD_after, pL_after] = local_outcome_probs( ...
            scoreA, scoreB, future_a, future_b);

        point_idx = point_idx + 1;
        minutes(point_idx) = shot_minute;
        prob_a_win(point_idx) = pW_after;
        prob_draw(point_idx) = pD_after;
        prob_b_win(point_idx) = pL_after;

        prob_a_win_after(i) = pW_after;
    end

    % Full time: no shots remaining, result is decided.
    [pW_ft, pD_ft, pL_ft] = local_outcome_probs(scoreA, scoreB, [], []);

    point_idx = point_idx + 1;
    minutes(point_idx) = match_length_minutes;
    prob_a_win(point_idx) = pW_ft;
    prob_draw(point_idx) = pD_ft;
    prob_b_win(point_idx) = pL_ft;

    shot_swings = table( ...
        (1:num_shots)', ...
        swing_minute, ...
        swing_team, ...
        swing_xg, ...
        swing_goal, ...
        swing_xpoints, ...
        prob_a_win_before, ...
        prob_a_win_after, ...
        'VariableNames', { ...
            'ShotIndex', ...
            'Minute', ...
            'Team', ...
            'xG', ...
            'Goal', ...
            'SwingXPoints', ...
            'ProbAWin_Before', ...
            'ProbAWin_After' ...
        } ...
    );

    shot_swings = sortrows(shot_swings, 'SwingXPoints', 'descend');

    timeline.Minute = minutes;
    timeline.ProbAWin = prob_a_win;
    timeline.ProbDraw = prob_draw;
    timeline.ProbBWin = prob_b_win;
    timeline.FinalScoreA = scoreA;
    timeline.FinalScoreB = scoreB;
    timeline.ShotSwings = shot_swings;
end


function [prob_a_win, prob_draw, prob_b_win] = local_outcome_probs(scoreA, scoreB, remaining_a_xg, remaining_b_xg)
    pmfA = poisson_binomial_pmf(remaining_a_xg);
    pmfB = poisson_binomial_pmf(remaining_b_xg);

    prob_a_win = 0;
    prob_draw = 0;
    prob_b_win = 0;

    for gA = 0:(length(pmfA) - 1)
        for gB = 0:(length(pmfB) - 1)
            p = pmfA(gA + 1) * pmfB(gB + 1);

            finalA = scoreA + gA;
            finalB = scoreB + gB;

            if finalA > finalB
                prob_a_win = prob_a_win + p;
            elseif finalA == finalB
                prob_draw = prob_draw + p;
            else
                prob_b_win = prob_b_win + p;
            end
        end
    end
end
