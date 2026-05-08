function print_match_summary(match, teamA_name, teamB_name)
    fprintf('\n============================================================\n');
    fprintf('MATCH OUTCOME PROBABILITIES\n');
    fprintf('============================================================\n');

    fprintf('%s win: %.4f%%\n', teamA_name, 100 * match.ProbAWin);
    fprintf('Draw: %.4f%%\n', 100 * match.ProbDraw);
    fprintf('%s win: %.4f%%\n', teamB_name, 100 * match.ProbBWin);

    fprintf('\n%s loss: %.4f%%\n', teamA_name, 100 * match.ProbBWin);
    fprintf('%s loss: %.4f%%\n', teamB_name, 100 * match.ProbAWin);

    fprintf('\nEXPECTED POINTS\n');
    fprintf('%s expected points: %.4f\n', teamA_name, match.TeamAExpectedPoints);
    fprintf('%s expected points: %.4f\n', teamB_name, match.TeamBExpectedPoints);

    fprintf('\nCheck: total expected points distributed = %.4f\n', ...
        match.TeamAExpectedPoints + match.TeamBExpectedPoints);
end
