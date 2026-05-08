function state_metrics = calculate_game_state_metrics(shots, teamA_name, teamB_name, match_length_minutes)
    scoreA = 0;
    scoreB = 0;

    last_time = 0;

    teamA_minutes_drawing_losing = 0;
    teamB_minutes_drawing_losing = 0;

    teamA_minutes_ahead = 0;
    teamB_minutes_ahead = 0;

    teamA_xg_drawing_losing = 0;
    teamB_xg_drawing_losing = 0;

    teamA_xg_ahead = 0;
    teamB_xg_ahead = 0;

    for i = 1:height(shots)
        shot_time = shots.Minute(i);

        time_for_interval = min(max(shot_time, 0), match_length_minutes);
        elapsed = time_for_interval - last_time;

        if elapsed < 0
            elapsed = 0;
        end

        % Add time since previous shot according to current score.
        % Drawing counts as drawing/losing for both teams.
        if scoreA <= scoreB
            teamA_minutes_drawing_losing = teamA_minutes_drawing_losing + elapsed;
        else
            teamA_minutes_ahead = teamA_minutes_ahead + elapsed;
        end

        if scoreB <= scoreA
            teamB_minutes_drawing_losing = teamB_minutes_drawing_losing + elapsed;
        else
            teamB_minutes_ahead = teamB_minutes_ahead + elapsed;
        end

        % Classify shot xG by score BEFORE resolving the shot.
        shot_team = shots.Team(i);
        shot_xg = shots.xG(i);
        shot_goal = shots.Goal(i);

        if shot_team == teamA_name
            if scoreA <= scoreB
                teamA_xg_drawing_losing = teamA_xg_drawing_losing + shot_xg;
            else
                teamA_xg_ahead = teamA_xg_ahead + shot_xg;
            end

            if shot_goal == 1
                scoreA = scoreA + 1;
            end

        elseif shot_team == teamB_name
            if scoreB <= scoreA
                teamB_xg_drawing_losing = teamB_xg_drawing_losing + shot_xg;
            else
                teamB_xg_ahead = teamB_xg_ahead + shot_xg;
            end

            if shot_goal == 1
                scoreB = scoreB + 1;
            end

        else
            error('Unknown team found in shots table: %s', shot_team);
        end

        last_time = max(last_time, time_for_interval);
    end

    % Add remaining time after final shot to match end.
    remaining_time = match_length_minutes - last_time;

    if remaining_time < 0
        remaining_time = 0;
    end

    if scoreA <= scoreB
        teamA_minutes_drawing_losing = teamA_minutes_drawing_losing + remaining_time;
    else
        teamA_minutes_ahead = teamA_minutes_ahead + remaining_time;
    end

    if scoreB <= scoreA
        teamB_minutes_drawing_losing = teamB_minutes_drawing_losing + remaining_time;
    else
        teamB_minutes_ahead = teamB_minutes_ahead + remaining_time;
    end

    state_metrics.FinalScoreA = scoreA;
    state_metrics.FinalScoreB = scoreB;

    state_metrics.TeamA_xG_DrawingLosing = teamA_xg_drawing_losing;
    state_metrics.TeamB_xG_DrawingLosing = teamB_xg_drawing_losing;

    state_metrics.TeamA_Minutes_DrawingLosing = teamA_minutes_drawing_losing;
    state_metrics.TeamB_Minutes_DrawingLosing = teamB_minutes_drawing_losing;

    state_metrics.TeamA_xG90_DrawingLosing = per90(teamA_xg_drawing_losing, teamA_minutes_drawing_losing);
    state_metrics.TeamB_xG90_DrawingLosing = per90(teamB_xg_drawing_losing, teamB_minutes_drawing_losing);

    state_metrics.TeamA_xG_Ahead = teamA_xg_ahead;
    state_metrics.TeamB_xG_Ahead = teamB_xg_ahead;

    state_metrics.TeamA_Minutes_Ahead = teamA_minutes_ahead;
    state_metrics.TeamB_Minutes_Ahead = teamB_minutes_ahead;

    state_metrics.TeamA_xG90_Ahead = per90(teamA_xg_ahead, teamA_minutes_ahead);
    state_metrics.TeamB_xG90_Ahead = per90(teamB_xg_ahead, teamB_minutes_ahead);
end

function value = per90(xg_value, minutes_value)
    if minutes_value <= 0
        value = NaN;
    else
        value = xg_value * 90 / minutes_value;
    end
end
