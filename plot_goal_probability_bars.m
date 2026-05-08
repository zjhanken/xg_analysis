function plot_goal_probability_bars(teamA, teamB, output_folder)
    labels = categorical(teamA.GoalBucketLabels);
    labels = reordercats(labels, cellstr(teamA.GoalBucketLabels));

    values = [
        100 * teamA.GoalBucketProbs;
        100 * teamB.GoalBucketProbs
    ]';

    label_font_size = 13;
    axis_font_size = 13;
    title_font_size = 17;
    legend_font_size = 12;

    min_label_percent = 0.5;

    fig = figure( ...
        'Name', 'Goal Probability Bar Chart', ...
        'Color', [1 1 1], ...
        'InvertHardcopy', 'off', ...
        'Renderer', 'painters', ...
        'Position', [100, 100, 1450, 760] ...
    );

    b = bar(labels, values, 'grouped');

    % Keep bars fully opaque.
    for i = 1:length(b)
        b(i).FaceAlpha = 1;
        b(i).EdgeAlpha = 1;
    end

    ylh = ylabel('Probability (%)', 'FontSize', axis_font_size, 'Color', [0 0 0]);
    xlh = xlabel('Goals', 'FontSize', axis_font_size, 'Color', [0 0 0]);

    th = title(sprintf('%s vs %s Goal Probability Distribution', ...
        teamA.Name, teamB.Name), ...
        'FontSize', title_font_size, ...
        'FontWeight', 'bold', ...
        'Color', [0 0 0]);

    lgd = legend([teamA.Name, teamB.Name], ...
        'Location', 'northeast', ...
        'FontSize', legend_font_size, ...
        'TextColor', [0 0 0], ...
        'Color', [1 1 1], ...
        'EdgeColor', [0 0 0]);

    grid on;
    box off;

    ax = gca;
    ax.Color = [1 1 1];
    ax.FontSize = axis_font_size;
    ax.LineWidth = 1.1;
    ax.XColor = [0 0 0];
    ax.YColor = [0 0 0];
    ax.GridAlpha = 0.25;
    ax.MinorGridAlpha = 0.15;

    max_value = max(values, [], 'all');

    if max_value == 0
        ylim([0 1]);
        label_offset = 0.05;
    else
        ylim([0 max_value * 1.28]);
        label_offset = max_value * 0.03;
    end

    for team_idx = 1:2
        x_positions = b(team_idx).XEndPoints;
        y_values = b(team_idx).YEndPoints;

        for j = 1:length(y_values)
            val = y_values(j);

            if val >= min_label_percent
                text( ...
                    x_positions(j), ...
                    val + label_offset, ...
                    sprintf('%.1f%%', val), ...
                    'HorizontalAlignment', 'center', ...
                    'VerticalAlignment', 'bottom', ...
                    'FontSize', label_font_size, ...
                    'FontWeight', 'bold', ...
                    'Color', [0 0 0] ...
                );
            end
        end
    end

    filename = build_plot_filename(teamA.Name, teamB.Name, "goal_probability_distribution");
    exportgraphics(fig, fullfile(output_folder, filename), 'Resolution', 300, 'BackgroundColor', [1 1 1]);
    close(fig);
end
