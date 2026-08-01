function clean_name = sa_sanitize_filename(input_name)
    % Standalone copy of sanitize_filename for the season_analysis folder.

    clean_name = lower(string(input_name));

    clean_name = regexprep(clean_name, '[\s\-]+', '_');
    clean_name = regexprep(clean_name, '[^a-z0-9_]', '');
    clean_name = regexprep(clean_name, '_+', '_');
    clean_name = regexprep(clean_name, '^_+|_+$', '');

    if clean_name == ""
        clean_name = "unnamed";
    end
end
