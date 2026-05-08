function plot_scoreline_heatmap(teamA, teamB, scoreline_matrix, max_goal_bucket, output_folder)
    max_show_A = min(max_goal_bucket, size(scoreline_matrix, 1) - 1);
    max_show_B = min(max_goal_bucket, size(scoreline_matrix, 2) - 1);

    matrix_to_show = scoreline_matrix(1:max_show_A + 1, 1:max_show_B + 1);
    matrix_to_show_percent = 100 * matrix_to_show;

    fig = figure( ...
        'Name', 'Scoreline Heatmap', ...
        'Color', [1 1 1], ...
        'InvertHardcopy', 'off', ...
        'Renderer', 'painters', ...
        'Position', [100, 100, 1050, 850] ...
    );

    imagesc(0:max_show_B, 0:max_show_A, matrix_to_show_percent);
    cb = colorbar;
    cb.Color = [0 0 0];
    cb.FontSize = 12;

    xlabel(sprintf('%s goals', teamB.Name), 'FontSize', 13, 'Color', [0 0 0]);
    ylabel(sprintf('%s goals', teamA.Name), 'FontSize', 13, 'Color', [0 0 0]);

    title(sprintf('%s vs %s Exact Scoreline Probability Heatmap', ...
        teamA.Name, teamB.Name), ...
        'FontSize', 17, ...
        'FontWeight', 'bold', ...
        'Color', [0 0 0]);

    ax = gca;
    ax.Color = [1 1 1];
    ax.XColor = [0 0 0];
    ax.YColor = [0 0 0];
    ax.FontSize = 13;
    ax.LineWidth = 1.1;
    ax.YDir = 'normal';

    xticks(0:max_show_B);
    yticks(0:max_show_A);

    max_cell_value = max(matrix_to_show_percent, [], 'all');

    for goalsA = 0:max_show_A
        for goalsB = 0:max_show_B
            val = matrix_to_show_percent(goalsA + 1, goalsB + 1);

            % Use white text on dark cells and black text on light cells.
            if max_cell_value > 0 && val > max_cell_value * 0.55
                txt_color = [1 1 1];
            else
                txt_color = [0 0 0];
            end

            text(goalsB, goalsA, sprintf('%.1f', val), ...
                'HorizontalAlignment', 'center', ...
                'VerticalAlignment', 'middle', ...
                'FontSize', 10, ...
                'FontWeight', 'bold', ...
                'Color', txt_color);
        end
    end

    filename = build_plot_filename(teamA.Name, teamB.Name, "scoreline_heatmap");
    exportgraphics(fig, fullfile(output_folder, filename), 'Resolution', 300, 'BackgroundColor', [1 1 1]);
    close(fig);
end
