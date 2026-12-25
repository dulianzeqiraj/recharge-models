function S = rt_describe()
% Numbers that describe the data of the article: field cells by climate, continent and method, rivers by table and region.
p = rt_paths();  T = load(fullfile(p.res, 'field_table.mat'));  G = load(p.rivers);
S.table_cells = numel(T.lon);  S.table_kept = sum(T.use);
f = T.use & ~isnan(T.R) & ~isnan(T.ai) & ~isnan(T.Rf);  [Qo, Bo] = rt_map(p, T.lon, T.lat, f);  f = f & ~isnan(Qo) & ~isnan(Bo);
[a, b] = rt_eight(p, T.lon, T.lat);  f = f & all(~isnan(a(:, 1:8)), 2) & all(~isnan(b(:, 1:8)), 2);
[R, Q] = rt_eight(p, G.lon, G.lat);
g = G.area <= 10000 & ~(G.snow >= 0.2) & ~isnan(G.ai) & ~isnan(G.q) & G.index > 0 & all(~isnan(R(:, 1:9)), 2) & all(~isnan(Q(:, 1:9)), 2);
S.climate = {'humid', 'dry'};  S.continent = unique(T.cont(f))';  S.method = {'WTF', 'CMB', 'tracer', 'balance', 'soil', 'model', 'baseflow', 'other', 'none'};
S.region = unique(G.region)';  S.river_table = {'United States', 'Australia', 'Brazil', 'India', 'Switzerland', 'GRDC-Caravan'};
S.rivers_all = numel(G.lon);  S.rivers_main = sum(g);  S.countries = numel(unique(G.country(g)));
D = rt_distance(T.lon, T.lat, G.lon, G.lat);
S.source = {'Crosbie et al. (2010), Australia', 'Sanford et al. (2012), Virginia'};
cro = ~cellfun('isempty', strfind(T.ref, 'dataset of field based recharge estimates in Australia'));  san = ~cellfun('isempty', strfind(T.ref, 'hydrologic cycle in Virginia'));
for c = 1:2
  k = f & (T.ai >= 0.5) == (c == 1);  h = g & (G.ai >= 0.5) == (c == 1);
  [~, id] = rt_blocks(T.lon(k), T.lat(k), 5);  S.field.n(c) = sum(k);  S.field.blocks(c) = max(id);
  S.field.studies(c) = numel(unique(T.ref(k)));
  for i = 1:numel(S.continent), S.field.continent(c, i) = sum(k & strcmp(T.cont, S.continent{i})); end
  for i = 1:numel(S.method), S.field.method(c, i) = sum(k & strcmp(T.m, S.method{i})); end
  S.field.source(c, :) = [sum(k & cro), sum(k & san)];  S.field.source_none(c) = sum(k & cro & strcmp(T.m, 'none'));  S.field.source_balance(c) = sum(k & san & strcmp(T.m, 'balance'));
  S.field.recharge(c, :) = rt_quant(T.Rf(k), [0.25 0.5 0.75]);  S.field.p_pet(c, :) = rt_quant(T.ai(k), [0.05 0.5 0.95]);
  S.field.rain(c, :) = rt_quant(T.Pw(k), [0.25 0.5 0.75]);
  [~, id] = rt_blocks(G.lon(h), G.lat(h), 5);  S.rivers.n(c) = sum(h);  S.rivers.blocks(c) = max(id);
  for i = 1:6, S.rivers.table(c, i) = sum(h & G.table == i); end
  for i = 1:numel(S.region), S.rivers.region(c, i) = sum(h & strcmp(G.region, S.region{i})); end
  S.rivers.area(c, :) = rt_quant(G.area(h), [0.05 0.5 0.95]);  S.rivers.runoff(c, :) = rt_quant(G.q(h), [0.25 0.5 0.75]);  S.rivers.index(c, :) = rt_quant(G.index(h), [0.25 0.5 0.75]);
  e = D(k, h) <= 100;  m = sum(e, 2);  S.near.cells(c) = sum(m > 0);  S.near.rivers(c) = sum(any(e, 1));  S.near.each(c, :) = rt_quant(m(m > 0), [0.25 0.5 0.75]);
  fprintf('%s: %d field cells in %d blocks from %d studies, recharge %s mm/yr, rain %s; rivers %d in %d blocks, area %s km2, runoff %s; near %d cells, %d rivers, %s for each cell\n', ...
    S.climate{c}, S.field.n(c), S.field.blocks(c), S.field.studies(c), mat2str(S.field.recharge(c, :), 3), mat2str(S.field.rain(c, :), 4), S.rivers.n(c), S.rivers.blocks(c), mat2str(S.rivers.area(c, :), 4), ...
    mat2str(S.rivers.runoff(c, :), 3), S.near.cells(c), S.near.rivers(c), mat2str(S.near.each(c, :), 3));
end
B = rt_index_all(p, G);  t = [1 3 4 5];                                              % own index (0.925) against the published one
for i = 1:4
  h = g & G.table == t(i) & ~isnan(B(:, 1));  d = B(h, 1) - G.tabindex(h);
  S.index.table{i} = S.river_table{t(i)};  S.index.n(i) = sum(h);  S.index.within(i) = mean(abs(d) <= 0.05);  S.index.median(i) = median(d);
  fprintf('%s: %d rivers, own index within 0.05 of the published one in %.1f%%, median difference %.4f\n', S.index.table{i}, S.index.n(i), 100 * S.index.within(i), S.index.median(i));
end
fid = fopen(fullfile(p.res, 'describe.json'), 'w');  fprintf(fid, '%s\n', jsonencode(S));  fclose(fid);
end
