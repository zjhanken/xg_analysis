clear; clc; close all;

% ============================================================
% MAIN CHARACTER TEAM
% Rename this manually.
% Must exactly match the team name used in the CSV files.
% ============================================================

main_team_name = "Spurs";

% ============================================================
% MATCH CSV LINKS
%
% Each link should point directly to a published CSV.
%
% Google Sheets:
% File -> Share -> Publish to web -> CSV
%
% Each CSV should have columns:
% Team,xG,Minute,Goal
% ============================================================
%{
match_csv_urls = [
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=655255382&single=true&output=csv"
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=1068368840&single=true&output=csv"
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=559442956&single=true&output=csv"
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=2000435136&single=true&output=csv"
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=1142548602&single=true&output=csv"
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=1169056064&single=true&output=csv"
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=1650693202&single=true&output=csv"
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=1559198450&single=true&output=csv"
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=1164245061&single=true&output=csv"
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=663741766&single=true&output=csv"
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=958936036&single=true&output=csv"
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=1769117466&single=true&output=csv"
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=1985295839&single=true&output=csv"
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=555301755&single=true&output=csv"
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=891160985&single=true&output=csv"
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=895754316&single=true&output=csv"
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=966247850&single=true&output=csv"
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=361122888&single=true&output=csv"
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=1923029123&single=true&output=csv"
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=2055604733&single=true&output=csv"
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=548837980&single=true&output=csv"
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=1117740846&single=true&output=csv"
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=1388039862&single=true&output=csv"
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=665926472&single=true&output=csv"
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=1959111918&single=true&output=csv"
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=851605754&single=true&output=csv"
];
%}

match_csv_urls = [
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=506319504&single=true&output=csv"
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=1553195329&single=true&output=csv"
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=1476454612&single=true&output=csv"
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=1926440740&single=true&output=csv"
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=1883309138&single=true&output=csv"
    "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?gid=1563784405&single=true&output=csv"
];
% ============================================================
% MATCH SETTINGS
% ============================================================

match_length_minutes = 90;

% For goal distribution charts:
% show exact goal bars where probability is >= this threshold.
% Actual goals are always included even if below threshold.
goal_distribution_threshold = 0.005;   % 0.5%

% ============================================================
% OUTPUT FOLDER
% ============================================================

output_root = "xg_season_outputs";

if ~exist(output_root, 'dir')
    mkdir(output_root);
end

download_folder = fullfile(output_root, "downloaded_match_csvs");

if ~exist(download_folder, 'dir')
    mkdir(download_folder);
end

% ============================================================
% SEASON ACCUMULATORS
% ============================================================

num_matches = length(match_csv_urls);

season_expected_points = 0;
season_expected_wins = 0;
season_expected_draws = 0;
season_expected_losses = 0;

season_actual_wins = 0;
season_actual_draws = 0;
season_actual_losses = 0;

season_main_xg = 0;
season_opponent_xg = 0;

season_main_actual_goals = 0;
season_opponent_actual_goals = 0;

season_main_all_xg_values = [];
season_opponent_all_xg_values = [];

season_main_minutes_total = 0;
season_main_minutes_winning = 0;
season_main_minutes_drawing = 0;
season_main_minutes_losing = 0;

season_main_xg_winning = 0;
season_main_xg_drawing = 0;
season_main_xg_losing = 0;

match_rows = [];

% ============================================================
% PROCESS EACH MATCH
% ============================================================

for match_idx = 1:num_matches
    csv_url = match_csv_urls(match_idx);

    fprintf('\n============================================================\n');
    fprintf('Downloading match %d of %d\n', match_idx, num_matches);
    fprintf('============================================================\n');

    downloaded_csv_file = fullfile(download_folder, sprintf('match_%03d.csv', match_idx));

    websave(downloaded_csv_file, csv_url);

    rawT = readtable(downloaded_csv_file, 'VariableNamingRule', 'preserve');
    shots = prepare_shot_table(rawT);

    teams = unique(shots.Team, 'stable');

    if length(teams) ~= 2
        error('Match %d must contain exactly two teams. Found %d teams.', ...
            match_idx, length(teams));
    end

    if ~any(teams == main_team_name)
        error('Match %d does not contain main team "%s".', ...
            match_idx, main_team_name);
    end

    opponent_team_name = teams(teams ~= main_team_name);

    if length(opponent_team_name) ~= 1
        error('Could not identify one opponent in match %d.', match_idx);
    end

    opponent_team_name = opponent_team_name(1);

    main_xg = shots.xG(shots.Team == main_team_name);
    opponent_xg = shots.xG(shots.Team == opponent_team_name);

    % Per-match xG distribution / xPoints calculation.
    % Main character team is Team A for each match.
    max_goal_bucket = choose_auto_max_goal_bucket( ...
        main_xg, ...
        opponent_xg, ...
        goal_distribution_threshold ...
    );

    main_team = analyze_team_xg(main_xg, main_team_name, max_goal_bucket);
    opponent_team = analyze_team_xg(opponent_xg, opponent_team_name, max_goal_bucket);

    [match, ~] = analyze_match(main_team, opponent_team);

    state_metrics = calculate_season_game_state_metrics( ...
        shots, ...
        main_team_name, ...
        opponent_team_name, ...
        match_length_minutes ...
    );

    match.FinalScoreA = state_metrics.FinalScoreA;
    match.FinalScoreB = state_metrics.FinalScoreB;

    % ------------------------------------------------------------
    % Expected W/D/L and expected points
    % ------------------------------------------------------------

    season_expected_points = season_expected_points + match.TeamAExpectedPoints;
    season_expected_wins = season_expected_wins + match.ProbAWin;
    season_expected_draws = season_expected_draws + match.ProbDraw;
    season_expected_losses = season_expected_losses + match.ProbBWin;

    % ------------------------------------------------------------
    % Actual W/D/L
    % ------------------------------------------------------------

    if match.FinalScoreA > match.FinalScoreB
        season_actual_wins = season_actual_wins + 1;
    elseif match.FinalScoreA == match.FinalScoreB
        season_actual_draws = season_actual_draws + 1;
    else
        season_actual_losses = season_actual_losses + 1;
    end

    % ------------------------------------------------------------
    % xG and actual goals
    % ------------------------------------------------------------

    season_main_xg = season_main_xg + main_team.TotalXG;
    season_opponent_xg = season_opponent_xg + opponent_team.TotalXG;

    season_main_actual_goals = season_main_actual_goals + match.FinalScoreA;
    season_opponent_actual_goals = season_opponent_actual_goals + match.FinalScoreB;

    season_main_all_xg_values = [season_main_all_xg_values; main_xg(:)];
    season_opponent_all_xg_values = [season_opponent_all_xg_values; opponent_xg(:)];

    % ------------------------------------------------------------
    % Game-state xG and minutes for main character team
    % ------------------------------------------------------------

    season_main_minutes_total = season_main_minutes_total + match_length_minutes;

    season_main_minutes_winning = season_main_minutes_winning + state_metrics.TeamA_Minutes_Winning;
    season_main_minutes_drawing = season_main_minutes_drawing + state_metrics.TeamA_Minutes_Drawing;
    season_main_minutes_losing = season_main_minutes_losing + state_metrics.TeamA_Minutes_Losing;

    season_main_xg_winning = season_main_xg_winning + state_metrics.TeamA_xG_Winning;
    season_main_xg_drawing = season_main_xg_drawing + state_metrics.TeamA_xG_Drawing;
    season_main_xg_losing = season_main_xg_losing + state_metrics.TeamA_xG_Losing;

    % ------------------------------------------------------------
    % Result justice (how likely was this result class?)
    % ------------------------------------------------------------

    justice = calculate_result_justice( ...
        match.ProbAWin, ...
        match.ProbDraw, ...
        match.ProbBWin, ...
        match.FinalScoreA, ...
        match.FinalScoreB ...
    );

    % ------------------------------------------------------------
    % Match-by-match row
    % ------------------------------------------------------------

    match_rows = [
        match_rows;
        table( ...
            match_idx, ...
            main_team_name, ...
            opponent_team_name, ...
            match.FinalScoreA, ...
            match.FinalScoreB, ...
            main_team.TotalXG, ...
            opponent_team.TotalXG, ...
            match.ProbAWin, ...
            match.ProbDraw, ...
            match.ProbBWin, ...
            match.TeamAExpectedPoints, ...
            justice.ActualPoints, ...
            justice.ProbActualResultClass, ...
            justice.ProbResultOrBetter, ...
            justice.ProbResultOrWorse, ...
            state_metrics.TeamA_xG_Winning, ...
            state_metrics.TeamA_xG_Drawing, ...
            state_metrics.TeamA_xG_Losing, ...
            state_metrics.TeamA_Minutes_Winning, ...
            state_metrics.TeamA_Minutes_Drawing, ...
            state_metrics.TeamA_Minutes_Losing, ...
            'VariableNames', { ...
                'MatchNumber', ...
                'MainTeam', ...
                'Opponent', ...
                'MainGoals', ...
                'OpponentGoals', ...
                'MainXG', ...
                'OpponentXG', ...
                'MainWinProb', ...
                'DrawProb', ...
                'OpponentWinProb', ...
                'MainExpectedPoints', ...
                'MainActualPoints', ...
                'ProbActualResultClass', ...
                'ProbResultOrBetter', ...
                'ProbResultOrWorse', ...
                'MainXG_Winning', ...
                'MainXG_Drawing', ...
                'MainXG_Losing', ...
                'MainMinutes_Winning', ...
                'MainMinutes_Drawing', ...
                'MainMinutes_Losing' ...
            } ...
        )
    ];

    fprintf('%s %d - %d %s | xG %.2f - %.2f | xPts %.2f\n', ...
        main_team_name, ...
        match.FinalScoreA, ...
        match.FinalScoreB, ...
        opponent_team_name, ...
        main_team.TotalXG, ...
        opponent_team.TotalXG, ...
        match.TeamAExpectedPoints);
end

% ============================================================
% SEASON METRICS
% ============================================================

season_main_xg90_total = local_per90(season_main_xg, season_main_minutes_total);
season_main_xg90_winning = local_per90(season_main_xg_winning, season_main_minutes_winning);
season_main_xg90_drawing = local_per90(season_main_xg_drawing, season_main_minutes_drawing);
season_main_xg90_losing = local_per90(season_main_xg_losing, season_main_minutes_losing);

season_opponent_xg90_total = local_per90(season_opponent_xg, season_main_minutes_total);

main_total_goals_pmf = poisson_binomial_pmf(season_main_all_xg_values);
opponent_total_goals_pmf = poisson_binomial_pmf(season_opponent_all_xg_values);

% Exact distribution of season points implied by chances created.
points_sim = simulate_season_points( ...
    match_rows.MainWinProb, ...
    match_rows.DrawProb, ...
    match_rows.OpponentWinProb, ...
    match_rows.MainActualPoints ...
);

season = struct();

season.MainTeam = main_team_name;
season.NumMatches = num_matches;

season.ExpectedPoints = season_expected_points;
season.ExpectedWins = season_expected_wins;
season.ExpectedDraws = season_expected_draws;
season.ExpectedLosses = season_expected_losses;

season.ActualWins = season_actual_wins;
season.ActualDraws = season_actual_draws;
season.ActualLosses = season_actual_losses;

season.MainXG = season_main_xg;
season.OpponentXG = season_opponent_xg;

season.MainActualGoals = season_main_actual_goals;
season.OpponentActualGoals = season_opponent_actual_goals;

season.MainXG90_Total = season_main_xg90_total;
season.MainXG90_Winning = season_main_xg90_winning;
season.MainXG90_Drawing = season_main_xg90_drawing;
season.MainXG90_Losing = season_main_xg90_losing;

season.OpponentXG90_Total = season_opponent_xg90_total;

season.MainMinutes_Total = season_main_minutes_total;
season.MainMinutes_Winning = season_main_minutes_winning;
season.MainMinutes_Drawing = season_main_minutes_drawing;
season.MainMinutes_Losing = season_main_minutes_losing;

season.MainXG_Winning = season_main_xg_winning;
season.MainXG_Drawing = season_main_xg_drawing;
season.MainXG_Losing = season_main_xg_losing;

% ============================================================
% PRINT SEASON SUMMARY
% ============================================================

fprintf('\n\n############################################################\n');
fprintf('SEASON SUMMARY: %s\n', main_team_name);
fprintf('############################################################\n');

fprintf('Matches: %d\n', num_matches);

fprintf('\nExpected record:\n');
fprintf('Expected wins: %.2f\n', season.ExpectedWins);
fprintf('Expected draws: %.2f\n', season.ExpectedDraws);
fprintf('Expected losses: %.2f\n', season.ExpectedLosses);
fprintf('Expected points: %.2f\n', season.ExpectedPoints);

fprintf('\nActual record:\n');
fprintf('Wins: %d\n', season.ActualWins);
fprintf('Draws: %d\n', season.ActualDraws);
fprintf('Losses: %d\n', season.ActualLosses);

fprintf('\nSeason points vs chances created:\n');
fprintf('Actual points: %d\n', points_sim.ActualPoints);
fprintf('Expected points: %.2f (std %.2f)\n', points_sim.MeanPoints, points_sim.StdPoints);
fprintf('Actual points percentile: %.1f%%\n', points_sim.ActualPercentile);

% Luckiest results: lowest probability of doing at least this well.
% Unluckiest results: lowest probability of doing at least this badly.
[~, luckiest_order] = sort(match_rows.ProbResultOrBetter, 'ascend');
[~, unluckiest_order] = sort(match_rows.ProbResultOrWorse, 'ascend');

num_justice_to_print = min(3, height(match_rows));

fprintf('\nLuckiest results (least likely to do this well):\n');
for i = 1:num_justice_to_print
    idx = luckiest_order(i);
    fprintf('Match %d vs %s: %d-%d (prob of result this good or better: %.1f%%)\n', ...
        match_rows.MatchNumber(idx), ...
        match_rows.Opponent(idx), ...
        match_rows.MainGoals(idx), ...
        match_rows.OpponentGoals(idx), ...
        100 * match_rows.ProbResultOrBetter(idx));
end

fprintf('\nUnluckiest results (least likely to do this badly):\n');
for i = 1:num_justice_to_print
    idx = unluckiest_order(i);
    fprintf('Match %d vs %s: %d-%d (prob of result this bad or worse: %.1f%%)\n', ...
        match_rows.MatchNumber(idx), ...
        match_rows.Opponent(idx), ...
        match_rows.MainGoals(idx), ...
        match_rows.OpponentGoals(idx), ...
        100 * match_rows.ProbResultOrWorse(idx));
end

fprintf('\nxG/90:\n');
fprintf('Total: %s\n', format_table_value(season.MainXG90_Total, "%.2f"));
fprintf('While winning: %s\n', format_table_value(season.MainXG90_Winning, "%.2f"));
fprintf('While drawing: %s\n', format_table_value(season.MainXG90_Drawing, "%.2f"));
fprintf('While losing: %s\n', format_table_value(season.MainXG90_Losing, "%.2f"));

% ============================================================
% EXPORTS
% ============================================================

plot_season_summary_table(season, output_root);

plot_season_points_distribution(main_team_name, points_sim, output_root);

plot_luck_ledger(main_team_name, match_rows, output_root);

plot_season_goal_distribution( ...
    main_team_name, ...
    main_total_goals_pmf, ...
    season_main_actual_goals, ...
    output_root, ...
    "main_team_total_goals_distribution", ...
    goal_distribution_threshold ...
);

plot_season_goal_distribution( ...
    "All Opponents", ...
    opponent_total_goals_pmf, ...
    season_opponent_actual_goals, ...
    output_root, ...
    "opponents_total_goals_distribution", ...
    goal_distribution_threshold ...
);

season_summary = table( ...
    season.MainTeam, ...
    season.NumMatches, ...
    points_sim.ActualPoints, ...
    points_sim.ActualPercentile, ...
    points_sim.StdPoints, ...
    season.ExpectedPoints, ...
    season.ExpectedWins, ...
    season.ExpectedDraws, ...
    season.ExpectedLosses, ...
    season.ActualWins, ...
    season.ActualDraws, ...
    season.ActualLosses, ...
    season.MainXG, ...
    season.OpponentXG, ...
    season.MainActualGoals, ...
    season.OpponentActualGoals, ...
    season.MainXG90_Total, ...
    season.MainXG90_Winning, ...
    season.MainXG90_Drawing, ...
    season.MainXG90_Losing, ...
    season.OpponentXG90_Total, ...
    season.MainMinutes_Winning, ...
    season.MainMinutes_Drawing, ...
    season.MainMinutes_Losing, ...
    'VariableNames', { ...
        'MainTeam', ...
        'Matches', ...
        'ActualPoints', ...
        'ActualPointsPercentile', ...
        'PointsStdDev', ...
        'ExpectedPoints', ...
        'ExpectedWins', ...
        'ExpectedDraws', ...
        'ExpectedLosses', ...
        'ActualWins', ...
        'ActualDraws', ...
        'ActualLosses', ...
        'MainXG', ...
        'OpponentXG', ...
        'MainActualGoals', ...
        'OpponentActualGoals', ...
        'MainXG90_Total', ...
        'MainXG90_Winning', ...
        'MainXG90_Drawing', ...
        'MainXG90_Losing', ...
        'OpponentXG90_Total', ...
        'MainMinutes_Winning', ...
        'MainMinutes_Drawing', ...
        'MainMinutes_Losing' ...
    } ...
);

writetable(season_summary, fullfile(output_root, "season_summary.csv"));
writetable(match_rows, fullfile(output_root, "match_by_match_summary.csv"));

fprintf('\n============================================================\n');
fprintf('COMPLETE\n');
fprintf('============================================================\n');
fprintf('Output folder: %s\n', output_root);


% ============================================================
% LOCAL HELPER
% ============================================================

function value = local_per90(xg_value, minutes_value)
    if minutes_value <= 0
        value = NaN;
    else
        value = xg_value * 90 / minutes_value;
    end
end