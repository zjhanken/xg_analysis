function dist = sa_points_distribution(prob_win, prob_draw, prob_loss, actual_points_per_match)
    % Exact distribution of total season points implied by chances created:
    % convolution of the per-match {loss=0, draw=1, win=3} point PMFs.

    prob_win = prob_win(:);
    prob_draw = prob_draw(:);
    prob_loss = prob_loss(:);
    actual_points_per_match = actual_points_per_match(:);

    num_matches = length(prob_win);

    points_pmf = 1;

    for i = 1:num_matches
        match_pmf = [prob_loss(i), prob_draw(i), 0, prob_win(i)];
        points_pmf = conv(points_pmf, match_pmf);
    end

    points_pmf(abs(points_pmf) < 1e-15) = 0;
    points_pmf = points_pmf / sum(points_pmf);

    points_grid = 0:(length(points_pmf) - 1);

    actual_points = sum(actual_points_per_match);

    % Midpoint-corrected percentile: P(pts < actual) + 0.5 * P(pts == actual).
    below_mask = points_grid < actual_points;
    equal_mask = points_grid == actual_points;

    dist.NumMatches = num_matches;
    dist.PointsGrid = points_grid;
    dist.PointsPMF = points_pmf;
    dist.ActualPoints = actual_points;
    dist.ActualPercentile = 100 * (sum(points_pmf(below_mask)) ...
        + 0.5 * sum(points_pmf(equal_mask)));
    dist.MeanPoints = sum(points_grid .* points_pmf);
    dist.StdPoints = sqrt(sum(((points_grid - dist.MeanPoints) .^ 2) .* points_pmf));
end
