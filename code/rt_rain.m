function P = rt_rain(lon, lat)
% Precipitation (W5E5, mm/yr) of half-degree cells, from table 3 of Wan et al. (2024).
p = rt_paths();
fid = fopen(p.grid, 'r');
if fid < 0, error('rt_rain: cannot open %s', p.grid); end
head = strsplit(strtrim(fgetl(fid)), ',');
c = find(strcmp(head, 'prep_cont_w5e5'), 1);
t = fread(fid, Inf, 'char=>char')';
fclose(fid);
t = strrep(t, 'NA', 'NaN');
kind = repmat({'%f'}, 1, numel(head));
kind{strcmp(head, 'group')} = '%s';                     % this column holds a word
fmt = [kind{:}];
A = textscan(t, fmt, 'Delimiter', ',');
gx = A{1};  gy = A{2};  gp = A{c};
M = NaN(720, 360);
M(sub2ind(size(M), round((gx + 179.75) * 2) + 1, round((gy + 89.75) * 2) + 1)) = gp;
P = M(sub2ind(size(M), round((lon + 179.75) * 2) + 1, round((lat + 89.75) * 2) + 1));
end
