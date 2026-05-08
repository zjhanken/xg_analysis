function out = format_table_value(value, format_string)
    if isnan(value)
        out = "N/A";
    else
        out = sprintf(format_string, value);
    end
end
