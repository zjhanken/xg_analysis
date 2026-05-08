function max_goal_bucket = choose_auto_max_goal_bucket(teamA_xg, teamB_xg, threshold)
    % Chooses a shared max goal bucket for both teams.
    % For each team, finds the highest exact goal count with probability
    % greater than threshold, then uses the larger value for both teams.

    if nargin < 3
        threshold = 0.005;
    end

    if any(teamA_xg > 1)
        teamA_xg = teamA_xg / 100;
    end

    if any(teamB_xg > 1)
        teamB_xg = teamB_xg / 100;
    end

    pmfA = poisson_binomial_pmf(teamA_xg);
    pmfB = poisson_binomial_pmf(teamB_xg);

    maxA = highest_goal_above_threshold(pmfA, threshold);
    maxB = highest_goal_above_threshold(pmfB, threshold);

    max_goal_bucket = max(maxA, maxB);
end

function max_goal = highest_goal_above_threshold(pmf, threshold)
    % pmf(k+1) = probability of exactly k goals.

    goals = 0:(length(pmf) - 1);
    valid_goals = goals(pmf > threshold);

    if isempty(valid_goals)
        max_goal = 0;
    else
        max_goal = max(valid_goals);
    end
end
