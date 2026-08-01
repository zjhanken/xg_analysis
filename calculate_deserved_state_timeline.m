function timeline = calculate_deserved_state_timeline(shots, teamA_name, teamB_name, match_length_minutes)
    % P(each team is AHEAD AT THIS MOMENT) based only on the quality of the
    % chances created so far. Deliberately ignores which shots actually went
    % in -- this is the "who deserved to be in front" view.
    %
    % Contrast with calculate_win_probability_timeline, which answers a
    % different question: P(final result) given the real score plus the xG of
    % the shots still to come.
    %
    %   This function      t=0: 100% level (no chances yet)
    %                      t=FT: distribution implied by all chances
    %
    %   Win prob timeline  t=0: distribution implied by all chances
    %                      t=FT: collapses to the actual result
    %
    % So this chart ends where the win probability chart begins. Reading them
    % together is the point: the gap between "deserved" and "actual" is the
    % story.
    %
    % NOTE: because actual goals are ignored, a team that scored twice from
    % nothing will still show as "probably level" here. That is the intended
    % behaviour, but it means this is NOT a win probability chart and must
    % not be labelled as one.

    num_shots = height(shots);

    is_team_a = shots.Team == teamA_name;
    is_team_b = shots.Team == teamB_name;

    if any(~is_team_a & ~is_team_b)
        error('Unknown team found in shots table.');
    end

    % Goal-count distribution for chances taken SO FAR, built incrementally.
    % Starts as "0 goals with probability 1" for both teams.
    pmfA = 1;
    pmfB = 1;

    % Sampled at t=0, before/after every shot, and full time, so each chance
    % renders as a vertical step.
    num_points = 2 * num_shots + 2;

    minutes = zeros(num_points, 1);
    prob_a_ahead = zeros(num_points, 1);
    prob_level = zeros(num_points, 1);
    prob_b_ahead = zeros(num_points, 1);

    [pA, pL, pB] = local_state_probs(pmfA, pmfB);

    minutes(1) = 0;
    prob_a_ahead(1) = pA;
    prob_level(1) = pL;
    prob_b_ahead(1) = pB;

    point_idx = 1;

    for i = 1:num_shots
        shot_minute = min(max(shots.Minute(i), 0), match_length_minutes);
        shot_xg = shots.xG(i);

        % State immediately before this chance enters the model.
        point_idx = point_idx + 1;
        minutes(point_idx) = shot_minute;
        prob_a_ahead(point_idx) = pA;
        prob_level(point_idx) = pL;
        prob_b_ahead(point_idx) = pB;

        % Fold the chance in as one more Bernoulli trial for its team.
        if is_team_a(i)
            pmfA = conv(pmfA, [1 - shot_xg, shot_xg]);
        else
            pmfB = conv(pmfB, [1 - shot_xg, shot_xg]);
        end

        [pA, pL, pB] = local_state_probs(pmfA, pmfB);

        point_idx = point_idx + 1;
        minutes(point_idx) = shot_minute;
        prob_a_ahead(point_idx) = pA;
        prob_level(point_idx) = pL;
        prob_b_ahead(point_idx) = pB;
    end

    % Hold the final state out to full time.
    point_idx = point_idx + 1;
    minutes(point_idx) = match_length_minutes;
    prob_a_ahead(point_idx) = pA;
    prob_level(point_idx) = pL;
    prob_b_ahead(point_idx) = pB;

    timeline.Minute = minutes;
    timeline.ProbAAhead = prob_a_ahead;
    timeline.ProbLevel = prob_level;
    timeline.ProbBAhead = prob_b_ahead;

    % Final values = the full-match "deserved" distribution. These should
    % equal the pre-match numbers from analyze_match, and equal the t=0
    % values of the win probability timeline. Handy cross-check.
    timeline.FinalProbAAhead = pA;
    timeline.FinalProbLevel = pL;
    timeline.FinalProbBAhead = pB;

    % Share of the match each team spent as the side more likely to be ahead.
    timeline.MinutesAFavoured = local_time_favoured(minutes, prob_a_ahead, prob_b_ahead);
    timeline.MinutesBFavoured = local_time_favoured(minutes, prob_b_ahead, prob_a_ahead);
end


function [prob_a_ahead, prob_level, prob_b_ahead] = local_state_probs(pmfA, pmfB)
    prob_a_ahead = 0;
    prob_level = 0;
    prob_b_ahead = 0;

    for gA = 0:(length(pmfA) - 1)
        for gB = 0:(length(pmfB) - 1)
            p = pmfA(gA + 1) * pmfB(gB + 1);

            if gA > gB
                prob_a_ahead = prob_a_ahead + p;
            elseif gA == gB
                prob_level = prob_level + p;
            else
                prob_b_ahead = prob_b_ahead + p;
            end
        end
    end
end


function minutes_favoured = local_time_favoured(minutes, prob_self, prob_other)
    % Minutes during which this team was the more likely of the two to be
    % ahead on chances. Uses the value in force over each interval.
    minutes_favoured = 0;

    for i = 1:(length(minutes) - 1)
        span = minutes(i + 1) - minutes(i);

        if span > 0 && prob_self(i) > prob_other(i)
            minutes_favoured = minutes_favoured + span;
        end
    end
end
