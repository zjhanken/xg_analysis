function plot_season_points_distribution(team_label, sim, output_folder, threshold)
    if nargin < 4
        threshold = 0.001;
    end

    points_grid = sim.PointsGrid;
    probs_percent = 100 * sim.PointsPMF;

    visible_points = points_grid(sim.PointsPMF >= threshold);

    if isempty(visible_points)
        min_pts = 0;
        max_pts = max(points_grid);
    else
        min_pts = min(visible_points);
        max_pts = max(visible_points);
    end

    % Always include the actual points marker in the displayed range.
    min_pts = min(min_pts, sim.ActualPoints);
    max_pts = max(max_pts, sim.ActualPoints);

    selected_points = min_pts:max_pts;
    selected_probs = probs_percent(selected_points + 1);

    fig = figure( ...
        'Name', 'Season Points Distribution', ...
        'Color', 'w', ...
        'Position', [100, 100, 1500, 760] ...
    );

    set(fig, 'InvertHardcopy', 'off');

    b = bar(selected_points, selected_probs);
    b.FaceColor = [0.2 0.45 0.75];
    b.EdgeColor = 'none';

    hold on;

    actual_idx = find(selected_points == sim.ActualPoints, 1);

    if ~isempty(actual_idx)
        b2 = bar(sim.ActualPoints, selected_probs(actual_idx));
        b2.FaceColor = [0.90 0.25 0.20];
        b2.EdgeColor = 'none';
    end

    ylabel('Probability (%)', 'FontSize', 13, 'Color', 'k');
    xlabel('Total points across selected matches', 'FontSize', 13, 'Color', 'k');

    title(sprintf('%s Season Points Distribution From Chances Created', team_label), ...
        'FontSize', 18, ...
        'FontWeight', 'bold', ...
        'Color', 'k');

    subtitle(sprintf('Actual: %d pts (percentile: %.1f) | Expected: %.2f pts | Std: %.2f', ...
        sim.ActualPoints, sim.ActualPercentile, sim.MeanPoints, sim.StdPoints), ...
        'FontSize', 13, ...
        'Color', 'k');

    grid on;
    box off;

    ax = gca;
    set(ax, ...
        'Color', 'w', ...
        'XColor', 'k', ...
        'YColor', 'k', ...
        'FontSize', 12, ...
        'LineWidth', 1.1);

    max_value = max(selected_probs);

    if max_value == 0
        ylim([0 1]);
        label_offset = 0.05;
    else
        ylim([0 max_value * 1.25]);
        label_offset = max_value * 0.025;
    end

    show_all_labels = length(selected_points) <= 35;

    for i = 1:length(selected_points)
        val = selected_probs(i);

        if show_all_labels || val >= 0.5 || selected_points(i) == sim.ActualPoints
            text(selected_points(i), val + label_offset, ...
                sprintf('%.1f%%', val), ...
                'HorizontalAlignment', 'center', ...
                'VerticalAlignment', 'bottom', ...
                'FontSize', 10, ...
                'FontWeight', 'bold', ...
                'Color', 'k');
        end
    end

    xline(sim.ActualPoints, '--', ...
        sprintf('Actual: %d', sim.ActualPoints), ...
        'LineWidth', 2, ...
        'Color', [0.90 0.25 0.20], ...
        'LabelVerticalAlignment', 'bottom', ...
        'LabelHorizontalAlignment', 'center');

    xline(sim.MeanPoints, ':', ...
        sprintf('Expected: %.1f', sim.MeanPoints), ...
        'LineWidth', 2, ...
        'Color', [0.2 0.45 0.75], ...
        'LabelVerticalAlignment', 'middle', ...
        'LabelHorizontalAlignment', 'center');

    filename = sprintf('%s_season_points_distribution.png', ...
        sanitize_filename(team_label));

    exportgraphics(fig, fullfile(output_folder, filename), ...
        'Resolution', 300, ...
        'BackgroundColor', 'white');

    close(fig);
end
