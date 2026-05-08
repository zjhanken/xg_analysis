function team = analyze_team_xg(xg_input, team_name, max_goal_bucket)
    xg = xg_input;

    if any(xg > 1)
        xg = xg / 100;
    end

    if any(xg < 0) || any(xg > 1)
        error('All xG values must be between 0 and 1, or between 0 and 100 if using percentages.');
    end

    if max_goal_bucket < 0 || mod(max_goal_bucket, 1) ~= 0
        error('max_goal_bucket must be a non-negative integer.');
    end

    pmf = poisson_binomial_pmf(xg);

    num_shots = length(xg);
    goals = 0:num_shots;

    expected_goals = sum(xg);
    variance_goals = sum(xg .* (1 - xg));
    std_goals = sqrt(variance_goals);

    expected_abs_deviation = sum(abs(goals - expected_goals) .* pmf);

    if expected_goals > 0
        deviation_index_percent = 100 * expected_abs_deviation / expected_goals;
        volatility_percent = 100 * std_goals / expected_goals;
    else
        deviation_index_percent = 0;
        volatility_percent = 0;
    end

    rounded_xg_target = round(expected_goals);

    if rounded_xg_target <= num_shots
        rounded_xg_hit_rate = pmf(rounded_xg_target + 1);
    else
        rounded_xg_hit_rate = 0;
    end

    goal_bucket_probs = zeros(1, max_goal_bucket + 2);

    for k = 0:max_goal_bucket
        if k <= num_shots
            goal_bucket_probs(k + 1) = pmf(k + 1);
        else
            goal_bucket_probs(k + 1) = 0;
        end
    end

    plus_prob = 1 - sum(goal_bucket_probs(1:max_goal_bucket + 1));
    goal_bucket_probs(end) = plus_prob;

    goal_bucket_labels = strings(1, max_goal_bucket + 2);

    for k = 0:max_goal_bucket
        goal_bucket_labels(k + 1) = string(k);
    end

    goal_bucket_labels(end) = sprintf('%d+', max_goal_bucket + 1);

    team.Name = string(team_name);
    team.XGValues = xg;
    team.TotalXG = expected_goals;
    team.Variance = variance_goals;
    team.StdDev = std_goals;
    team.ExpectedAbsDeviation = expected_abs_deviation;
    team.DeviationIndexPercent = deviation_index_percent;
    team.VolatilityPercent = volatility_percent;
    team.RoundedXGTarget = rounded_xg_target;
    team.RoundedXGHitRate = rounded_xg_hit_rate;
    team.MaxGoalBucket = max_goal_bucket;
    team.GoalBucketProbs = goal_bucket_probs;
    team.GoalBucketLabels = goal_bucket_labels;
    team.PMF = pmf;
end
