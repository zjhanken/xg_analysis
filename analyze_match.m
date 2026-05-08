function [match, scoreline_matrix] = analyze_match(teamA, teamB)
    pmfA = teamA.PMF;
    pmfB = teamB.PMF;

    maxGoalsA = length(pmfA) - 1;
    maxGoalsB = length(pmfB) - 1;

    scoreline_matrix = zeros(maxGoalsA + 1, maxGoalsB + 1);

    prob_A_win = 0;
    prob_draw = 0;
    prob_B_win = 0;

    for goalsA = 0:maxGoalsA
        for goalsB = 0:maxGoalsB
            prob_scoreline = pmfA(goalsA + 1) * pmfB(goalsB + 1);
            scoreline_matrix(goalsA + 1, goalsB + 1) = prob_scoreline;

            if goalsA > goalsB
                prob_A_win = prob_A_win + prob_scoreline;
            elseif goalsA == goalsB
                prob_draw = prob_draw + prob_scoreline;
            else
                prob_B_win = prob_B_win + prob_scoreline;
            end
        end
    end

    match.ProbAWin = prob_A_win;
    match.ProbDraw = prob_draw;
    match.ProbBWin = prob_B_win;

    match.TeamAExpectedPoints = 3 * prob_A_win + prob_draw;
    match.TeamBExpectedPoints = 3 * prob_B_win + prob_draw;
end
