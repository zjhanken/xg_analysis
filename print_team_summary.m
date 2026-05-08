function print_team_summary(team)
    fprintf('\n============================================================\n');
    fprintf('%s SHOT PROFILE\n', team.Name);
    fprintf('============================================================\n');

    fprintf('Shot xG values:\n');
    fprintf('%.2f%% ', team.XGValues * 100);
    fprintf('\n\n');

    fprintf('Goal buckets: 0 through %d, then %d+\n', ...
        team.MaxGoalBucket, team.MaxGoalBucket + 1);

    fprintf('Total xG: %.4f\n', team.TotalXG);
    fprintf('Variance: %.4f\n', team.Variance);
    fprintf('Standard deviation: %.4f goals\n', team.StdDev);

    fprintf('\nDeviation metrics:\n');
    fprintf('Expected Absolute Deviation: %.4f goals\n', ...
        team.ExpectedAbsDeviation);
    fprintf('Deviation Index: %.2f%% of xG\n', ...
        team.DeviationIndexPercent);
    fprintf('Goal Volatility: %.2f%% of xG\n', ...
        team.VolatilityPercent);

    fprintf('\nRounded xG hit rate:\n');
    fprintf('Rounded xG target: %d goals\n', team.RoundedXGTarget);
    fprintf('Chance of scoring rounded xG: %.4f%%\n', ...
        100 * team.RoundedXGHitRate);

    fprintf('\nGoal probabilities:\n');

    for i = 1:length(team.GoalBucketLabels)
        fprintf('P(%s goals): %.4f%%\n', ...
            team.GoalBucketLabels(i), ...
            100 * team.GoalBucketProbs(i));
    end
end
