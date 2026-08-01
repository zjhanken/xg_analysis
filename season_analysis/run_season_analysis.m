% ============================================================
% FULL SEASON xG ANALYSIS
%
% Point this at a published Google Sheets workbook where each
% sheet is one match (columns: Team,xG,Minute,Goal). The script
% discovers every sheet automatically, works out which team is
% the "main character" (the one appearing in the most sheets),
% skips sheets that don't feature it, and produces season-level
% plots, interesting numbers, and CSV exports.
% ============================================================

clear; clc; close all;

published_url = "https://docs.google.com/spreadsheets/d/e/2PACX-1vTtw_-sSIzM7Tr1XMAUFVJgpcBW2tkjFFMcyKjKx44WctmWUwHXGh5tVaGtLJy9wXw0hsdzpXvrIfyA/pub?output=csv";

match_length_minutes = 90;
big_chance_xg = 0.30;          % shots at/above this xG count as big chances
response_window_minutes = 15;  % window after each goal for response xG
rolling_window = 5;            % matches in the rolling form average

script_folder = fileparts(mfilename('fullpath'));
addpath(script_folder);

output_root = fullfile(script_folder, "outputs");
download_folder = fullfile(output_root, "downloaded_match_csvs");

if ~exist(output_root, 'dir'); mkdir(output_root); end
if ~exist(download_folder, 'dir'); mkdir(download_folder); end

% ============================================================
% DISCOVER AND DOWNLOAD ALL SHEETS
% ============================================================

fprintf('Discovering sheets in published workbook...\n');
sheets = sa_discover_sheets(published_url);
num_sheets = length(sheets.Names);
fprintf('Found %d sheets.\n', num_sheets);

all_shots = cell(num_sheets, 1);
sheet_ok = false(num_sheets, 1);

for i = 1:num_sheets
    local_file = fullfile(download_folder, ...
        sprintf('%02d_%s.csv', i, sa_sanitize_filename(sheets.Names(i))));

    try
        websave(local_file, sheets.CsvUrls(i));
        rawT = readtable(local_file, 'VariableNamingRule', 'preserve');
        all_shots{i} = sa_prepare_shot_table(rawT);
        sheet_ok(i) = true;
        fprintf('  [%2d/%2d] %s: %d shots\n', i, num_sheets, sheets.Names(i), height(all_shots{i}));
    catch err
        fprintf('  [%2d/%2d] %s: SKIPPED (%s)\n', i, num_sheets, sheets.Names(i), err.message);
    end
end

% ============================================================
% DETECT MAIN TEAM (appears in the most sheets)
% ============================================================

team_pool = strings(0, 1);

for i = find(sheet_ok)'
    team_pool = [team_pool; unique(all_shots{i}.Team)];
end

[team_names, ~, idx] = unique(team_pool);
team_counts = accumarray(idx, 1);
[max_count, max_idx] = max(team_counts);

main_team_name = team_names(max_idx);
fprintf('\nDetected main team: %s (in %d of %d readable sheets)\n', ...
    main_team_name, max_count, sum(sheet_ok));

% ============================================================
% PER-MATCH ANALYSIS
% ============================================================

matches = {};
match_labels = strings(0, 1);

for i = 1:num_sheets
    if ~sheet_ok(i)
        continue;
    end

    shots = all_shots{i};
    teams = unique(shots.Team, 'stable');

    if length(teams) ~= 2 || ~any(teams == main_team_name)
        fprintf('Skipping sheet "%s": does not feature %s against one opponent.\n', ...
            sheets.Names(i), main_team_name);
        continue;
    end

    opp_name = teams(teams ~= main_team_name);

    m = sa_analyze_match(shots, main_team_name, opp_name(1), sheets.Names(i), ...
        match_length_minutes, response_window_minutes, big_chance_xg);

    matches{end + 1} = m; %#ok<SAGROW>
    match_labels(end + 1) = m.Label; %#ok<SAGROW>
end

num_matches = length(matches);
fprintf('Analyzed %d matches for %s.\n', num_matches, main_team_name);

if num_matches == 0
    error('No matches found for the main team.');
end

% Flatten per-match structs into a table (dropping the vector fields).
vector_fields = {'PMFFor', 'PMFAgainst', 'XGForValues', 'XGAgainstValues'};
match_structs = rmfield(matches{1}, vector_fields);

for i = 2:num_matches
    match_structs(i) = rmfield(matches{i}, vector_fields);
end

T = struct2table(match_structs(:));
T.MatchNumber = (1:num_matches)';
T = movevars(T, 'MatchNumber', 'Before', 1);

% ============================================================
% SEASON AGGREGATES
% ============================================================

dist = sa_points_distribution(T.ProbWin, T.ProbDraw, T.ProbLoss, T.ActualPoints);

agg.Wins = sum(T.Result == "W");
agg.Draws = sum(T.Result == "D");
agg.Losses = sum(T.Result == "L");
agg.ExpectedWins = sum(T.ProbWin);
agg.ExpectedDraws = sum(T.ProbDraw);
agg.ExpectedLosses = sum(T.ProbLoss);

agg.GoalsFor = sum(T.GoalsFor);
agg.GoalsAgainst = sum(T.GoalsAgainst);
agg.XGFor = sum(T.XGFor);
agg.XGAgainst = sum(T.XGAgainst);

agg.ExpectedCleanSheets = sum(T.CleanSheetProb);
agg.ActualCleanSheets = sum(T.GoalsAgainst == 0);
agg.ExpectedFailToScore = sum(T.FailToScoreProb);
agg.ActualFailToScore = sum(T.GoalsFor == 0);

agg.Minutes_Winning = sum(T.MinutesWinning);
agg.Minutes_Drawing = sum(T.MinutesDrawing);
agg.Minutes_Losing = sum(T.MinutesLosing);

agg.XG90For_Winning = local_per90(sum(T.XGFor_Winning), agg.Minutes_Winning);
agg.XG90For_Drawing = local_per90(sum(T.XGFor_Drawing), agg.Minutes_Drawing);
agg.XG90For_Losing = local_per90(sum(T.XGFor_Losing), agg.Minutes_Losing);

agg.XG90Against_Winning = local_per90(sum(T.XGAgainst_Winning), agg.Minutes_Winning);
agg.XG90Against_Drawing = local_per90(sum(T.XGAgainst_Drawing), agg.Minutes_Drawing);
agg.XG90Against_Losing = local_per90(sum(T.XGAgainst_Losing), agg.Minutes_Losing);

resp_score_minutes = sum(T.RespAfterScoring_Minutes);
resp_concede_minutes = sum(T.RespAfterConceding_Minutes);

agg.RespAfterScoring_XG90For = local_per90(sum(T.RespAfterScoring_XGFor), resp_score_minutes);
agg.RespAfterScoring_XG90Against = local_per90(sum(T.RespAfterScoring_XGAgainst), resp_score_minutes);
agg.RespAfterConceding_XG90For = local_per90(sum(T.RespAfterConceding_XGFor), resp_concede_minutes);
agg.RespAfterConceding_XG90Against = local_per90(sum(T.RespAfterConceding_XGAgainst), resp_concede_minutes);

total_minutes = 90 * num_matches;
agg.XG90For_Total = local_per90(agg.XGFor, total_minutes);
agg.XG90Against_Total = local_per90(agg.XGAgainst, total_minutes);

% First goal splits.
scored_first = T.FirstGoal == "for";
conceded_first = T.FirstGoal == "against";
goalless_start = T.FirstGoal == "none";

agg.ScoredFirstCount = sum(scored_first);
agg.ConcededFirstCount = sum(conceded_first);
agg.NoGoalsCount = sum(goalless_start);
agg.PPG_ScoredFirst = local_safe_mean(T.ActualPoints(scored_first));
agg.PPG_ConcededFirst = local_safe_mean(T.ActualPoints(conceded_first));

% Comebacks and blown leads.
agg.PointsFromLosingPositions = sum(T.ActualPoints(T.EverLosing));
agg.MatchesTrailedIn = sum(T.EverLosing);
agg.ComebackMatches = sum(T.EverLosing & T.ActualPoints > 0);
agg.BlownLeadMatches = sum(T.EverWinning & T.Result ~= "W");
agg.MatchesLedIn = sum(T.EverWinning);

% ============================================================
% CONSOLE REPORT
% ============================================================

fprintf('\n\n############################################################\n');
fprintf('SEASON REPORT: %s (%d matches)\n', main_team_name, num_matches);
fprintf('############################################################\n');

fprintf('\n--- RESULTS VS CHANCES ---\n');
fprintf('Record: %d-%d-%d (%d pts) | Expected: %.1f-%.1f-%.1f (%.1f pts)\n', ...
    agg.Wins, agg.Draws, agg.Losses, dist.ActualPoints, ...
    agg.ExpectedWins, agg.ExpectedDraws, agg.ExpectedLosses, dist.MeanPoints);
fprintf('Points percentile: %.1f (std %.2f pts -> same chances could give ~%.0f to ~%.0f pts)\n', ...
    dist.ActualPercentile, dist.StdPoints, ...
    dist.MeanPoints - 2 * dist.StdPoints, dist.MeanPoints + 2 * dist.StdPoints);
fprintf('Goals: %d scored (%.1f xG), %d conceded (%.1f xG against)\n', ...
    agg.GoalsFor, agg.XGFor, agg.GoalsAgainst, agg.XGAgainst);
fprintf('Clean sheets: %d actual vs %.1f expected\n', ...
    agg.ActualCleanSheets, agg.ExpectedCleanSheets);
fprintf('Failed to score: %d actual vs %.1f expected\n', ...
    agg.ActualFailToScore, agg.ExpectedFailToScore);

fprintf('\n--- LUCK ---\n');

[~, luckiest_order] = sort(T.ProbResultOrBetter, 'ascend');
[~, unluckiest_order] = sort(T.ProbResultOrWorse, 'ascend');

n_show = min(3, num_matches);

fprintf('Luckiest results (least likely to do this well):\n');
for i = 1:n_show
    k = luckiest_order(i);
    fprintf('  %s: %s %d-%d (%.0f%% chance of result this good)\n', ...
        T.Label(k), T.Result(k), T.GoalsFor(k), T.GoalsAgainst(k), ...
        100 * T.ProbResultOrBetter(k));
end

fprintf('Unluckiest results (least likely to do this badly):\n');
for i = 1:n_show
    k = unluckiest_order(i);
    fprintf('  %s: %s %d-%d (%.0f%% chance of result this bad)\n', ...
        T.Label(k), T.Result(k), T.GoalsFor(k), T.GoalsAgainst(k), ...
        100 * T.ProbResultOrWorse(k));
end

finishing_luck = T.GoalsFor - T.XGFor;
[best_fin, best_fin_idx] = max(finishing_luck);
[worst_fin, worst_fin_idx] = min(finishing_luck);
fprintf('Hottest finishing: %s (+%.2f goals above xG)\n', T.Label(best_fin_idx), best_fin);
fprintf('Coldest finishing: %s (%.2f goals below xG)\n', T.Label(worst_fin_idx), worst_fin);

xg_diff = T.XGFor - T.XGAgainst;
non_wins = T.Result ~= "W";
if any(non_wins)
    masked_diff = xg_diff;
    masked_diff(~non_wins) = -Inf;
    [dom_val, dom_idx] = max(masked_diff);
    fprintf('Most dominant non-win: %s (%s %d-%d despite +%.2f xG diff)\n', ...
        T.Label(dom_idx), T.Result(dom_idx), T.GoalsFor(dom_idx), T.GoalsAgainst(dom_idx), dom_val);
end

wins = T.Result == "W";
if any(wins)
    masked_diff = xg_diff;
    masked_diff(~wins) = Inf;
    [rob_val, rob_idx] = min(masked_diff);
    fprintf('Biggest smash-and-grab win: %s (won %d-%d with %.2f xG diff)\n', ...
        T.Label(rob_idx), T.GoalsFor(rob_idx), T.GoalsAgainst(rob_idx), rob_val);
end

fprintf('\n--- GAME STATE (per 90 in each state) ---\n');
fprintf('           losing   drawing   winning\n');
fprintf('xG created:  %5.2f     %5.2f     %5.2f\n', ...
    agg.XG90For_Losing, agg.XG90For_Drawing, agg.XG90For_Winning);
fprintf('xG conceded: %5.2f     %5.2f     %5.2f\n', ...
    agg.XG90Against_Losing, agg.XG90Against_Drawing, agg.XG90Against_Winning);
fprintf('Minutes:     %5.0f     %5.0f     %5.0f\n', ...
    agg.Minutes_Losing, agg.Minutes_Drawing, agg.Minutes_Winning);

if ~isnan(agg.XG90For_Losing) && ~isnan(agg.XG90For_Winning) && agg.XG90For_Winning > 0
    fprintf('Chase elasticity: creates %.2fx more per 90 when losing than winning\n', ...
        agg.XG90For_Losing / agg.XG90For_Winning);
end

fprintf('\n--- RESPONSE (first %d minutes after a goal) ---\n', response_window_minutes);
fprintf('After scoring:   creates %.2f, concedes %.2f xG/90\n', ...
    agg.RespAfterScoring_XG90For, agg.RespAfterScoring_XG90Against);
fprintf('After conceding: creates %.2f, concedes %.2f xG/90\n', ...
    agg.RespAfterConceding_XG90For, agg.RespAfterConceding_XG90Against);

fprintf('\n--- FIRST GOAL ---\n');
fprintf('Scored first in %d matches (%.2f ppg), conceded first in %d (%.2f ppg), %d goalless\n', ...
    agg.ScoredFirstCount, agg.PPG_ScoredFirst, ...
    agg.ConcededFirstCount, agg.PPG_ConcededFirst, agg.NoGoalsCount);

fprintf('\n--- FIGHTBACK / FRONT-RUNNING ---\n');
fprintf('Trailed in %d matches, took points in %d of them (%d pts total from losing positions)\n', ...
    agg.MatchesTrailedIn, agg.ComebackMatches, agg.PointsFromLosingPositions);
fprintf('Led in %d matches, failed to win %d of them\n', ...
    agg.MatchesLedIn, agg.BlownLeadMatches);

[season_swing, swing_idx] = max(T.MaxSwing);
fprintf('\n--- PIVOTAL MOMENT OF THE SEASON ---\n');
fprintf('%s: %s shot, minute %g, xG %.2f, %s (worth %.2f xPoints if scored vs missed)\n', ...
    T.Label(swing_idx), T.MaxSwingTeam(swing_idx), T.MaxSwingMinute(swing_idx), ...
    T.MaxSwingXG(swing_idx), local_goal_word(T.MaxSwingGoal(swing_idx)), season_swing);

% ============================================================
% PLOTS
% ============================================================

fprintf('\nGenerating plots...\n');

all_xg_for = [];
all_xg_against = [];

for i = 1:num_matches
    all_xg_for = [all_xg_for; matches{i}.XGForValues]; %#ok<AGROW>
    all_xg_against = [all_xg_against; matches{i}.XGAgainstValues]; %#ok<AGROW>
end

sa_plot_points_distribution(main_team_name, dist, output_root);
sa_plot_luck_ledger(main_team_name, T, output_root);
sa_plot_match_dominance(main_team_name, T, output_root);
sa_plot_rolling_form(main_team_name, T, output_root, rolling_window);
sa_plot_game_state_profile(main_team_name, agg, output_root);
sa_plot_shot_quality(main_team_name, all_xg_for, all_xg_against, T, output_root, big_chance_xg);
sa_plot_luck_ranking(main_team_name, T, output_root);
sa_plot_goal_count_profile(main_team_name, matches, T, output_root);

% ============================================================
% CSV EXPORTS
% ============================================================

writetable(T, fullfile(output_root, "match_table.csv"));

season_report = struct2table(agg);
season_report.MainTeam = main_team_name;
season_report.Matches = num_matches;
season_report.ActualPoints = dist.ActualPoints;
season_report.ExpectedPoints = dist.MeanPoints;
season_report.PointsStdDev = dist.StdPoints;
season_report.PointsPercentile = dist.ActualPercentile;
season_report = movevars(season_report, {'MainTeam', 'Matches', 'ActualPoints', ...
    'ExpectedPoints', 'PointsStdDev', 'PointsPercentile'}, 'Before', 1);
writetable(season_report, fullfile(output_root, "season_report.csv"));

fprintf('\n============================================================\n');
fprintf('COMPLETE\n');
fprintf('============================================================\n');
fprintf('Output folder: %s\n', output_root);

% ============================================================
% LOCAL HELPERS
% ============================================================

function value = local_per90(xg_value, minutes_value)
    if minutes_value <= 0
        value = NaN;
    else
        value = xg_value * 90 / minutes_value;
    end
end

function value = local_safe_mean(v)
    if isempty(v)
        value = NaN;
    else
        value = mean(v);
    end
end

function word = local_goal_word(goal_flag)
    if goal_flag == 1
        word = "scored";
    else
        word = "missed";
    end
end
