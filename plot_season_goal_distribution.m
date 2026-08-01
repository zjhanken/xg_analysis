function plot_season_goal_distribution(team_label, pmf, actual_goals, output_folder, plot_type, threshold)
    if nargin < 6
        threshold = 0.005;
    end

    goals = 0:(length(pmf) - 1);
    probs_percent = 100 * pmf;

    visible_goals = goals(pmf >= threshold);

    if isempty(visible_goals)
        min_goal = 0;
        max_goal = min(length(pmf) - 1, actual_goals);
    else
        min_goal = min(visible_goals);
        max_goal = max(visible_goals);
    end

    % Always include the actual goals marker in the displayed range.
    min_goal = min(min_goal, actual_goals);
    max_goal = max(max_goal, actual_goals);

    selected_goals = min_goal:max_goal;
    selected_probs = probs_percent(selected_goals + 1);

    fig = figure( ...
        'Name', 'Season Goal Distribution', ...
        'Color', 'w', ...
        'Position', [100, 100, 1500, 760] ...
    );

    set(fig, 'InvertHardcopy', 'off');

    b = bar(selected_goals, selected_probs);
    b.FaceColor = [0.2 0.45 0.75];
    b.EdgeColor = 'none';

    hold on;

    actual_idx = find(selected_goals == actual_goals, 1);

    if ~isempty(actual_idx)
        b2 = bar(actual_goals, selected_probs(actual_idx));
        b2.FaceColor = [0.90 0.25 0.20];
        b2.EdgeColor = 'none';
    end

    ylabel('Probability (%)', 'FontSize', 13, 'Color', 'k');
    xlabel('Total goals across selected matches', 'FontSize', 13, 'Color', 'k');

    title(sprintf('%s Total Goals Distribution', team_label), ...
        'FontSize', 18, ...
        'FontWeight', 'bold', ...
        'Color', 'k');

    subtitle(sprintf('Actual total goals: %d', actual_goals), ...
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

    show_all_labels = length(selected_goals) <= 35;

    for i = 1:length(selected_goals)
        val = selected_probs(i);

        if show_all_labels || val >= 0.5 || selected_goals(i) == actual_goals
            text(selected_goals(i), val + label_offset, ...
                sprintf('%.1f%%', val), ...
                'HorizontalAlignment', 'center', ...
                'VerticalAlignment', 'bottom', ...
                'FontSize', 10, ...
                'FontWeight', 'bold', ...
                'Color', 'k');
        end
    end

    xline(actual_goals, '--', ...
        sprintf('Actual: %d', actual_goals), ...
        'LineWidth', 2, ...
        'Color', [0.90 0.25 0.20], ...
        'LabelVerticalAlignment', 'bottom', ...
        'LabelHorizontalAlignment', 'center');

    filename = sprintf('%s_%s.png', ...
        sanitize_filename(team_label), ...
        sanitize_filename(plot_type));

    exportgraphics(fig, fullfile(output_folder, filename), ...
        'Resolution', 300, ...
        'BackgroundColor', 'white');

    close(fig);
end