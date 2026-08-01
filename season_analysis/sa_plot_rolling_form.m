function sa_plot_rolling_form(team_label, T, output_folder, window)
    % Rolling-average xG for/against over the season: underlying form,
    % stripped of finishing variance.

    if nargin < 4
        window = 5;
    end

    x = T.MatchNumber;

    roll_for = movmean(T.XGFor, [window - 1, 0]);
    roll_against = movmean(T.XGAgainst, [window - 1, 0]);

    fig = figure('Name', 'Rolling Form', 'Color', 'w', 'Position', [100, 100, 1500, 760]);
    set(fig, 'InvertHardcopy', 'off');

    hold on;

    scatter(x, T.XGFor, 28, [0.2 0.45 0.75], 'filled', 'MarkerFaceAlpha', 0.3);
    scatter(x, T.XGAgainst, 28, [0.90 0.25 0.20], 'filled', 'MarkerFaceAlpha', 0.3);

    p1 = plot(x, roll_for, '-', 'LineWidth', 2.6, 'Color', [0.2 0.45 0.75]);
    p2 = plot(x, roll_against, '-', 'LineWidth', 2.6, 'Color', [0.90 0.25 0.20]);

    ylabel('xG per match', 'FontSize', 13, 'Color', 'k');
    xlabel('Match number', 'FontSize', 13, 'Color', 'k');

    title(sprintf('%s Rolling xG Form (trailing %d-match average)', team_label, window), ...
        'FontSize', 18, 'FontWeight', 'bold', 'Color', 'k');
    subtitle('Dots are individual matches; lines are the rolling average', ...
        'FontSize', 12, 'Color', 'k');

    legend([p1 p2], {'xG for', 'xG against'}, ...
        'Location', 'best', 'FontSize', 12, 'TextColor', 'k', 'Color', 'w', 'EdgeColor', 'k');

    grid on;
    box off;
    set(gca, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'FontSize', 12, 'LineWidth', 1.1);
    xlim([min(x) - 0.5, max(x) + 0.5]);

    filename = sprintf('%s_rolling_form.png', sa_sanitize_filename(team_label));
    exportgraphics(fig, fullfile(output_folder, filename), ...
        'Resolution', 300, 'BackgroundColor', 'white');
    close(fig);
end
