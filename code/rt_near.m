function S = rt_near(nb)
% Third step, part C (plan_3.md): recharge beyond baseflow with measured rivers near the field sites.
% For each field cell the rivers of the main group within a distance and in the same climate are taken: catchment
% up to 10,000 km2, snow below 20% of precipitation. Baseflow of a river: index x mean runoff.
%   direct    (Rf + 1)/(B + 1), B the geometric mean of the rivers
%   carried   ln(B + 1) of the map at the site + mean of ln(B + 1) of the river - ln(B + 1) of the map at the river.
%             The map of Cheng et al. (2025) gives the pattern, the rivers give the level.
% This factor contains no value of the model, so cells where the model is empty are used too.
% row    by climate: direct, carried, and with the map alone in the same cells (map). f, lo, hi: geometric means
%        over the cells with 95% intervals; fb, lob, hib: each block of 5 x 5 degrees counted once; m, mb: medians
%        depth: medians over the cells of field recharge and of the baseflow of the rivers around them, mm/yr
% split  cells with a value of the model: field / model = runoff x share of baseflow x recharge beyond baseflow, with
%        runoff and baseflow of the rivers carried to the site
% added  the row 'all' again with another depth of water added before dividing (1 mm in the plan)
if nargin < 1, nb = 4000; end
p = rt_paths();
T = load(fullfile(p.res, 'field_table.mat'));  G = load(p.rivers);
u = T.use & ~isnan(T.ai) & ~isnan(T.Rf);
[X.Q, X.B] = rt_map(p, T.lon, T.lat, u);  [Qr, Br] = rt_map(p, G.lon, G.lat);  G.B = G.index .* G.q;
g  = G.area <= 10000 & ~(G.snow >= 0.2) & ~isnan(G.B) & ~isnan(G.ai);
X.R = T.R;  X.b = T.R ./ mean(T.Qm, 2);  X.D = rt_distance(T.lon, T.lat, G.lon, G.lat);  X = logs(X, T, G, Qr, Br, 1);

vir = ~cellfun('isempty', strfind(T.ref, 'hydrologic cycle in Virginia'));
own = ~strcmp(T.m, 'baseflow') & ~strcmp(T.m, 'model');  all1 = true(size(u));  mod1 = ~isnan(T.R);
sel = {'all', all1, 100, g; 'within 50 km', all1, 50, g; 'within 200 km', all1, 200, g; ...
       'method recorded', ~strcmp(T.m, 'none'), 100, g; 'without baseflow and models', own, 100, g; 'without Virginia', ~vir, 100, g; ...
       'value of the model', mod1, 100, g; 'model empty', ~mod1, 100, g; 'rivers of the five tables', all1, 100, g & G.table <= 5; ...
       'chloride', strcmp(T.m, 'CMB'), 100, g; 'water balance', strcmp(T.m, 'balance'), 100, g; ...
       'Africa', strcmp(T.cont, 'Africa'), 100, g; 'Australia', strcmp(T.cont, 'Australia'), 100, g; ...
       'North America', strcmp(T.cont, 'North America'), 100, g; 'other regions', ~ismember(T.cont, {'Africa', 'Australia', 'North America'}), 100, g};
S.field_cells = [sum(u & T.ai >= 0.5), sum(u & T.ai < 0.5)];  S.rivers = [sum(g & G.ai >= 0.5), sum(g & G.ai < 0.5)];
S.climate = {'humid', 'dry'};  S.row = {};  S.split = {};
for c = 1:2
  for k = 1:size(sel, 1)
    [y, nr, z] = near(X, u & sel{k, 2} & (T.ai >= 0.5) == (c == 1), sel{k, 4} & (G.ai >= 0.5) == (c == 1), sel{k, 3});
    q = find(~isnan(y(:, 1)));  if isempty(q), continue, end
    r = struct('climate', S.climate{c}, 'name', sel{k, 1}, 'n', numel(q), 'rivers', median(nr(q)), 'depth', [median(T.Rf(q)), median(exp(X.rf(q) - y(q, 1)) - 1)]);
    rt_rand('start', 4);  r.direct = rt_means(y(q, 1), T.lon(q), T.lat(q), nb);
    v = find(~isnan(y(:, 2)));  r.n_map = numel(v);
    rt_rand('start', 4);  w = rt_means(y(v, 2:4), T.lon(v), T.lat(v), nb);
    name = fieldnames(w);
    for j = 1:numel(name)
      x = w.(name{j});  if numel(x) == 1, x = [x x x]; end                % number of blocks
      r.carried.(name{j}) = x(1);  r.map.(name{j}) = x(2);  r.level.(name{j}) = x(3);
    end
    S.row{end + 1} = r;
    fprintf('%-5s %-28s n %3d (%2d) rivers %4.1f | direct %.2f [%.2f %.2f] once %.2f [%.2f %.2f] | carried %.2f [%.2f %.2f] once %.2f [%.2f %.2f] | map %.2f %.2f\n', ...
      r.climate, r.name, r.n, r.direct.blocks, r.rivers, r.direct.f, r.direct.lo, r.direct.hi, r.direct.fb, r.direct.lob, r.direct.hib, ...
      r.carried.f, r.carried.lo, r.carried.hi, r.carried.fb, r.carried.lob, r.carried.hib, r.map.f, r.map.fb);
    if any(strcmp(sel{k, 1}, {'all', 'Africa', 'Australia', 'North America', 'without Virginia'}))
      v = find(~isnan(z(:, 1)));  if numel(v) < 2, continue, end
      rt_rand('start', 4);  w = rt_means(z(v, :), T.lon(v), T.lat(v), nb);  w.climate = S.climate{c};  w.name = sel{k, 1};  w.n = numel(v);
      S.split{end + 1} = w;
      fprintf('%-5s %-28s n %3d (%2d) ratio %.2f = %.2f x %.2f x %.2f | once %.2f = %.2f x %.2f x %.2f\n', w.climate, ['  split, ' w.name], w.n, w.blocks, w.f, w.fb);
    end
  end
end
S.added = {};
for h = [0.1 5 10]
  Y = logs(X, T, G, Qr, Br, h);
  for c = 1:2
    y = near(Y, u & (T.ai >= 0.5) == (c == 1), g & (G.ai >= 0.5) == (c == 1), 100);  v = find(~isnan(y(:, 2)));
    rt_rand('start', 4);  w = rt_means(y(v, 1:2), T.lon(v), T.lat(v), nb);  w.climate = S.climate{c};  w.depth = h;  w.n = numel(v);
    S.added{end + 1} = w;
    fprintf('%-5s %4.1f mm added: direct %.2f %.2f  carried %.2f [%.2f %.2f] once %.2f [%.2f %.2f]\n', w.climate, h, w.f(1), w.fb(1), w.f(2), w.lo(2), w.hi(2), w.fb(2), w.lob(2), w.hib(2));
  end
end
a = S.row{1}.carried;  d = S.row{1}.direct;                                      % the rule of plan_3.md
if a.lo > 1 && a.lob > 1, S.decision = 'something beyond baseflow is needed';  bad = d.hib < 1;
elseif a.lo <= 1 && a.lob <= 1 && a.hi >= 1 && a.hib >= 1 && a.hi < 1.25 && a.hib < 1.25, S.decision = 'one outlet is enough';  bad = d.lob > 1 || d.hib < 1;
else, S.decision = 'undecided';  bad = false; end
if bad, S.decision = 'undecided'; end
fprintf('humid climates: %s\n', S.decision);
end

function X = logs(X, T, G, Qr, Br, h)
% Logarithms with a depth h (mm) added: field recharge, baseflow of the rivers, and river against map.
X.h = h;  X.rf = log(T.Rf + h);  X.lb = log(G.B + h);
X.db = X.lb - log(Br + h);  X.dq = log(G.q + h) - log(Qr + h);
end

function [y, nr, z] = near(X, cells, rivers, km)
% y: logarithm of field recharge over baseflow, direct, carried, with the map alone, and river over map
% z: logarithm of field / model and of its three factors;  nr: number of rivers
n = numel(cells);  y = NaN(n, 4);  z = NaN(n, 4);  nr = zeros(n, 1);
for i = find(cells)'
  j = find(rivers & X.D(i, :)' <= km);  nr(i) = numel(j);
  if isempty(j), continue, end
  y(i, 1) = X.rf(i) - mean(X.lb(j));
  j = j(~isnan(X.db(j)) & ~isnan(X.dq(j)));
  if isempty(j) || isnan(X.B(i)), continue, end
  bs = log(X.B(i) + X.h) + mean(X.db(j));                  % baseflow and runoff of the rivers at the site
  qs = exp(log(X.Q(i) + X.h) + mean(X.dq(j))) - X.h;
  y(i, 2:4) = [X.rf(i) - bs, X.rf(i) - log(X.B(i) + X.h), mean(X.db(j))];
  if ~isnan(X.R(i))
    r = log(X.R(i) + X.h);  s = log(X.b(i) * qs + X.h);
    z(i, :) = [X.rf(i) - r, s - r, bs - s, X.rf(i) - bs];
  end
end
end
