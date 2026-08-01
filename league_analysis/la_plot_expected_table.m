function la_plot_expected_table(league_table, league_label, season_label, output_folder)
    % The league table as the chances deserved: teams ranked by xPoints
    % (expected points from the Poisson-binomial outcome probabilities of
    % every match) rather than by points actually won.
    %
    % Bars are xPoints. The black marker on each row is the team's ACTUAL
    % points, so the gap between bar end and marker is the same quantity the
    % luck table plots -- shown here in table order instead of ranked by luck.
    %
    % The arrow on the right is the position swing: where the team actually
    % finished minus where the chances say they should have. Positive/green
    % means they finished HIGHER than deserved.
    %
    % Caveat worth keeping in mind before posting this as "the real table":
    % actual league position uses goal difference (then goals scored) to
    % break ties on points. This ranks on points alone, so a team separated
    % from a rival only by GD may show a spurious 1-place swing. With 20
    % teams over a full season that is usually cosmetic, but it is not the
    % official tiebreak.

    T = sortrows(league_table, 'ExpectedPoints', 'descend');
    num_teams = height(T);

    % Actual finishing position, ranked on points alone (see caveat above).
    [~, actual_order] = sort(league_table.ActualPoints, 'descend');
    actual_pos = zeros(height(league_table), 1);
    actual_pos(actual_order) = 1:height(league_table);
    actual_pos_map = containers.Map(cellstr(league_table.Team), num2cell(actual_pos));

    % Rows plotted top-down: best xPoints at the top of the figure.
    y = num_teams:-1:1;

    fig = figure('Name', 'Expected League Table', 'Color', 'w', 'Position', [100, 100, 1350, 1050]);
    set(fig, 'InvertHardcopy', 'off');

    hold on;

    bar_color = [0.35 0.5 0.72];

    for i = 1:num_teams
        barh(y(i), T.ExpectedPoints(i), 0.62, 'FaceColor', bar_color, 'EdgeColor', 'none');
    end

    % Actual points marker per row. No legend for this: the subtitle already
    % names it, and a legend box lands on top of the bottom rows' annotations.
    scatter(T.ActualPoints, y, 46, [0.1 0.1 0.1], 'filled', 'd');

    % European / relegation reference lines, drawn BETWEEN rows.
    % Off-by-one is easy here: y(i) = num_teams - i + 1, so the boundary
    % below position p sits at y(p) - 0.5. The relegation line must sit above
    % position 18 (i.e. below 17) to enclose exactly the bottom three, so it
    % is y(num_teams - 2) + 0.5, not y(num_teams - 3) + 0.5 -- the latter
    % encloses four teams.
    if num_teams >= 8
        yline(y(4) - 0.5, '--', 'Top 4', 'Color', [0.15 0.5 0.3], 'LineWidth', 1.3, ...
            'FontSize', 10, 'LabelHorizontalAlignment', 'right', 'LabelVerticalAlignment', 'bottom');
        yline(y(num_teams - 2) + 0.5, '--', 'Relegation', 'Color', [0.8 0.2 0.15], 'LineWidth', 1.3, ...
            'FontSize', 10, 'LabelHorizontalAlignment', 'right', 'LabelVerticalAlignment', 'top');
    end

    xmax = max([T.ExpectedPoints; T.ActualPoints]) * 1.16;

    % Position swing annotation.
    for i = 1:num_teams
        team = char(T.Team(i));
        expected_pos = i;
        finished = actual_pos_map(team);
        swing = expected_pos - finished;   % positive => finished higher than deserved

        if swing > 0
            txt = sprintf('%d  (finished %d, deserved %d)', swing, finished, expected_pos);
            txt = ['+' txt];
            c = [0.15 0.55 0.30];
        elseif swing < 0
            txt = sprintf('%d  (finished %d, deserved %d)', swing, finished, expected_pos);
            c = [0.85 0.25 0.2];
        else
            txt = sprintf('=  (finished %d)', finished);
            c = [0.45 0.45 0.45];
        end

        text(xmax * 0.995, y(i), txt, 'HorizontalAlignment', 'right', ...
            'VerticalAlignment', 'middle', 'FontSize', 9.5, 'Color', c);
    end

    yticks(1:num_teams);
    yticklabels(flipud(T.Team));
    ylim([0.3, num_teams + 0.7]);
    xlim([0, xmax]);

    xlabel('Expected points (xPoints) from chances created and allowed', 'FontSize', 13, 'Color', 'k');

    title(sprintf('%s %s: Expected League Table', league_label, season_label), ...
        'FontSize', 18, 'FontWeight', 'bold', 'Color', 'k');
    subtitle('Ranked by xPoints, not actual points. Diamond = points actually won. Right column = places finished above/below deserved.', ...
        'FontSize', 11, 'Color', 'k');

    grid on;
    box off;
    set(gca, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'FontSize', 11, 'LineWidth', 1.1);

    filename = sprintf('%s_%s_expected_table.png', ...
        regexprep(league_label, '[^A-Za-z0-9]+', '_'), regexprep(season_label, '[^A-Za-z0-9]+', '_'));

    exportgraphics(fig, fullfile(output_folder, filename), 'Resolution', 300, 'BackgroundColor', 'white');
    close(fig);
end
