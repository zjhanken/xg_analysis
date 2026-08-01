function sa_plot_luck_ranking(team_label, T, output_folder)
    % Every match ranked by points luck (actual points - xPoints).
    % Right side: results better than the chances deserved. Left: worse.

    luck = T.ActualPoints - T.XPoints;

    [luck_sorted, order] = sort(luck, 'ascend');
    labels_sorted = T.Label(order);
    results_sorted = T.Result(order);

    win_color = [0.15 0.55 0.30];
    draw_color = [0.55 0.55 0.55];
    loss_color = [0.90 0.25 0.20];

    num_matches = height(T);
    y = 1:num_matches;

    fig = figure('Name', 'Luck Ranking', 'Color', 'w', 'Position', [100, 100, 1300, 950]);
    set(fig, 'InvertHardcopy', 'off');

    hold on;

    for i = 1:num_matches
        switch results_sorted(i)
            case "W"
                c = win_color;
            case "D"
                c = draw_color;
            otherwise
                c = loss_color;
        end

        barh(y(i), luck_sorted(i), 0.7, 'FaceColor', c, 'EdgeColor', 'none');
    end

    xline(0, '-', 'Color', 'k', 'LineWidth', 1);

    yticks(y);
    yticklabels(labels_sorted);
    ylim([0.3, num_matches + 0.7]);

    xlabel('Actual points - xPoints', 'FontSize', 13, 'Color', 'k');

    title(sprintf('%s Match Luck Ranking', team_label), ...
        'FontSize', 18, 'FontWeight', 'bold', 'Color', 'k');
    subtitle('Color = actual result (green win, gray draw, red loss)', ...
        'FontSize', 12, 'Color', 'k');

    grid on;
    box off;
    set(gca, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'FontSize', 11, 'LineWidth', 1.1);

    filename = sprintf('%s_luck_ranking.png', sa_sanitize_filename(team_label));
    exportgraphics(fig, fullfile(output_folder, filename), ...
        'Resolution', 300, 'BackgroundColor', 'white');
    close(fig);
end
