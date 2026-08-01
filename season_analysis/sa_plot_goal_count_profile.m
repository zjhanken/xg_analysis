function sa_plot_goal_count_profile(team_label, matches, T, output_folder)
    % Expected vs actual number of matches with 0, 1, 2, 3, 4+ goals,
    % scored and conceded. Expected counts come from summing each match's
    % exact goal PMF, so "we should blank about 6 times a season" is read
    % straight off the chart. Conceding-0 expected = expected clean sheets.

    max_bucket = 4;   % 0..3 exact, then 4+
    num_matches = length(matches);

    expected_for = zeros(1, max_bucket + 1);
    expected_against = zeros(1, max_bucket + 1);

    for i = 1:num_matches
        expected_for = expected_for + local_bucketize(matches{i}.PMFFor, max_bucket);
        expected_against = expected_against + local_bucketize(matches{i}.PMFAgainst, max_bucket);
    end

    actual_for = histcounts(min(T.GoalsFor, max_bucket), -0.5:1:(max_bucket + 0.5));
    actual_against = histcounts(min(T.GoalsAgainst, max_bucket), -0.5:1:(max_bucket + 0.5));

    labels = categorical(["0", "1", "2", "3", "4+"]);
    labels = reordercats(labels, {'0', '1', '2', '3', '4+'});

    fig = figure('Name', 'Goal Count Profile', 'Color', 'w', 'Position', [100, 100, 1600, 700]);
    set(fig, 'InvertHardcopy', 'off');

    tl = tiledlayout(fig, 1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
    title(tl, sprintf('%s Goals Per Match: Expected vs Actual (%d matches)', ...
        team_label, num_matches), ...
        'FontSize', 18, 'FontWeight', 'bold', 'Color', 'k');

    local_panel(nexttile(tl), labels, expected_for, actual_for, ...
        'Goals scored per match', [0.2 0.45 0.75]);
    local_panel(nexttile(tl), labels, expected_against, actual_against, ...
        'Goals conceded per match', [0.90 0.25 0.20]);

    filename = sprintf('%s_goal_count_profile.png', sa_sanitize_filename(team_label));
    exportgraphics(fig, fullfile(output_folder, filename), ...
        'Resolution', 300, 'BackgroundColor', 'white');
    close(fig);
end


function buckets = local_bucketize(pmf, max_bucket)
    buckets = zeros(1, max_bucket + 1);

    for k = 0:(length(pmf) - 1)
        idx = min(k, max_bucket) + 1;
        buckets(idx) = buckets(idx) + pmf(k + 1);
    end
end


function local_panel(ax, labels, expected_counts, actual_counts, panel_title, accent_color)
    b = bar(ax, labels, [expected_counts; actual_counts]', 'grouped');
    b(1).FaceColor = [0.7 0.72 0.76];
    b(1).EdgeColor = 'none';
    b(2).FaceColor = accent_color;
    b(2).EdgeColor = 'none';

    ylabel(ax, 'Matches', 'FontSize', 13, 'Color', 'k');
    title(ax, panel_title, 'FontSize', 14, 'Color', 'k');

    legend(ax, {'Expected (from xG)', 'Actual'}, 'Location', 'northeast', ...
        'FontSize', 12, 'TextColor', 'k', 'Color', 'w', 'EdgeColor', 'k');

    grid(ax, 'on');
    box(ax, 'off');
    set(ax, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'FontSize', 12, 'LineWidth', 1.1);

    max_value = max([expected_counts, actual_counts]);
    ylim(ax, [0, max_value * 1.25]);

    for series = 1:2
        xp = b(series).XEndPoints;
        yp = b(series).YEndPoints;

        for j = 1:length(yp)
            text(ax, xp(j), yp(j) + max_value * 0.03, sprintf('%.1f', yp(j)), ...
                'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', ...
                'FontSize', 10, 'FontWeight', 'bold', 'Color', 'k');
        end
    end
end
