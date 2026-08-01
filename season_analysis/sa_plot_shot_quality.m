function sa_plot_shot_quality(team_label, all_xg_for, all_xg_against, T, output_folder, big_chance_xg)
    % Chance quality profile: distribution of individual shot xG values, and
    % per-match volume vs quality (many small chances vs few big ones).

    fig = figure('Name', 'Shot Quality Profile', 'Color', 'w', 'Position', [100, 100, 1600, 760]);
    set(fig, 'InvertHardcopy', 'off');

    tl = tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
    title(tl, sprintf('%s Chance Quality Profile', team_label), ...
        'FontSize', 18, 'FontWeight', 'bold', 'Color', 'k');

    % ------------------------------------------------------------
    % Panel 1: histogram of individual shot xG values
    % ------------------------------------------------------------

    ax1 = nexttile(tl);

    edges = 0:0.05:1;

    histogram(ax1, all_xg_for, edges, 'FaceColor', [0.2 0.45 0.75], ...
        'EdgeColor', 'w', 'FaceAlpha', 0.75);
    hold(ax1, 'on');
    histogram(ax1, all_xg_against, edges, 'FaceColor', [0.90 0.25 0.20], ...
        'EdgeColor', 'w', 'FaceAlpha', 0.55);

    xline(ax1, big_chance_xg, '--', sprintf('big chance (%.2f+)', big_chance_xg), ...
        'LineWidth', 1.5, 'Color', [0.3 0.3 0.3], ...
        'LabelVerticalAlignment', 'top', 'LabelHorizontalAlignment', 'right');

    xlabel(ax1, 'Shot xG', 'FontSize', 13, 'Color', 'k');
    ylabel(ax1, 'Number of shots', 'FontSize', 13, 'Color', 'k');
    title(ax1, 'All shots, season', 'FontSize', 14, 'Color', 'k');

    legend(ax1, {'Taken', 'Faced'}, 'Location', 'northeast', ...
        'FontSize', 12, 'TextColor', 'k', 'Color', 'w', 'EdgeColor', 'k');

    grid(ax1, 'on');
    box(ax1, 'off');
    set(ax1, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'FontSize', 12, 'LineWidth', 1.1);

    % ------------------------------------------------------------
    % Panel 2: per-match shot volume vs average chance quality
    % ------------------------------------------------------------

    ax2 = nexttile(tl);
    hold(ax2, 'on');

    quality_per_match = T.XGFor ./ max(T.ShotsFor, 1);

    % Axis limits driven by the data, not the contours.
    max_shots = max(T.ShotsFor) + 3;
    max_quality = max(quality_per_match) * 1.35;

    % Iso-xG contours: shots * (xG/shot) = constant total xG.
    shots_axis = linspace(1, max_shots, 200);

    for total_xg = [0.5, 1, 1.5, 2, 3]
        quality = total_xg ./ shots_axis;
        plot(ax2, shots_axis, quality, ':', 'Color', [0.7 0.7 0.7], 'LineWidth', 1);

        % Label each curve where it crosses the top of the plot, or at the
        % right edge if it never reaches that high.
        label_y = max_quality * 0.95;
        label_x = total_xg / label_y;

        if label_x > max_shots - 1
            label_x = max_shots - 0.5;
            label_y = total_xg / label_x;
        end

        text(ax2, label_x, label_y, sprintf('%.1f xG', total_xg), ...
            'FontSize', 10, 'Color', [0.5 0.5 0.5], ...
            'HorizontalAlignment', 'center', 'BackgroundColor', 'w', ...
            'Clipping', 'on');
    end

    win_color = [0.15 0.55 0.30];
    draw_color = [0.55 0.55 0.55];
    loss_color = [0.90 0.25 0.20];

    colors = zeros(height(T), 3);
    colors(T.Result == "W", :) = repmat(win_color, sum(T.Result == "W"), 1);
    colors(T.Result == "D", :) = repmat(draw_color, sum(T.Result == "D"), 1);
    colors(T.Result == "L", :) = repmat(loss_color, sum(T.Result == "L"), 1);

    scatter(ax2, T.ShotsFor, quality_per_match, 70, colors, 'filled', ...
        'MarkerEdgeColor', 'k', 'LineWidth', 0.5);

    xlabel(ax2, 'Shots taken', 'FontSize', 13, 'Color', 'k');
    ylabel(ax2, 'Average xG per shot', 'FontSize', 13, 'Color', 'k');
    title(ax2, 'Per match: volume vs quality (dotted lines = equal total xG)', ...
        'FontSize', 14, 'Color', 'k');

    ph1 = scatter(ax2, NaN, NaN, 70, win_color, 'filled');
    ph2 = scatter(ax2, NaN, NaN, 70, draw_color, 'filled');
    ph3 = scatter(ax2, NaN, NaN, 70, loss_color, 'filled');
    legend(ax2, [ph1 ph2 ph3], {'Won', 'Drew', 'Lost'}, 'Location', 'northeast', ...
        'FontSize', 12, 'TextColor', 'k', 'Color', 'w', 'EdgeColor', 'k');

    grid(ax2, 'on');
    box(ax2, 'off');
    set(ax2, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'FontSize', 12, 'LineWidth', 1.1);
    xlim(ax2, [0, max_shots + 2]);
    ylim(ax2, [0, max_quality]);

    filename = sprintf('%s_shot_quality_profile.png', sa_sanitize_filename(team_label));
    exportgraphics(fig, fullfile(output_folder, filename), ...
        'Resolution', 300, 'BackgroundColor', 'white');
    close(fig);
end
