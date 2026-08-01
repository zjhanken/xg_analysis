function state_metrics = calculate_season_game_state_metrics(shots, teamA_name, teamB_name, match_length_minutes)
    scoreA = 0;
    scoreB = 0;

    last_time = 0;

    teamA_minutes_winning = 0;
    teamA_minutes_drawing = 0;
    teamA_minutes_losing = 0;

    teamB_minutes_winning = 0;
    teamB_minutes_drawing = 0;
    teamB_minutes_losing = 0;

    teamA_xg_winning = 0;
    teamA_xg_drawing = 0;
    teamA_xg_losing = 0;

    teamB_xg_winning = 0;
    teamB_xg_drawing = 0;
    teamB_xg_losing = 0;

    for i = 1:height(shots)
        shot_time = shots.Minute(i);

        time_for_interval = min(max(shot_time, 0), match_length_minutes);
        elapsed = time_for_interval - last_time;

        if elapsed < 0
            elapsed = 0;
        end

        % Add time since previous shot according to current score.
        if scoreA > scoreB
            teamA_minutes_winning = teamA_minutes_winning + elapsed;
            teamB_minutes_losing = teamB_minutes_losing + elapsed;
        elseif scoreA == scoreB
            teamA_minutes_drawing = teamA_minutes_drawing + elapsed;
            teamB_minutes_drawing = teamB_minutes_drawing + elapsed;
        else
            teamA_minutes_losing = teamA_minutes_losing + elapsed;
            teamB_minutes_winning = teamB_minutes_winning + elapsed;
        end

        % Classify shot xG by score BEFORE resolving the shot.
        shot_team = shots.Team(i);
        shot_xg = shots.xG(i);
        shot_goal = shots.Goal(i);

        if shot_team == teamA_name
            if scoreA > scoreB
                teamA_xg_winning = teamA_xg_winning + shot_xg;
            elseif scoreA == scoreB
                teamA_xg_drawing = teamA_xg_drawing + shot_xg;
            else
                teamA_xg_losing = teamA_xg_losing + shot_xg;
            end

            if shot_goal == 1
                scoreA = scoreA + 1;
            end

        elseif shot_team == teamB_name
            if scoreB > scoreA
                teamB_xg_winning = teamB_xg_winning + shot_xg;
            elseif scoreB == scoreA
                teamB_xg_drawing = teamB_xg_drawing + shot_xg;
            else
                teamB_xg_losing = teamB_xg_losing + shot_xg;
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

    if scoreA > scoreB
        teamA_minutes_winning = teamA_minutes_winning + remaining_time;
        teamB_minutes_losing = teamB_minutes_losing + remaining_time;
    elseif scoreA == scoreB
        teamA_minutes_drawing = teamA_minutes_drawing + remaining_time;
        teamB_minutes_drawing = teamB_minutes_drawing + remaining_time;
    else
        teamA_minutes_losing = teamA_minutes_losing + remaining_time;
        teamB_minutes_winning = teamB_minutes_winning + remaining_time;
    end

    state_metrics.FinalScoreA = scoreA;
    state_metrics.FinalScoreB = scoreB;

    state_metrics.TeamA_xG_Winning = teamA_xg_winning;
    state_metrics.TeamA_xG_Drawing = teamA_xg_drawing;
    state_metrics.TeamA_xG_Losing = teamA_xg_losing;

    state_metrics.TeamB_xG_Winning = teamB_xg_winning;
    state_metrics.TeamB_xG_Drawing = teamB_xg_drawing;
    state_metrics.TeamB_xG_Losing = teamB_xg_losing;

    state_metrics.TeamA_Minutes_Winning = teamA_minutes_winning;
    state_metrics.TeamA_Minutes_Drawing = teamA_minutes_drawing;
    state_metrics.TeamA_Minutes_Losing = teamA_minutes_losing;

    state_metrics.TeamB_Minutes_Winning = teamB_minutes_winning;
    state_metrics.TeamB_Minutes_Drawing = teamB_minutes_drawing;
    state_metrics.TeamB_Minutes_Losing = teamB_minutes_losing;

    state_metrics.TeamA_xG90_Winning = local_per90(teamA_xg_winning, teamA_minutes_winning);
    state_metrics.TeamA_xG90_Drawing = local_per90(teamA_xg_drawing, teamA_minutes_drawing);
    state_metrics.TeamA_xG90_Losing = local_per90(teamA_xg_losing, teamA_minutes_losing);

    state_metrics.TeamB_xG90_Winning = local_per90(teamB_xg_winning, teamB_minutes_winning);
    state_metrics.TeamB_xG90_Drawing = local_per90(teamB_xg_drawing, teamB_minutes_drawing);
    state_metrics.TeamB_xG90_Losing = local_per90(teamB_xg_losing, teamB_minutes_losing);
end


function value = local_per90(xg_value, minutes_value)
    if minutes_value <= 0
        value = NaN;
    else
        value = xg_value * 90 / minutes_value;
    end
end