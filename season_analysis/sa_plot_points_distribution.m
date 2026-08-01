function sa_plot_points_distribution(team_label, dist, output_folder)
    % Season points PMF from chances created, actual total highlighted.

    threshold = 0.001;

    points_grid = dist.PointsGrid;
    probs_percent = 100 * dist.PointsPMF;

    visible = points_grid(dist.PointsPMF >= threshold);

    if isempty(visible)
        min_pts = 0;
        max_pts = max(points_grid);
    else
        min_pts = min(visible);
        max_pts = max(visible);
    end

    min_pts = min(min_pts, dist.ActualPoints);
    max_pts = max(max_pts, dist.ActualPoints);

    selected_points = min_pts:max_pts;
    selected_probs = probs_percent(selected_points + 1);

    fig = figure('Name', 'Season Points Distribution', 'Color', 'w', ...
        'Position', [100, 100, 1500, 760]);
    set(fig, 'InvertHardcopy', 'off');

    b = bar(selected_points, selected_probs);
    b.FaceColor = [0.2 0.45 0.75];
    b.EdgeColor = 'none';

    hold on;

    actual_idx = find(selected_points == dist.ActualPoints, 1);

    if ~isempty(actual_idx)
        b2 = bar(dist.ActualPoints, selected_probs(actual_idx));
        b2.FaceColor = [0.90 0.25 0.20];
        b2.EdgeColor = 'none';
    end

    ylabel('Probability (%)', 'FontSize', 13, 'Color', 'k');
    xlabel(sprintf('Total points over %d matches', dist.NumMatches), ...
        'FontSize', 13, 'Color', 'k');

    title(sprintf('%s Season Points Distribution From Chances Created', team_label), ...
        'FontSize', 18, 'FontWeight', 'bold', 'Color', 'k');

    subtitle(sprintf('Actual: %d pts (percentile: %.1f) | Expected: %.2f pts | Std: %.2f', ...
        dist.ActualPoints, dist.ActualPercentile, dist.MeanPoints, dist.StdPoints), ...
        'FontSize', 13, 'Color', 'k');

    grid on;
    box off;
    set(gca, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'FontSize', 12, 'LineWidth', 1.1);

    max_value = max(selected_probs);

    if max_value > 0
        ylim([0 max_value * 1.25]);
    end

    xline(dist.ActualPoints, '--', sprintf('Actual: %d', dist.ActualPoints), ...
        'LineWidth', 2, 'Color', [0.90 0.25 0.20], ...
        'LabelVerticalAlignment', 'bottom', 'LabelHorizontalAlignment', 'center');

    xline(dist.MeanPoints, ':', sprintf('Expected: %.1f', dist.MeanPoints), ...
        'LineWidth', 2, 'Color', [0.2 0.45 0.75], ...
        'LabelVerticalAlignment', 'middle', 'LabelHorizontalAlignment', 'center');

    filename = sprintf('%s_season_points_distribution.png', sa_sanitize_filename(team_label));
    exportgraphics(fig, fullfile(output_folder, filename), ...
        'Resolution', 300, 'BackgroundColor', 'white');
    close(fig);
end
