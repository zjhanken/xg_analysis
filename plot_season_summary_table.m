function plot_season_summary_table(season, output_folder)
    fig = figure( ...
        'Name', 'Season Summary Table', ...
        'Color', 'w', ...
        'Position', [100, 100, 1350, 780] ...
    );

    set(fig, 'InvertHardcopy', 'off');

    ax = axes(fig);
    set(ax, 'Color', 'w');
    axis(ax, 'off');
    xlim(ax, [0 1]);
    ylim(ax, [0 1]);
    hold(ax, 'on');

    title_text = sprintf('%s Season Summary', season.MainTeam);

    text(0.5, 0.94, title_text, ...
        'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'middle', ...
        'FontSize', 25, ...
        'FontWeight', 'bold', ...
        'Color', 'k');

    row_labels = strings(18, 1);
    values = strings(18, 1);

    row_labels(1) = "Matches";
    row_labels(2) = "Expected points";
    row_labels(3) = "Expected wins";
    row_labels(4) = "Expected draws";
    row_labels(5) = "Expected losses";

    row_labels(6) = "Actual wins";
    row_labels(7) = "Actual draws";
    row_labels(8) = "Actual losses";

    row_labels(9) = sprintf('%s total xG', season.MainTeam);
    row_labels(10) = "Opponent total xG";

    row_labels(11) = sprintf('%s actual goals', season.MainTeam);
    row_labels(12) = "Opponent actual goals";

    row_labels(13) = sprintf('%s xG/90 total', season.MainTeam);
    row_labels(14) = sprintf('%s xG/90 while winning', season.MainTeam);
    row_labels(15) = sprintf('%s xG/90 while drawing', season.MainTeam);
    row_labels(16) = sprintf('%s xG/90 while losing', season.MainTeam);

    row_labels(17) = "Opponent xG/90 total";
    row_labels(18) = "Minutes winning / drawing / losing";

    values(1) = sprintf('%d', season.NumMatches);
    values(2) = sprintf('%.2f', season.ExpectedPoints);
    values(3) = sprintf('%.2f', season.ExpectedWins);
    values(4) = sprintf('%.2f', season.ExpectedDraws);
    values(5) = sprintf('%.2f', season.ExpectedLosses);

    values(6) = sprintf('%d', season.ActualWins);
    values(7) = sprintf('%d', season.ActualDraws);
    values(8) = sprintf('%d', season.ActualLosses);

    values(9) = sprintf('%.2f', season.MainXG);
    values(10) = sprintf('%.2f', season.OpponentXG);

    values(11) = sprintf('%d', season.MainActualGoals);
    values(12) = sprintf('%d', season.OpponentActualGoals);

    values(13) = format_table_value(season.MainXG90_Total, "%.2f");
    values(14) = format_table_value(season.MainXG90_Winning, "%.2f");
    values(15) = format_table_value(season.MainXG90_Drawing, "%.2f");
    values(16) = format_table_value(season.MainXG90_Losing, "%.2f");

    values(17) = format_table_value(season.OpponentXG90_Total, "%.2f");

    values(18) = sprintf('%.1f / %.1f / %.1f', ...
        season.MainMinutes_Winning, ...
        season.MainMinutes_Drawing, ...
        season.MainMinutes_Losing);

    left_x = 0.08;
    mid_x = 0.66;
    table_top = 0.88;
    row_h = 0.043;
    table_w = 0.84;
    value_w = 0.26;

    num_rows = length(row_labels);

    for i = 1:num_rows
        y = table_top - (i - 1) * row_h;

        if mod(i, 2) == 1
            bg = [0.98 0.98 0.98];
        else
            bg = [1 1 1];
        end

        rectangle(ax, ...
            'Position', [left_x, y - row_h, table_w, row_h], ...
            'FaceColor', bg, ...
            'EdgeColor', [0.75 0.75 0.75], ...
            'LineWidth', 0.8);

        text(left_x + 0.02, y - row_h / 2, row_labels(i), ...
            'HorizontalAlignment', 'left', ...
            'VerticalAlignment', 'middle', ...
            'FontSize', 13, ...
            'Color', 'k');

        text(mid_x + value_w / 2, y - row_h / 2, values(i), ...
            'HorizontalAlignment', 'center', ...
            'VerticalAlignment', 'middle', ...
            'FontSize', 13, ...
            'FontWeight', 'bold', ...
            'Color', 'k');
    end

    line(ax, ...
        [mid_x mid_x], ...
        [table_top, table_top - row_h * num_rows], ...
        'Color', [0.25 0.25 0.25], ...
        'LineWidth', 1.1);

    rectangle(ax, ...
        'Position', [ ...
            left_x, ...
            table_top - row_h * num_rows, ...
            table_w, ...
            row_h * num_rows ...
        ], ...
        'FaceColor', 'none', ...
        'EdgeColor', [0.25 0.25 0.25], ...
        'LineWidth', 1.2);

    filename = sprintf('%s_season_summary_table.png', ...
        sanitize_filename(season.MainTeam));

    exportgraphics(fig, fullfile(output_folder, filename), ...
        'Resolution', 300, ...
        'BackgroundColor', 'white');

    close(fig);
end