function S = rt_natural(nb)
% Twelfth step (plan_12.md). Runoff ratio (q + 1)/(Qm + 1) of eight global models and their mean at rivers with little use of
% water. f, lo, hi: all cells or rivers; fb, lob, hib: each block of 5 x 5 degrees once.
if nargin < 1, nb = 4000; end
p = rt_paths();  G = load(p.rivers);  T = load(fullfile(p.res, 'field_table.mat'));  u = little(p, G);
[R, Q] = rt_eight(p, G.lon, G.lat);  R = R(:, 1:9);  Q = Q(:, 1:9);
main = G.area <= 10000 & ~(G.snow >= 0.2) & ~isnan(G.ai) & ~isnan(G.q) & G.index > 0 & all(~isnan(R), 2) & all(~isnan(Q), 2);
[Qo, Bo] = rt_map(p, T.lon, T.lat, T.use);  [a, b] = rt_eight(p, T.lon, T.lat);
f = T.use & ~isnan(T.R) & ~isnan(T.ai) & ~isnan(T.Rf) & ~isnan(Qo) & ~isnan(Bo) & all(~isnan(a(:, 1:8)), 2) & all(~isnan(b(:, 1:8)), 2);
D = rt_distance(T.lon, T.lat, G.lon, G.lat);  y = log((repmat(G.q, 1, 9) + 1) ./ (Q + 1));
S.model = {'CLM4.5', 'CWatM', 'H08', 'JULES-W1', 'LPJmL', 'MATSIRO', 'PCR-GLOBWB', 'WaterGAP2', 'mean of eight'};
S.climate = {'humid', 'dry'};  S.group = {'near the field sites', 'all rivers'};  S.rivers = {'little water use', 'without GRDC-Caravan', 'main group'};
sel = {u, u & G.table ~= 6, true(size(u))};  S.row = {};
for c = 1:2
  for k = 1:3
    v = main & sel{k} & (G.ai >= 0.5) == (c == 1);
    for g = 1:2
      if g == 1
        z = NaN(numel(f), 9);  nr = false(size(v));
        for i = find(f & (T.ai >= 0.5) == (c == 1))'
          j = find(v & D(i, :)' <= 100);  if ~isempty(j), z(i, :) = mean(y(j, :), 1);  nr(j) = true; end
        end
        w = find(~isnan(z(:, 1)));  z = z(w, :);  lon = T.lon(w);  lat = T.lat(w);
      else, w = find(v);  z = y(w, :);  lon = G.lon(w);  lat = G.lat(w);  nr = v; end
      rt_rand('start', 12);  r = rt_means(z, lon, lat, nb);  r.climate = S.climate{c};  r.group = S.group{g};  r.rivers = S.rivers{k};  r.n = numel(w);  r.n_rivers = sum(nr);
      r.table = accumarray(G.table(nr), 1, [6 1])';  r.too_much = r.hi < 1 & r.hib < 1;  r.too_little = r.lo > 1 & r.lob > 1;  S.row{end + 1} = r;
      fprintf('\n%s, %s, %s: n %d (%d), rivers %d, by table %s\n', r.climate, r.group, r.rivers, r.n, r.blocks, r.n_rivers, sprintf('%d ', r.table));
      for m = 1:9, fprintf('  %-13s %.2f [%.2f %.2f] once %.2f [%.2f %.2f] too much %d too little %d\n', S.model{m}, r.f(m), r.lo(m), r.hi(m), r.fb(m), r.lob(m), r.hib(m), r.too_much(m), r.too_little(m)); end
    end
  end
end
fid = fopen(fullfile(p.res, 'natural.json'), 'w');  fprintf(fid, '%s\n', jsonencode(S));  fclose(fid);
end

function u = little(p, G)
% Rivers with little use of water, from the attributes of the tables.
u = G.table == 1;
x = rt_table(fullfile(p.camels, 'CAMELS_AUS_Attributes&Indices_MasterTable.csv'), ',', {'impound_fac', 'flow_div_fac', 'lc05_irrcrop', 'lc06_irrpast', 'lc07_irrsuga'});
u(G.table == 2) = x(:, 1) == 0 & x(:, 2) == 0 & sum(x(:, 3:5), 2) <= 0.01;
g = @(s) fullfile(p.grdc, 'attributes', 'grdc', ['attributes_' s '_grdc.csv']);
[x, id] = rt_table(g('other'), ',', {'gauge_lon', 'gauge_lat', 'area'});  [y, i2] = rt_table(g('hydroatlas'), ',', {'ire_pc_sse'});
[ok, j] = ismember(id, i2);  z = NaN(numel(id), 1);  z(ok) = y(j(ok));
for i = find(G.table == 6)', k = x(:, 1) == G.lon(i) & x(:, 2) == G.lat(i) & x(:, 3) == G.area(i);  u(i) = max(z(k)) <= 1; end
end
