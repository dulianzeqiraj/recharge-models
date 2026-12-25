function S = rt_response(nb)
% Eleventh step, part B (plan_11.md). What a wrong runoff does to the response of the runoff, and of recharge with a constant
% share, to a change of rain. The curve of rt_curve_flow is fitted twice at each river: to the measured rain and runoff, and
% to the rain and the runoff of the model; the potential evaporation is that of the river. Columns of f, lo, hi, ...:
%   1  elasticity of the model / elasticity of the river, runoff of the files
%   2  the same with the runoff of the balance, Qb = P - a E, a from rt_months (seven models, see rt_balance)
%   river, change    elasticity of the river and of the model, and the change of the runoff (percent) when the rain falls by 10%:
%                    geometric means of Q(0.9 P)/Q(P), river and model
if nargin < 1, nb = 4000; end
p = rt_paths();  G = load(p.rivers);  T = load(fullfile(p.res, 'field_table.mat'));  [Pr, E0] = rt_river_climate(p, G);
x = floor(G.lon * 2) / 2 + 0.25;  z = floor(G.lat * 2) / 2 + 0.25;  Pm = rt_pick(fullfile(p.isimip, 'pr.csv'), x, z);
[R, Q] = rt_eight(p, G.lon, G.lat);  Q = Q(:, 1:9);  dirs = {'clm45', 'cwatm', 'h08', 'jules-w1', 'lpjml', '', 'pcr-globwb', 'watergap2'};  Qb = NaN(size(Q));
for m = [1:5 7 8]
  q = Pm - rt_months(dirs{m}) * rt_flux(p, dirs{m}, 'evap', x, z);  q(~(abs(q - Q(:, m)) <= Pm / 4)) = NaN;  Qb(:, m) = max(q, q * 0);
end
Qb(:, 9) = mean(Qb(:, [1:5 7 8]), 2);                                                                 % mean of seven
S.model = {'CLM4.5', 'CWatM', 'H08', 'JULES-W1', 'LPJmL', 'MATSIRO', 'PCR-GLOBWB', 'WaterGAP2', 'mean'};
S.climate = {'humid', 'dry'};  S.group = {'near the field sites', 'all rivers'};  S.row = {};
main = G.area <= 10000 & ~(G.snow >= 0.2) & ~isnan(G.ai) & ~isnan(G.q) & G.index > 0 & all(~isnan(R(:, 1:9)), 2) & all(~isnan(Q), 2);
[nr, er] = rt_curve(G.q, Pr, E0);  main = main & ~isnan(nr);  cr = rt_curve_flow(0.9 * Pr, E0, nr) ./ G.q;
D = rt_distance(T.lon, T.lat, G.lon, G.lat);  [Qo, Bo] = rt_map(p, T.lon, T.lat, T.use);
f = T.use & ~isnan(T.R) & ~isnan(T.ai) & ~isnan(T.Rf) & ~isnan(Qo) & ~isnan(Bo);  [a, b] = rt_eight(p, T.lon, T.lat);
f = f & all(~isnan(a(:, 1:8)), 2) & all(~isnan(b(:, 1:8)), 2);
for c = 1:2
  for k = 1:2
    for m = 1:9
      y = NaN(numel(er), 6);
      for j = 1:2
        if j == 1, q = Q(:, m); else, q = Qb(:, m); end
        [n, e] = rt_curve(q, Pm, E0);  v = ~isnan(n);  y(v, 3 * j - 2) = log(e(v) ./ er(v));                       % ratio of the elasticities
        y(v, 3 * j - 1) = log(e(v));  y(v, 3 * j) = log(rt_curve_flow(0.9 * Pm(v), E0(v), n(v)) ./ q(v));
      end
      y = [y, log(er), log(cr)];  v = main & (G.ai >= 0.5) == (c == 1);  r = struct();
      for j = 1:2
        o = [3 * j - 2, 3 * j - 1, 3 * j, 7, 8];  w = v & ~isnan(y(:, 3 * j - 2));  if ~any(w), r.n(j) = 0;  continue, end
        if k == 1, u = near(y(:, o), D, f & (T.ai >= 0.5) == (c == 1), w);  i = find(~isnan(u(:, 1)));  u = u(i, :);  lon = T.lon(i);  lat = T.lat(i);
        else, i = find(w);  u = y(i, o);  lon = G.lon(i);  lat = G.lat(i); end
        rt_rand('start', 11);  g = rt_means(u, lon, lat, nb);  r.n(j) = numel(i);  r.rivers(j) = sum(w);  r.blocks(j) = g.blocks;
        for s = {'f', 'lo', 'hi', 'fb', 'lob', 'hib'}, r.(s{1})(j) = g.(s{1})(1); end
        r.model_e(j, :) = [g.f(2), g.fb(2)];  r.river_e(j, :) = [g.f(4), g.fb(4)];
        r.model_change(j, :) = 100 * ([g.f(3), g.fb(3)] - 1);  r.river_change(j, :) = 100 * ([g.f(5), g.fb(5)] - 1);
      end
      r.climate = S.climate{c};  r.group = S.group{k};  r.model = S.model{m};  r.verdict = 'undecided';
      if r.hi(1) < 1 && r.hib(1) < 1, r.verdict = 'reacts too weakly'; elseif r.lo(1) > 1 && r.lob(1) > 1, r.verdict = 'reacts too strongly'; end
      S.row{end + 1} = r;
      fprintf('%-5s %-20s %-10s n %4d (%3d) ratio %.2f [%.2f %.2f] once %.2f [%.2f %.2f] %-19s | river %.2f model %.2f | rain -10%%: river %.1f%% model %.1f%% (once %.1f %.1f)', r.climate, r.group, r.model, ...
        r.n(1), r.blocks(1), r.f(1), r.lo(1), r.hi(1), r.fb(1), r.lob(1), r.hib(1), r.verdict, r.river_e(1, 1), r.model_e(1, 1), r.river_change(1, 1), r.model_change(1, 1), r.river_change(1, 2), r.model_change(1, 2));
      if r.n(2) > 0, fprintf(' | with Qb %.2f [%.2f %.2f] once %.2f [%.2f %.2f]', r.f(2), r.lo(2), r.hi(2), r.fb(2), r.lob(2), r.hib(2)); end
      fprintf('\n');
    end
  end
end
fid = fopen(fullfile(p.res, 'response.json'), 'w');  fprintf(fid, '%s\n', jsonencode(S));  fclose(fid);
end

function z = near(y, D, cells, rivers)
z = NaN(numel(cells), size(y, 2));
for i = find(cells)'
  j = find(rivers & D(i, :)' <= 100);  if ~isempty(j), z(i, :) = mean(y(j, :), 1); end
end
end
