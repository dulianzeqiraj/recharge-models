function S = rt_gauges(nb)
% Share of baseflow in runoff: measured rivers (rt_catchments) against the model cell.
% A river is compared with the model cell that holds the centre of its catchment (Australia) or its gauge
% (other countries). The ratio is baseflow index / share of the model. Catchments up to 10,000 km2 are used,
% about the size of a model cell. Rivers that receive 20% or more of their water as snow are left out of the
% main group, because the filter counts snowmelt as baseflow. Climate: P/PET of the half-degree cell, as for
% the field values.
% row    ratio by climate, for all rivers, by region and by country; geometric means f with each river counted
%        once, fb with each block of 5 x 5 degrees counted once, median m; 95% intervals from resampling the
%        blocks; map, mapb: the same means with the share of the map of Cheng et al. (2025) at the river
% runoff  runoff of the rivers over runoff of the model, the first of the three factors, without a map
% check  other choices of the rivers; 'first run' holds the five CAMELS tables with snow, the group used before
%        the rivers of GRDC-Caravan were added
if nargin < 1, nb = 4000; end
p = rt_paths();
G = load(p.rivers);  n = numel(G.lon);  R = 0;  Q = 0;
for k = 1:10
  M = load(fullfile(p.res, sprintf('model_fold%d.mat', k)), 'lon', 'lat', 'r_gw', 'runoff_total');
  R = R + M.r_gw / 10;  Q = Q + M.runoff_total / 10;
end
G.R = NaN(n, 1);  G.Q = NaN(n, 1);
for i = 1:n
  a = find(abs(M.lon - G.lon(i)) <= 0.5, 1);  b = find(abs(M.lat - G.lat(i)) <= 0.5, 1);
  if ~isempty(a) && ~isempty(b), G.R(i) = R(a, b);  G.Q(i) = Q(a, b); end
end
G.b = G.R ./ G.Q;  G.dq = log((G.q + 1) ./ (G.Q + 1));
[a, b] = rt_map(p, G.lon, G.lat);  G.map = b ./ a;  G.map(~(G.map > 0)) = NaN;

ok = ~isnan(G.b) & G.index > 0 & ~isnan(G.ai);           % an index of zero has no logarithm
u  = ok & G.area <= 10000;  dry = ~(G.snow >= 0.2);  first = G.table <= 5;
S.total = n;  S.no_model_cell = sum(isnan(G.b));  S.no_index = sum(~(G.index > 0));  S.larger = sum(ok & G.area > 10000);
S.snow = sum(u & ~dry);  S.used = sum(u & dry);
S.climate = {'humid', 'dry'};  S.row = {};  S.check = {};
hum = G.ai >= 0.5;  region = unique(G.region)';  land = unique(G.country)';
for c = 1:2
  w = u & hum == (c == 1);  s = S.climate{c};
  S.row{end + 1} = group(G, w & dry, s, 'all', nb);
  for k = 1:numel(region), S.row{end + 1} = group(G, w & dry & strcmp(G.region, region{k}), s, region{k}, nb); end
  for k = 1:numel(land),   S.row{end + 1} = group(G, w & dry & strcmp(G.country, land{k}), s, land{k}, nb); end
end
for c = 1:2
  w = hum == (c == 1);  s = S.climate{c};  v = (G.aitab >= 0.5) == (c == 1) & ~isnan(G.aitab);  H = G;  H.index = G.tabindex;
  S.check{end + 1} = group(G, u & w & first, s, 'first run', nb);
  S.check{end + 1} = group(G, u & w & dry & first, s, 'five tables', nb);
  S.check{end + 1} = group(G, u & w & dry & ~first, s, 'other countries', nb);
  S.check{end + 1} = group(G, u & w, s, 'with snow', nb);
  S.check{end + 1} = group(G, u & w & dry & ~(G.lakes >= 0.01), s, 'without lakes', nb);
  S.check{end + 1} = group(H, u & w & dry, s, 'index of the Australian table', nb);
  S.check{end + 1} = group(G, u & v & dry, s, 'P/PET of the tables', nb);
  S.check{end + 1} = group(G, ok & w & dry, s, 'any size', nb);
  S.check{end + 1} = group(G, u & w & dry & G.area <= 2500, s, 'up to 2500 km2', nb);
  for k = 1:numel(region), S.check{end + 1} = group(G, u & w & dry & ~strcmp(G.region, region{k}), s, ['without ' region{k}], nb); end
end
end

function g = group(G, k, climate, name, nb)
k = find(k);  g.climate = climate;  g.name = name;  g.n = numel(k);
y = log([G.index(k) ./ G.b(k), G.map(k) ./ G.b(k)]);
[~, id] = rt_blocks(G.lon(k), G.lat(k), 5);  m = max([id(:); 0]);  g.blocks = m;
if m == 0, return, end
w = accumarray(id, 1, [m 1]);  s = accumarray(id, y(:, 1), [m 1]);  a = s ./ w;
g.f = exp(sum(s) / sum(w));  g.fb = exp(mean(a));  g.m = exp(median(y(:, 1)));
if m > 1
  rt_rand('start', 3);  r = ceil(rt_rand(m, nb) * m);
  t = exp(rt_quant((sum(reshape(s(r), m, nb), 1) ./ sum(reshape(w(r), m, nb), 1))', [0.025 0.975]));  g.ci = t';
  t = exp(rt_quant(mean(reshape(a(r), m, nb), 1)', [0.025 0.975]));  g.cib = t';
else
  g.ci = [NaN NaN];  g.cib = [NaN NaN];                  % no interval from one block
end
j = ~isnan(y(:, 2));  g.map = exp(mean(y(j, 2)));  g.map_n = sum(j);
a = accumarray(id(j), y(j, 2), [m 1]) ./ accumarray(id(j), 1, [m 1]);  g.mapb = exp(mean(a(~isnan(a))));
g.index = mean(G.index(k));  g.share_model = mean(G.b(k));
k = k(~isnan(G.dq(k)));  if m > 1 && numel(k) > 1, rt_rand('start', 3);  g.runoff = rt_means(G.dq(k), G.lon(k), G.lat(k), nb); end
fprintf('%-5s %-30s n %4d (%2d) ratio %.2f [%.2f %.2f]  blocks once %.2f [%.2f %.2f]  median %.2f  map %.2f %.2f  index %.2f model %.2f\n', ...
  climate, name, g.n, g.blocks, g.f, g.ci, g.fb, g.cib, g.m, g.map, g.mapb, g.index, g.share_model);
end
