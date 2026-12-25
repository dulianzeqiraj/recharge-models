function S = rt_methods(nb)
% Sixth step (plan_6.md). Baseflow index of the rivers with daily flow by five separations, and the share ratio
%   index / ((Rm + 1)/(Qm + 1))
% of eight global models with each of them. Columns of the index: LH 0.925, LH 0.95, LH 0.98, minima, limit 0.5.
if nargin < 1, nb = 4000; end
p = rt_paths();
f = fullfile(p.res, 'index_methods.mat');
if exist(f, 'file'), D = load(f);  B = D.B;  k = D.k; else, [B, k] = indices(p);  save(f, 'B', 'k', '-v7'); end
G = load(p.rivers);
S.method = {'LH 0.925', 'LH 0.95', 'LH 0.98', 'minima', 'limit 0.5'};
S.difference = max(abs(B(:, 1) - G.index(k)));                      % the first column is the index in use
S.model = {'CLM4.5', 'CWatM', 'H08', 'JULES-W1', 'LPJmL', 'MATSIRO', 'PCR-GLOBWB', 'WaterGAP2', 'mean of eight', 'H2MV'};
lon = G.lon(k);  lat = G.lat(k);  [R, Q] = rt_eight(p, lon, lat);       % not every river lies in a cell of H2MV
u = all(~isnan(R(:, 1:9)), 2) & all(~isnan(Q(:, 1:9)), 2) & all(B > 0, 2) & ~isnan(G.ai(k)) & ~isnan(G.q(k)) & G.area(k) <= 10000 & ~(G.snow(k) >= 0.2);
S.climate = {'humid', 'dry'};  S.row = {};  h = 0;
for c = 1:2
  w = find(u & (G.ai(k) >= 0.5) == (c == 1));
  for j = 1:5
    above = 0;
    for m = 1:10
      rt_rand('start', 6);  v = w(~isnan(R(w, m)));
      g = rt_means(log(B(v, j) .* (Q(v, m) + 1) ./ (R(v, m) + 1)), lon(v), lat(v), nb);
      g.climate = S.climate{c};  g.method = S.method{j};  g.model = S.model{m};  g.n = numel(v);  g.index = mean(B(v, j));
      g.above = g.lo > 1 && g.lob > 1;  if m < 9, above = above + g.above; end
      h = h + 1;  S.row{h} = g;
    end
    r = [S.row{h-9:h}];
    fprintf('%-5s %-9s n %4d (%3d) index %.3f above 1 in %d of 8 | %s | once %s\n', S.climate{c}, S.method{j}, g.n, g.blocks, g.index, above, ...
      sprintf('%.2f ', r.f), sprintf('%.2f ', r.fb));
    fprintf('      H2MV n %d %.2f [%.2f %.2f] | once %.2f [%.2f %.2f]\n', r(10).n, r(10).f, r(10).lo, r(10).hi, r(10).fb, r(10).lob, r(10).hib);
  end
end
fid = fopen(fullfile(p.res, 'methods.json'), 'w');  fprintf(fid, '%s\n', jsonencode(S));  fclose(fid);
end

function [B, k] = indices(p)
G = load(p.rivers);  k = find(G.table == 2 | G.table == 6);  B = NaN(numel(k), 5);
q = dlmread(fullfile(p.camels, 'streamflow_mmd.csv'), ',', 1, 3);  q(q < 0) = NaN;
a = find(G.table(k) == 2);
if numel(a) ~= size(q, 2), error('rt_methods: the Australian rivers do not match their table'); end
for i = 1:numel(a), B(a(i), :) = rt_separate(q(:, i)); end
[x, id] = rt_table(fullfile(p.grdc, 'attributes', 'grdc', 'attributes_other_grdc.csv'), ',', {'gauge_lon', 'gauge_lat', 'area', 'country'});
a = find(G.table(k) == 6);
for i = 1:numel(a)
  g = k(a(i));  j = find(x(:, 1) == G.lon(g) & x(:, 2) == G.lat(g) & x(:, 3) == G.area(g))';       % a place can hold two records
  for m = j
    file = fullfile(p.grdc, 'timeseries', 'csv', 'grdc', [id{m} '.csv']);
    if ~exist(file, 'file'), continue, end
    b = rt_separate(rt_daily(file));
    if abs(b(1) - G.index(g)) < 1e-9, B(a(i), :) = b;  break, end       % the record in use has the index of the table
  end
end
if any(isnan(B(:, 1))), fprintf('rivers without a record: %d\n', sum(isnan(B(:, 1)))); end
end
