function plot_luck_ledger(team_label, match_rows, output_folder)
    % Cumulative over/underperformance vs expectation, match by match.
    %
    % Top panel: cumulative (actual points - expected points).
    % Bottom panel: cumulative (goals - xG) for and against.

    match_numbers = match_rows.MatchNumber;

    cum_points_luck = cumsum(match_rows.MainActualPoints - match_rows.MainExpectedPoints);
    cum_goals_for_luck = cumsum(match_rows.MainGoals - match_rows.MainXG);
    cum_goals_against_luck = cumsum(match_rows.OpponentGoals - match_rows.OpponentXG);

    fig = figure( ...
        'Name', 'Luck Ledger', ...
        'Color', 'w', ...
        'Position', [100, 100, 1500, 900] ...
    );

    set(fig, 'InvertHardcopy', 'off');

    tl = tiledlayout(fig, 2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');

    title(tl, sprintf('%s Luck Ledger', team_label), ...
        'FontSize', 18, ...
        'FontWeight', 'bold', ...
        'Color', 'k');

    % ------------------------------------------------------------
    % Points panel
    % ------------------------------------------------------------

    ax1 = nexttile(tl);

    plot(ax1, match_numbers, cum_points_luck, '-o', ...
        'LineWidth', 2, ...
        'MarkerSize', 5, ...
        'Color', [0.2 0.45 0.75], ...
        'MarkerFaceColor', [0.2 0.45 0.75]);

    yline(ax1, 0, '--', 'Color', [0.4 0.4 0.4], 'LineWidth', 1.2);

    ylabel(ax1, 'Cumulative points - xPoints', 'FontSize', 13, 'Color', 'k');
    title(ax1, 'Points vs Expected Points', 'FontSize', 14, 'Color', 'k');

    grid(ax1, 'on');
    box(ax1, 'off');
    set(ax1, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'FontSize', 12, 'LineWidth', 1.1);
    xticks(ax1, match_numbers);

    % ------------------------------------------------------------
    % Goals panel
    % ------------------------------------------------------------

    ax2 = nexttile(tl);

    plot(ax2, match_numbers, cum_goals_for_luck, '-o', ...
        'LineWidth', 2, ...
        'MarkerSize', 5, ...
        'Color', [0.15 0.55 0.30], ...
        'MarkerFaceColor', [0.15 0.55 0.30]);

    hold(ax2, 'on');

    plot(ax2, match_numbers, cum_goals_against_luck, '-o', ...
        'LineWidth', 2, ...
        'MarkerSize', 5, ...
        'Color', [0.90 0.25 0.20], ...
        'MarkerFaceColor', [0.90 0.25 0.20]);

    yline(ax2, 0, '--', 'Color', [0.4 0.4 0.4], 'LineWidth', 1.2);

    ylabel(ax2, 'Cumulative goals - xG', 'FontSize', 13, 'Color', 'k');
    xlabel(ax2, 'Match number', 'FontSize', 13, 'Color', 'k');
    title(ax2, 'Goals vs xG', 'FontSize', 14, 'Color', 'k');

    legend(ax2, {'Scored - xG (finishing luck)', 'Conceded - xG against (defensive luck)'}, ...
        'Location', 'best', ...
        'FontSize', 12, ...
        'TextColor', 'k', ...
        'Color', 'w', ...
        'EdgeColor', 'k');

    grid(ax2, 'on');
    box(ax2, 'off');
    set(ax2, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'FontSize', 12, 'LineWidth', 1.1);
    xticks(ax2, match_numbers);

    filename = sprintf('%s_luck_ledger.png', sanitize_filename(team_label));

    exportgraphics(fig, fullfile(output_folder, filename), ...
        'Resolution', 300, ...
        'BackgroundColor', 'white');

    close(fig);
end
