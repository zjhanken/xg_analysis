function la_plot_game_state_scatter(league_table, league_label, season_label, output_folder)
    % xG/90 while ahead (x) vs xG/90 while level-or-behind (y), one point per
    % team.
    %
    % Quadrant meanings -- read the AXES, not intuition, because it is easy to
    % get these backwards:
    %
    %   top-right    high when ahead, high when level/behind
    %                -> creates in every game state
    %   top-left     LOW when ahead, high when level/behind
    %                -> stops creating once in front. This is the quadrant
    %                   that "shuts up shop once ahead" describes, and it is
    %                   the same set of teams as "only dangerous when chasing"
    %                   -- two phrasings of one behaviour, not two quadrants.
    %   bottom-right high when ahead, LOW when level/behind
    %                -> piles on once in front, but blunt when the game is
    %                   level or they are behind.
    %   bottom-left  low in both states
    %                -> creates little regardless of scoreline.
    %
    % IMPORTANT CAVEAT on the right-hand side: game state is not randomly
    % assigned. Being ahead correlates with (a) facing weaker opposition, and
    % (b) the opponent pushing up to chase, which opens space. So a high
    % xG/90-while-ahead partly measures who you were beating and how much room
    % they left you, not just intent. Bottom-right in particular is consistent
    % with "beats the teams it should beat, struggles against better sides" --
    % do not read it as a pure tactical choice.
    %
    % The y axis is "level OR behind" (calculate_game_state_metrics treats
    % drawing as drawing/losing for both teams), so it includes 0-0. That is
    % why the labels avoid saying "chasing", which implies trailing only.
    %
    % Reference lines are the LEAGUE MEDIAN of each axis, not zero, since
    % "high" and "low" only mean something relative to the rest of the
    % league in a given season.

    T = league_table(~isnan(league_table.XG90_Ahead) & ~isnan(league_table.XG90_DrawingLosing), :);

    if height(T) < 3
        warning('Fewer than 3 teams have both axes defined -- scatter needs more matches per team to be meaningful. Skipping.');
        return;
    end

    med_ahead = median(T.XG90_Ahead);
    med_drawing_losing = median(T.XG90_DrawingLosing);

    fig = figure('Name', 'League Game State Scatter', 'Color', 'w', 'Position', [100, 100, 1400, 1100]);
    set(fig, 'InvertHardcopy', 'off');

    hold on;

    % Per-team club colours. Plotted one at a time because each point needs
    % its own fill AND edge -- scatter's MarkerEdgeColor is scalar per call.
    % Every marker gets an explicit outline so that white/light kits
    % (Fulham, Tottenham, Leeds) stay visible on the white background.
    unknown_teams = strings(0, 1);

    for i = 1:height(T)
        [fill_rgb, edge_rgb] = la_team_colors(T.Team(i));

        if isequal(fill_rgb, [0.62 0.62 0.62])
            unknown_teams(end + 1) = T.Team(i); %#ok<AGROW>
        end

        scatter(T.XG90_Ahead(i), T.XG90_DrawingLosing(i), 130, fill_rgb, 'filled', ...
            'MarkerEdgeColor', edge_rgb, 'LineWidth', 1.4);
    end

    if ~isempty(unknown_teams)
        warning(['No club colour for: %s. Plotted grey -- add them to ' ...
                 'la_team_colors.m.'], strjoin(cellstr(unknown_teams), ', '));
    end

    % Labels stay black: club colour cannot uniquely identify a team (many
    % shades of red and blue in this league), so the text is the identifier.
    for i = 1:height(T)
        text(T.XG90_Ahead(i) + 0.03, T.XG90_DrawingLosing(i), T.Team(i), ...
            'FontSize', 10, 'Color', 'k');
    end

    xline(med_ahead, ':', 'Color', [0.4 0.4 0.4], 'LineWidth', 1.2);
    yline(med_drawing_losing, ':', 'Color', [0.4 0.4 0.4], 'LineWidth', 1.2);

    ax = gca;
    xrange = xlim(ax);
    yrange = ylim(ax);

    quadrant_font = 11;
    quadrant_color = [0.55 0.55 0.55];

    % Top-right: creates in both states.
    text(xrange(2), yrange(2), 'Creates in every game state', ...
        'HorizontalAlignment', 'right', 'VerticalAlignment', 'top', ...
        'FontSize', quadrant_font, 'Color', quadrant_color, 'FontAngle', 'italic');

    % Top-left: LOW while ahead, high while level/behind -- the genuine
    % "shuts up shop" / game-management quadrant.
    text(xrange(1), yrange(2), 'Eases off once ahead', ...
        'HorizontalAlignment', 'left', 'VerticalAlignment', 'top', ...
        'FontSize', quadrant_font, 'Color', quadrant_color, 'FontAngle', 'italic');

    % Bottom-right: HIGH while ahead, low while level/behind.
    text(xrange(2), yrange(1), 'Piles on with a lead, blunt when level/behind', ...
        'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom', ...
        'FontSize', quadrant_font, 'Color', quadrant_color, 'FontAngle', 'italic');

    % Bottom-left: low in both.
    text(xrange(1), yrange(1), 'Creates little in any state', ...
        'HorizontalAlignment', 'left', 'VerticalAlignment', 'bottom', ...
        'FontSize', quadrant_font, 'Color', quadrant_color, 'FontAngle', 'italic');

    xlabel('xG created per 90 while AHEAD', 'FontSize', 13, 'Color', 'k');
    ylabel('xG created per 90 while LEVEL OR BEHIND', 'FontSize', 13, 'Color', 'k');

    title(sprintf('%s %s: Chance Creation by Game State', league_label, season_label), ...
        'FontSize', 17, 'FontWeight', 'bold', 'Color', 'k');
    % Two lines: a single string this long overflows the figure width.
    subtitle({ ...
        'Dotted lines = league median', ...
        ['Caveat: leading correlates with weaker opponents and with opponents pushing up, ' ...
         'so the right-hand side is not pure intent']}, ...
        'FontSize', 11, 'Color', 'k');

    grid on;
    box off;
    set(gca, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'FontSize', 12, 'LineWidth', 1.1);

    filename = sprintf('%s_%s_game_state_scatter.png', ...
        regexprep(league_label, '[^A-Za-z0-9]+', '_'), regexprep(season_label, '[^A-Za-z0-9]+', '_'));

    exportgraphics(fig, fullfile(output_folder, filename), 'Resolution', 300, 'BackgroundColor', 'white');
    close(fig);
end
