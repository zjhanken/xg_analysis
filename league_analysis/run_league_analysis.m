% ============================================================
% LEAGUE-WIDE xG ANALYSIS
%
% Point this at a manifest.csv produced by
% sofascore_pull/fetch_season_shots.py (one row per match, with a
% per-match shot CSV in the sibling matches/ folder). Aggregates every
% team's matches into season totals and produces the two charts that
% single-team analysis can't: a league-wide game-state scatter, and a
% league luck table.
%
% Deliberately reuses the existing per-match engine rather than
% reimplementing it: analyze_team_xg, analyze_match,
% calculate_game_state_metrics, and calculate_result_justice already take
% team names as parameters and don't care whether you call them once (one
% match) or 380 times (a season). The bug-fix history in this repo is a
% reason not to fork logic: see sofascore_pull/shot_cleaning.py for what
% happens when the same fix has to live in two places.
% ============================================================

clear; clc; close all;

% To analyse a different season, change these two lines and nothing else --
% the cache path and output folder are both derived from them. The naming
% must match what fetch_season_shots.py wrote, which sanitizes exactly the
% same way (non-alphanumeric -> underscore): "England Premier League" +
% "24/25" -> England_Premier_League_24_25.
league_label = "England Premier League";
season_label = "24/25";
match_length_minutes = 90;

season_key = sanitize_label(league_label) + "_" + sanitize_label(season_label);

cache_dir = fullfile("..", "sofascore_pull", "season_cache", season_key);
manifest_path = fullfile(cache_dir, "manifest.csv");
matches_dir = fullfile(cache_dir, "matches");

output_root = fullfile("outputs", season_key);
if ~exist(output_root, 'dir'); mkdir(output_root); end

% Root-level functions (analyze_team_xg, analyze_match,
% calculate_game_state_metrics, calculate_result_justice,
% poisson_binomial_pmf, choose_auto_max_goal_bucket, prepare_shot_table,
% sanitize_filename) live one level up.
repo_root = fullfile(fileparts(mfilename('fullpath')), "..");
addpath(repo_root);

if ~exist(manifest_path, 'file')
    error(['No manifest at %s. Run sofascore_pull/fetch_season_shots.py first ' ...
           '(see that script''s docstring).'], manifest_path);
end

manifest = readtable(manifest_path, 'VariableNamingRule', 'preserve');
fprintf('Manifest: %d matches total.\n', height(manifest));

ok_mask = strcmp(manifest.Status, 'ok');
skipped = manifest(~ok_mask, :);
manifest = manifest(ok_mask, :);

fprintf('%d ok, %d skipped (excluded so a bad shotmap can''t corrupt a team''s season totals):\n', ...
    height(manifest), height(skipped));

for i = 1:height(skipped)
    fprintf('  %s vs %s: %s (%s)\n', skipped.HomeTeam(i), skipped.AwayTeam(i), ...
        skipped.Status(i), skipped.Note(i));
end

% ============================================================
% PER-MATCH PASS, ACCUMULATING PER-TEAM SEASON TOTALS
% ============================================================

team_stats = containers.Map('KeyType', 'char', 'ValueType', 'any');

for i = 1:height(manifest)
    row = manifest(i, :);

    shot_file = fullfile(matches_dir, row.ShotFile{1});
    rawT = readtable(shot_file, 'VariableNamingRule', 'preserve');
    shots = prepare_shot_table(rawT);

    teamA_name = string(row.HomeTeam{1});
    teamB_name = string(row.AwayTeam{1});

    teamA_xg = shots.xG(shots.Team == teamA_name);
    teamB_xg = shots.xG(shots.Team == teamB_name);

    if isempty(teamA_xg) || isempty(teamB_xg)
        fprintf('  SKIP %s vs %s: team name in manifest doesn''t match shot CSV.\n', ...
            teamA_name, teamB_name);
        continue;
    end

    max_goal_bucket = choose_auto_max_goal_bucket(teamA_xg, teamB_xg);

    teamA = analyze_team_xg(teamA_xg, teamA_name, max_goal_bucket);
    teamB = analyze_team_xg(teamB_xg, teamB_name, max_goal_bucket);

    [match_probs, ~] = analyze_match(teamA, teamB);

    state = calculate_game_state_metrics(shots, teamA_name, teamB_name, match_length_minutes);

    justiceA = calculate_result_justice( ...
        match_probs.ProbAWin, match_probs.ProbDraw, match_probs.ProbBWin, ...
        row.RealHomeGoals, row.RealAwayGoals);
    justiceB = calculate_result_justice( ...
        match_probs.ProbBWin, match_probs.ProbDraw, match_probs.ProbAWin, ...
        row.RealAwayGoals, row.RealHomeGoals);

    team_stats = accumulate_team( ...
        team_stats, teamA_name, teamA.TotalXG, teamB.TotalXG, ...
        state.TeamA_xG_Ahead, state.TeamA_Minutes_Ahead, ...
        state.TeamA_xG_DrawingLosing, state.TeamA_Minutes_DrawingLosing, ...
        justiceA.ActualPoints, match_probs.TeamAExpectedPoints);

    team_stats = accumulate_team( ...
        team_stats, teamB_name, teamB.TotalXG, teamA.TotalXG, ...
        state.TeamB_xG_Ahead, state.TeamB_Minutes_Ahead, ...
        state.TeamB_xG_DrawingLosing, state.TeamB_Minutes_DrawingLosing, ...
        justiceB.ActualPoints, match_probs.TeamBExpectedPoints);
end

% ============================================================
% BUILD LEAGUE TABLE
% ============================================================

team_names = string(keys(team_stats))';
num_teams = length(team_names);

matches_played = zeros(num_teams, 1);
xg90_ahead = nan(num_teams, 1);
xg90_drawing_losing = nan(num_teams, 1);
minutes_ahead = zeros(num_teams, 1);
minutes_drawing_losing = zeros(num_teams, 1);
total_xg_for = zeros(num_teams, 1);
total_xg_against = zeros(num_teams, 1);
actual_points = zeros(num_teams, 1);
expected_points = zeros(num_teams, 1);

for i = 1:num_teams
    s = team_stats(char(team_names(i)));

    matches_played(i) = s.MatchesPlayed;
    total_xg_for(i) = s.TotalXGFor;
    total_xg_against(i) = s.TotalXGAgainst;
    minutes_ahead(i) = s.MinutesAhead;
    minutes_drawing_losing(i) = s.MinutesDrawingLosing;
    actual_points(i) = s.ActualPoints;
    expected_points(i) = s.ExpectedPoints;

    if s.MinutesAhead > 0
        xg90_ahead(i) = 90 * s.XGAhead / s.MinutesAhead;
    end
    if s.MinutesDrawingLosing > 0
        xg90_drawing_losing(i) = 90 * s.XGDrawingLosing / s.MinutesDrawingLosing;
    end
end

luck = actual_points - expected_points;

league_table = table( ...
    team_names, matches_played, xg90_ahead, xg90_drawing_losing, ...
    minutes_ahead, minutes_drawing_losing, total_xg_for, total_xg_against, ...
    actual_points, expected_points, luck, ...
    'VariableNames', { ...
        'Team', 'MatchesPlayed', 'XG90_Ahead', 'XG90_DrawingLosing', ...
        'MinutesAhead', 'MinutesDrawingLosing', 'TotalXGFor', 'TotalXGAgainst', ...
        'ActualPoints', 'ExpectedPoints', 'Luck' ...
    } ...
);

league_table = sortrows(league_table, 'Luck', 'descend');

league_table_file = fullfile(output_root, "league_table.csv");
writetable(league_table, league_table_file);

fprintf('\n%d teams. Wrote %s\n', num_teams, league_table_file);
fprintf('\nMost fortunate (actual points ahead of xPoints):\n');
disp(league_table(1:min(3, num_teams), {'Team', 'ActualPoints', 'ExpectedPoints', 'Luck'}));
fprintf('Least fortunate:\n');
disp(league_table(max(1, num_teams - 2):num_teams, {'Team', 'ActualPoints', 'ExpectedPoints', 'Luck'}));

% ============================================================
% PLOTS
% ============================================================

la_plot_game_state_scatter(league_table, league_label, season_label, output_root);
la_plot_luck_table(league_table, league_label, season_label, output_root);
la_plot_expected_table(league_table, league_label, season_label, output_root);

fprintf('\nOutput folder: %s\n', output_root);


function team_stats = accumulate_team(team_stats, team_name, xg_for, xg_against, ...
        xg_ahead, minutes_ahead, xg_drawing_losing, minutes_drawing_losing, ...
        actual_points, expected_points)
    key = char(team_name);

    if isKey(team_stats, key)
        s = team_stats(key);
    else
        s.MatchesPlayed = 0;
        s.TotalXGFor = 0;
        s.TotalXGAgainst = 0;
        s.XGAhead = 0;
        s.MinutesAhead = 0;
        s.XGDrawingLosing = 0;
        s.MinutesDrawingLosing = 0;
        s.ActualPoints = 0;
        s.ExpectedPoints = 0;
    end

    s.MatchesPlayed = s.MatchesPlayed + 1;
    s.TotalXGFor = s.TotalXGFor + xg_for;
    s.TotalXGAgainst = s.TotalXGAgainst + xg_against;
    s.XGAhead = s.XGAhead + xg_ahead;
    s.MinutesAhead = s.MinutesAhead + minutes_ahead;
    s.XGDrawingLosing = s.XGDrawingLosing + xg_drawing_losing;
    s.MinutesDrawingLosing = s.MinutesDrawingLosing + minutes_drawing_losing;
    s.ActualPoints = s.ActualPoints + actual_points;
    s.ExpectedPoints = s.ExpectedPoints + expected_points;

    team_stats(key) = s;
end

function label = sanitize_label(text)
    label = regexprep(string(text), '[^A-Za-z0-9]+', '_');
    label = regexprep(label, '_+', '_');
    label = regexprep(label, '^_|_$', '');
end
