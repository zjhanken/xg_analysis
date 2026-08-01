function sa_plot_game_state_profile(team_label, agg, output_folder)
    % xG/90 created and conceded in each game state, plus minutes share.
    % The "how do we play when ahead vs behind" chart, both sides of the ball.

    states = categorical(["Losing", "Drawing", "Winning"]);
    states = reordercats(states, {'Losing', 'Drawing', 'Winning'});

    xg90_for = [agg.XG90For_Losing, agg.XG90For_Drawing, agg.XG90For_Winning];
    xg90_against = [agg.XG90Against_Losing, agg.XG90Against_Drawing, agg.XG90Against_Winning];
    minutes = [agg.Minutes_Losing, agg.Minutes_Drawing, agg.Minutes_Winning];

    fig = figure('Name', 'Game State Profile', 'Color', 'w', 'Position', [100, 100, 1500, 760]);
    set(fig, 'InvertHardcopy', 'off');

    b = bar(states, [xg90_for; xg90_against]', 'grouped');
    b(1).FaceColor = [0.2 0.45 0.75];
    b(1).EdgeColor = 'none';
    b(2).FaceColor = [0.90 0.25 0.20];
    b(2).EdgeColor = 'none';

    ylabel('xG per 90 minutes in that state', 'FontSize', 13, 'Color', 'k');

    title(sprintf('%s Game State Profile', team_label), ...
        'FontSize', 18, 'FontWeight', 'bold', 'Color', 'k');

    subtitle(sprintf('Minutes spent: losing %.0f | drawing %.0f | winning %.0f', ...
        minutes(1), minutes(2), minutes(3)), ...
        'FontSize', 13, 'Color', 'k');

    legend({'xG created', 'xG conceded'}, ...
        'Location', 'northeast', 'FontSize', 12, 'TextColor', 'k', 'Color', 'w', 'EdgeColor', 'k');

    grid on;
    box off;
    set(gca, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'FontSize', 13, 'LineWidth', 1.1);

    all_vals = [xg90_for, xg90_against];
    max_value = max(all_vals(~isnan(all_vals)));

    if isempty(max_value) || max_value == 0
        ylim([0 1]);
        label_offset = 0.03;
    else
        ylim([0 max_value * 1.25]);
        label_offset = max_value * 0.03;
    end

    for series = 1:2
        xp = b(series).XEndPoints;
        yp = b(series).YEndPoints;

        for j = 1:length(yp)
            if ~isnan(yp(j))
                text(xp(j), yp(j) + label_offset, sprintf('%.2f', yp(j)), ...
                    'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', ...
                    'FontSize', 12, 'FontWeight', 'bold', 'Color', 'k');
            end
        end
    end

    filename = sprintf('%s_game_state_profile.png', sa_sanitize_filename(team_label));
    exportgraphics(fig, fullfile(output_folder, filename), ...
        'Resolution', 300, 'BackgroundColor', 'white');
    close(fig);
end
