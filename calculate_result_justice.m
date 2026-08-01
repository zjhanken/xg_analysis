function justice = calculate_result_justice(prob_win, prob_draw, prob_loss, final_score_main, final_score_opponent)
    % How (un)likely was the actual result class, from the main team's view.
    %
    % ProbActualResultClass: probability of the W/D/L class that occurred.
    % ProbResultOrBetter: probability of a result at least as good as the
    %   actual one (small value on a win = lucky win).
    % ProbResultOrWorse: probability of a result at least as bad as the
    %   actual one (small value on a loss = unlucky loss).

    if final_score_main > final_score_opponent
        actual_points = 3;
        prob_actual = prob_win;
        prob_or_better = prob_win;
        prob_or_worse = 1;
    elseif final_score_main == final_score_opponent
        actual_points = 1;
        prob_actual = prob_draw;
        prob_or_better = prob_win + prob_draw;
        prob_or_worse = prob_draw + prob_loss;
    else
        actual_points = 0;
        prob_actual = prob_loss;
        prob_or_better = 1;
        prob_or_worse = prob_loss;
    end

    justice.ActualPoints = actual_points;
    justice.ProbActualResultClass = prob_actual;
    justice.ProbResultOrBetter = prob_or_better;
    justice.ProbResultOrWorse = prob_or_worse;
end
