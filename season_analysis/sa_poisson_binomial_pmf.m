function pmf = sa_poisson_binomial_pmf(p)
    % Standalone copy of poisson_binomial_pmf for the season_analysis folder.

    pmf = 1;

    for i = 1:length(p)
        shot_p = p(i);
        pmf = conv(pmf, [1 - shot_p, shot_p]);
    end

    pmf(abs(pmf) < 1e-15) = 0;
    pmf = pmf / sum(pmf);
end
