function shots = sa_prepare_shot_table(rawT)
    % Standalone copy of prepare_shot_table for the season_analysis folder.

    required_cols = ["Team", "xG", "Minute", "Goal"];

    for c = required_cols
        if ~ismember(c, string(rawT.Properties.VariableNames))
            error('CSV is missing required column: %s', c);
        end
    end

    team = string(rawT.Team);
    xg = rawT.xG;
    minute = rawT.Minute;
    goal = rawT.Goal;

    if iscell(xg) || isstring(xg) || ischar(xg)
        xg = str2double(string(xg));
    end

    if iscell(minute) || isstring(minute) || ischar(minute)
        minute = str2double(string(minute));
    end

    if iscell(goal) || isstring(goal) || ischar(goal)
        goal = str2double(string(goal));
    end

    if any(ismissing(team)) || any(strlength(strtrim(team)) == 0)
        error('Team column contains blank values.');
    end

    if any(isnan(xg))
        error('xG column contains blank or non-numeric values.');
    end

    if any(isnan(minute))
        error('Minute column contains blank or non-numeric values.');
    end

    if any(isnan(goal))
        error('Goal column contains blank or non-numeric values.');
    end

    if any(goal ~= 0 & goal ~= 1)
        error('Goal column must contain only 0 or 1.');
    end

    if any(xg > 1)
        xg = xg / 100;
    end

    if any(xg < 0) || any(xg > 1)
        error('xG values must be between 0 and 1, or between 0 and 100 if using percentages.');
    end

    if any(minute < 0)
        error('Minute values must be non-negative.');
    end

    original_order = (1:height(rawT))';

    shots = table( ...
        team, ...
        xg, ...
        minute, ...
        goal, ...
        original_order, ...
        'VariableNames', {'Team', 'xG', 'Minute', 'Goal', 'OriginalOrder'} ...
    );

    shots = sortrows(shots, {'Minute', 'OriginalOrder'});
end
