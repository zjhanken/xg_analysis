function la_plot_luck_table(league_table, league_label, season_label, output_folder)
    % Every team ranked by actual points minus xPoints (season totals).
    % Right = results better than the chances deserved so far; left = worse.
    % This is the "deserved table" gap, not the table itself.

    T = sortrows(league_table, 'Luck', 'ascend');

    num_teams = height(T);
    y = 1:num_teams;

    fig = figure('Name', 'League Luck Table', 'Color', 'w', 'Position', [100, 100, 1300, 950]);
    set(fig, 'InvertHardcopy', 'off');

    hold on;

    for i = 1:num_teams
        if T.Luck(i) >= 0
            c = [0.15 0.55 0.30];
        else
            c = [0.90 0.25 0.20];
        end
        barh(y(i), T.Luck(i), 0.7, 'FaceColor', c, 'EdgeColor', 'none');
    end

    xline(0, '-', 'Color', 'k', 'LineWidth', 1);

    yticks(y);
    yticklabels(T.Team);
    ylim([0.3, num_teams + 0.7]);

    xlabel('Actual points - xPoints (season total)', 'FontSize', 13, 'Color', 'k');

    title(sprintf('%s %s: League Luck Table', league_label, season_label), ...
        'FontSize', 18, 'FontWeight', 'bold', 'Color', 'k');
    subtitle('Green = outperforming the chances created/allowed; red = underperforming', ...
        'FontSize', 12, 'Color', 'k');

    grid on;
    box off;
    set(gca, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'FontSize', 11, 'LineWidth', 1.1);

    filename = sprintf('%s_%s_luck_table.png', ...
        regexprep(league_label, '[^A-Za-z0-9]+', '_'), regexprep(season_label, '[^A-Za-z0-9]+', '_'));

    exportgraphics(fig, fullfile(output_folder, filename), 'Resolution', 300, 'BackgroundColor', 'white');
    close(fig);
end
