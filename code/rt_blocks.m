function [list, id] = rt_blocks(lon, lat, deg)
% Rows of the table grouped in blocks of deg x deg degrees.
key = floor((lon + 180) / deg) * 1000 + floor((lat + 90) / deg);
[~, ~, id] = unique(key);
nb = max([id(:); 0]);  list = cell(nb, 1);
for i = 1:nb, list{i} = find(id == i); end
end
