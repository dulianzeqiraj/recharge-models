function S = rt_precipitation(nb)
% Tenth step (plan_10.md). Is the runoff of the eight models too high because of the precipitation they were given?
% For each river the curve of Turc and Mezentsev, E = P E0 / (P^n + E0^n)^(1/n), Q = P - E, gets the n that returns the
% measured runoff; then the precipitation of the models takes the place of the measured one, which gives Q*.
%   rain       (Pr + 1)/(Pm + 1), precipitation of the catchment over that of the models
%   row        columns of f, lo, hi, fb, lob, hib:  1 runoff, (Qr + 1)/(Qm + 1);  2 corrected, (Q* + 1)/(Qm + 1);
%              3 the same with n = 2 for all rivers;  4 runoff coefficient, (Qr/Pr)/(Qm/Pm)
% group 'all rivers': the main group of the fifth step;  'near the field sites': within 100 km, averaged by cell
if nargin < 1, nb = 4000; end
p = rt_paths();  G = load(p.rivers);  T = load(fullfile(p.res, 'field_table.mat'));
[Pr, E0] = rt_river_climate(p, G);
Pm = rt_pick(fullfile(p.isimip, 'pr.csv'), floor(G.lon * 2) / 2 + 0.25, floor(G.lat * 2) / 2 + 0.25);
[R, Q] = rt_eight(p, G.lon, G.lat);
main = G.area <= 10000 & ~(G.snow >= 0.2) & ~isnan(G.ai) & ~isnan(G.q) & G.index > 0 & all(~isnan(R(:, 1:9)), 2) & all(~isnan(Q(:, 1:9)), 2);
have = main & Pr > 0 & E0 > 0 & Pm > 0;  n = rt_curve(G.q, Pr, E0);  u = have & ~isnan(n);
S.rivers = [sum(main), sum(have), sum(have & G.q >= Pr), sum(have & G.q <= Pr - E0), sum(u)];
fprintf('main group %d, with precipitation %d, runoff above it %d, below P - E0 %d, used %d\n', S.rivers);
own = rt_curve_flow(Pm, E0, n);  two = G.q .* (rt_curve_flow(Pm, E0, 2) + 1) ./ (rt_curve_flow(Pr, E0, 2) + 1);            % with n = 2: only the change is taken
S.model = {'CLM4.5', 'CWatM', 'H08', 'JULES-W1', 'LPJmL', 'MATSIRO', 'PCR-GLOBWB', 'WaterGAP2', 'mean of eight'};
S.climate = {'humid', 'dry'};  S.group = {'all rivers', 'near the field sites', 'all rivers, without GRDC-Caravan', 'near the field sites, without GRDC-Caravan'};
D = rt_distance(T.lon, T.lat, G.lon, G.lat);
[Qo, Bo] = rt_map(p, T.lon, T.lat, T.use);  f = T.use & ~isnan(T.R) & ~isnan(T.ai) & ~isnan(T.Rf) & ~isnan(Qo) & ~isnan(Bo);
[a, b] = rt_eight(p, T.lon, T.lat);  f = f & all(~isnan(a(:, 1:8)), 2) & all(~isnan(b(:, 1:8)), 2);
rain = log((Pr + 1) ./ (Pm + 1));  S.rain = {};  S.row = {};
S.n = rt_quant(n(u & G.ai >= 0.5), [0.1 0.5 0.9])';  S.n(2, :) = rt_quant(n(u & G.ai < 0.5), [0.1 0.5 0.9])';
for c = 1:2
  for k = 1:4
    v = u & (G.ai >= 0.5) == (c == 1);  if k > 2, v = v & G.table < 6; end
    for m = 0:9
      if m == 0, y = rain;
      else, y = log([(G.q + 1) ./ (Q(:, m) + 1), (own + 1) ./ (Q(:, m) + 1), (two + 1) ./ (Q(:, m) + 1), (G.q ./ Pr) ./ (max(Q(:, m), 0.01) ./ Pm)]); end
      if mod(k, 2) == 1, w = find(v);  z = y(w, :);  lon = G.lon(w);  lat = G.lat(w);
      else, z = near(y, D, f & (T.ai >= 0.5) == (c == 1), v);  w = find(~isnan(z(:, 1)));  z = z(w, :);  lon = T.lon(w);  lat = T.lat(w); end
      rt_rand('start', 10);  r = rt_means(z, lon, lat, nb);  r.climate = S.climate{c};  r.group = S.group{k};  r.n = numel(w);
      if m == 0
        r.right = min(r.lo, r.lob) >= 0.90 && max(r.hi, r.hib) <= 1.11;  S.rain{end + 1} = r;
        fprintf('%-5s %-42s n %4d (%3d) rain %.2f [%.2f %.2f] once %.2f [%.2f %.2f] right %d\n', r.climate, r.group, r.n, r.blocks, r.f, r.lo, r.hi, r.fb, r.lob, r.hib, r.right);
      else
        r.model = S.model{m};  r.side = side(r, 1);  r.verdict = verdict(r);  S.row{end + 1} = r;
        fprintf('      %-13s runoff %.2f [%.2f %.2f] once %.2f [%.2f %.2f] | corrected %.2f [%.2f %.2f] once %.2f [%.2f %.2f] | n = 2 %.2f once %.2f | coefficient %.2f once %.2f | %s\n', r.model, ...
          r.f(1), r.lo(1), r.hi(1), r.fb(1), r.lob(1), r.hib(1), r.f(2), r.lo(2), r.hi(2), r.fb(2), r.lob(2), r.hib(2), r.f(3), r.fb(3), r.f(4), r.fb(4), r.verdict);
      end
    end
  end
end
S.region = {};  place = unique(G.region)';
for c = 1:2
  for k = 1:numel(place)
    w = find(u & (G.ai >= 0.5) == (c == 1) & strcmp(G.region, place{k}));  if numel(w) < 5, continue, end
    rt_rand('start', 10);  r = rt_means(rain(w), G.lon(w), G.lat(w), nb);  r.climate = S.climate{c};  r.region = place{k};  r.n = numel(w);  S.region{end + 1} = r;
    fprintf('rain by region %-5s %-26s n %4d (%2d) %.2f [%.2f %.2f] once %.2f [%.2f %.2f]\n', r.climate, r.region, r.n, r.blocks, r.f, r.lo, r.hi, r.fb, r.lob, r.hib);
  end
end
fid = fopen(fullfile(p.res, 'precipitation.json'), 'w');  fprintf(fid, '%s\n', jsonencode(S));  fclose(fid);
end

function k = side(r, j)
k = (r.lo(j) > 1 && r.lob(j) > 1) - (r.hi(j) < 1 && r.hib(j) < 1);          % -1 too much runoff, 1 too little, 0 undecided
end

function v = verdict(r)
v = '-';  a = side(r, 1);  if a == 0, return, end
if side(r, 2) == a, v = 'not from the rain';
elseif r.lo(2) <= 1 && r.hi(2) >= 1 && r.lob(2) <= 1 && r.hib(2) >= 1, v = 'may come from the rain';
else, v = 'undecided'; end
end

function z = near(y, D, cells, rivers)
z = NaN(numel(cells), size(y, 2));
for i = find(cells)'
  j = find(rivers & D(i, :)' <= 100);  if ~isempty(j), z(i, :) = mean(y(j, :), 1); end
end
end
