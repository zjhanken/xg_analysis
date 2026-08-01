function sa_plot_match_dominance(team_label, T, output_folder)
    % Per-match xG for (up) and against (down), bars colored by actual
    % result. Shows how often territorial dominance turned into results.

    num_matches = height(T);
    x = 1:num_matches;

    win_color = [0.15 0.55 0.30];
    draw_color = [0.55 0.55 0.55];
    loss_color = [0.90 0.25 0.20];

    fig = figure('Name', 'Match Dominance', 'Color', 'w', 'Position', [100, 100, 1700, 800]);
    set(fig, 'InvertHardcopy', 'off');

    hold on;

    for i = 1:num_matches
        switch T.Result(i)
            case "W"
                c = win_color;
            case "D"
                c = draw_color;
            otherwise
                c = loss_color;
        end

        bar(x(i), T.XGFor(i), 0.72, 'FaceColor', c, 'EdgeColor', 'none');
        bar(x(i), -T.XGAgainst(i), 0.72, 'FaceColor', [0.65 0.7 0.78], 'EdgeColor', 'none');
    end

    plot(x, T.XGFor - T.XGAgainst, '-k', 'LineWidth', 1.8);

    yline(0, '-', 'Color', 'k', 'LineWidth', 1);

    ylabel('xG for (up) / xG against (down)', 'FontSize', 13, 'Color', 'k');

    title(sprintf('%s Match-by-Match xG Dominance', team_label), ...
        'FontSize', 18, 'FontWeight', 'bold', 'Color', 'k');
    subtitle('Upward bar colored by result (green win, gray draw, red loss); black line = xG difference', ...
        'FontSize', 12, 'Color', 'k');

    xticks(x);
    xticklabels(T.Label);
    xtickangle(60);
    xlim([0.3, num_matches + 0.7]);

    grid on;
    box off;
    set(gca, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'FontSize', 11, 'LineWidth', 1.1);

    % Legend via invisible proxy bars.
    p1 = bar(NaN, NaN, 'FaceColor', win_color, 'EdgeColor', 'none');
    p2 = bar(NaN, NaN, 'FaceColor', draw_color, 'EdgeColor', 'none');
    p3 = bar(NaN, NaN, 'FaceColor', loss_color, 'EdgeColor', 'none');
    p4 = bar(NaN, NaN, 'FaceColor', [0.65 0.7 0.78], 'EdgeColor', 'none');

    legend([p1 p2 p3 p4], {'xG for (won)', 'xG for (drew)', 'xG for (lost)', 'xG against'}, ...
        'Location', 'northeast', 'FontSize', 12, 'TextColor', 'k', 'Color', 'w', 'EdgeColor', 'k');

    filename = sprintf('%s_match_dominance.png', sa_sanitize_filename(team_label));
    exportgraphics(fig, fullfile(output_folder, filename), ...
        'Resolution', 300, 'BackgroundColor', 'white');
    close(fig);
end
