function [prob_win, prob_draw, prob_loss] = sa_outcome_probs(score_for, score_against, remaining_for_xg, remaining_against_xg)
    % Full-time W/D/L probabilities from the main team's perspective, given
    % the current score and the xG values of the remaining shots per side.

    pmf_for = sa_poisson_binomial_pmf(remaining_for_xg);
    pmf_against = sa_poisson_binomial_pmf(remaining_against_xg);

    prob_win = 0;
    prob_draw = 0;
    prob_loss = 0;

    for gF = 0:(length(pmf_for) - 1)
        for gA = 0:(length(pmf_against) - 1)
            p = pmf_for(gF + 1) * pmf_against(gA + 1);

            final_for = score_for + gF;
            final_against = score_against + gA;

            if final_for > final_against
                prob_win = prob_win + p;
            elseif final_for == final_against
                prob_draw = prob_draw + p;
            else
                prob_loss = prob_loss + p;
            end
        end
    end
end
