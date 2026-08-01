function sim = simulate_season_points(prob_win, prob_draw, prob_loss, actual_points_per_match)
    % Exact distribution of total season points implied by chances created.
    %
    % Each match contributes points 0 (loss), 1 (draw) or 3 (win) with the
    % match's W/D/L probabilities from the xG scoreline model. Matches are
    % assumed independent, so the season points PMF is the convolution of
    % the per-match point PMFs. This is exact - no Monte Carlo noise.

    prob_win = prob_win(:);
    prob_draw = prob_draw(:);
    prob_loss = prob_loss(:);
    actual_points_per_match = actual_points_per_match(:);

    num_matches = length(prob_win);

    if length(prob_draw) ~= num_matches || length(prob_loss) ~= num_matches ...
            || length(actual_points_per_match) ~= num_matches
        error('All per-match input vectors must have the same length.');
    end

    points_pmf = 1;

    for i = 1:num_matches
        % Index k of match_pmf corresponds to k-1 points: [0, 1, 2, 3].
        match_pmf = [prob_loss(i), prob_draw(i), 0, prob_win(i)];
        points_pmf = conv(points_pmf, match_pmf);
    end

    points_pmf(abs(points_pmf) < 1e-15) = 0;
    points_pmf = points_pmf / sum(points_pmf);

    points_grid = 0:(length(points_pmf) - 1);

    actual_points = sum(actual_points_per_match);

    % Percentile of the actual points total, with midpoint correction:
    % P(points < actual) + 0.5 * P(points == actual).
    below_mask = points_grid < actual_points;
    equal_mask = points_grid == actual_points;

    actual_percentile = 100 * (sum(points_pmf(below_mask)) ...
        + 0.5 * sum(points_pmf(equal_mask)));

    sim.NumMatches = num_matches;
    sim.PointsGrid = points_grid;
    sim.PointsPMF = points_pmf;
    sim.ActualPoints = actual_points;
    sim.ActualPercentile = actual_percentile;
    sim.MeanPoints = sum(points_grid .* points_pmf);
    sim.StdPoints = sqrt(sum(((points_grid - sim.MeanPoints) .^ 2) .* points_pmf));
end
