function sheets = sa_discover_sheets(published_url)
    % Discover every sheet (name + gid) in a published Google Sheets workbook.
    %
    % published_url can be any published link for the workbook, e.g.
    %   .../pub?output=csv   or   .../pubhtml
    % The workbook overview page (pubhtml) embeds a JS array with one entry
    % per sheet: items.push({name: "villa_a", ..., gid: "506319504", ...}).

    base_url = regexprep(string(published_url), '/pub(html)?(\?.*)?$', '');
    pubhtml_url = base_url + "/pubhtml";

    html = webread(pubhtml_url);

    tokens = regexp(html, ...
        'items\.push\(\{name: "([^"]+)".*?gid: "(-?\d+)"', 'tokens');

    if isempty(tokens)
        error('Could not find any sheets in the published workbook page: %s', pubhtml_url);
    end

    num_sheets = length(tokens);

    names = strings(num_sheets, 1);
    gids = strings(num_sheets, 1);

    for i = 1:num_sheets
        names(i) = string(tokens{i}{1});
        gids(i) = string(tokens{i}{2});
    end

    sheets.Names = names;
    sheets.Gids = gids;
    sheets.CsvUrls = base_url + "/pub?gid=" + gids + "&single=true&output=csv";
end
