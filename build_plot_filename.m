function filename = build_plot_filename(teamA_name, teamB_name, plot_type)
    teamA_clean = sanitize_filename(teamA_name);
    teamB_clean = sanitize_filename(teamB_name);
    plot_type_clean = sanitize_filename(plot_type);

    filename = sprintf('%s_vs_%s_%s.png', ...
        teamA_clean, teamB_clean, plot_type_clean);
end
