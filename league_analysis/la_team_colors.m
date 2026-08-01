function [fill_rgb, edge_rgb] = la_team_colors(team_name)
    % Club colours for plotting, as [fill, edge] RGB triples in 0-1.
    %
    % Two things this deliberately handles:
    %
    % 1. Light kits. Fulham, Tottenham and Leeds all play in white/yellow,
    %    which is invisible as a fill on a white figure background. Every
    %    team therefore gets an explicit edge colour, and the light-kit
    %    clubs get a dark brand-appropriate one (Spurs navy, Fulham black,
    %    Leeds navy) rather than a generic outline. That also separates
    %    Fulham from Tottenham, who would otherwise be identical white dots.
    %
    % 2. Unknown teams. Returns a neutral grey rather than erroring, so this
    %    still runs on a league whose clubs aren't listed here. The caller
    %    warns with the names so they can be added.
    %
    % NOTE: colour cannot uniquely identify a Premier League club -- roughly
    % eight teams here are some shade of red and seven some shade of blue.
    % Shades are the authentic club ones and are kept as distinct as honesty
    % allows, but the point labels remain the actual identifier; colour is
    % recognition support, not a legend.

    persistent fills edges
    if isempty(fills)
        fills = containers.Map('KeyType', 'char', 'ValueType', 'any');
        edges = containers.Map('KeyType', 'char', 'ValueType', 'any');

        charcoal = [0.15 0.15 0.15];

        % --- reds ---
        add('Arsenal',                hex('EF0107'), charcoal);
        add('Liverpool FC',           hex('C8102E'), charcoal);
        add('Manchester United',      hex('DA291C'), charcoal);
        add('Nottingham Forest',      hex('DD0000'), charcoal);
        add('Brentford',              hex('E30613'), charcoal);
        add('Bournemouth',            hex('B50E12'), charcoal);
        add('Southampton',            hex('D71920'), charcoal);
        add('Sunderland',             hex('EB172B'), charcoal);

        % --- clarets / maroons ---
        add('Aston Villa',            hex('670E36'), charcoal);
        add('West Ham United',        hex('7A263A'), charcoal);
        add('Burnley',                hex('6C1D45'), charcoal);

        % --- blues ---
        add('Chelsea',                hex('034694'), charcoal);
        add('Everton',                hex('003399'), charcoal);
        add('Brighton & Hove Albion', hex('0057B8'), charcoal);
        add('Crystal Palace',         hex('1B458F'), charcoal);
        add('Leicester City',         hex('003090'), charcoal);
        add('Ipswich Town',           hex('0044A9'), charcoal);
        % Sky blue is light enough to want a stronger edge.
        add('Manchester City',        hex('6CABDD'), hex('1C3F6E'));

        % --- black / gold ---
        add('Newcastle United',       hex('241F20'), charcoal);
        add('Wolverhampton',          hex('FDB913'), charcoal);

        % --- light kits: fill is near-invisible, edge does the work ---
        add('Tottenham Hotspur',      hex('FFFFFF'), hex('132257'));  % navy
        add('Fulham',                 hex('FFFFFF'), hex('000000'));  % black
        add('Leeds United',           hex('FFCD00'), hex('04264C'));  % navy
    end

    key = char(team_name);

    if isKey(fills, key)
        fill_rgb = fills(key);
        edge_rgb = edges(key);
    else
        fill_rgb = [0.62 0.62 0.62];
        edge_rgb = [0.15 0.15 0.15];
    end

    function add(name, f, e)
        fills(name) = f;
        edges(name) = e;
    end
end


function rgb = hex(h)
    rgb = double([hex2dec(h(1:2)), hex2dec(h(3:4)), hex2dec(h(5:6))]) / 255;
end
