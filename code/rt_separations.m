function S = rt_separations(nb)
% Ninth step (plan_9.md). Four separations of the daily flow for the rivers of all six tables.
% share     index / ((Rm + 1)/(Qm + 1)) for eight global models, their mean and H2MV; all rivers of the main group
% above     number of the eight models with the whole interval above 1 in both weightings, for each separation
% near      field recharge over the baseflow of the rivers within 100 km, (Rf + 1)/(B + 1); one column for each separation.
%           The baseflow of a river is carried to the site with the pattern of the map (Cheng et al., 2025)
% contrast  near: dry climates over humid climates
% check     near with other choices, for information
% region    runoff of the rivers over runoff of the model, (q + 1)/(Qm + 1), by region, for information
if nargin < 1, nb = 4000; end
p = rt_paths();  G = load(p.rivers);  B = rt_index_all(p, G);
S.method = {'LH 0.925', 'LH 0.95', 'LH 0.98', 'minima'};  S.climate = {'humid', 'dry'};
S.model = {'CLM4.5', 'CWatM', 'H08', 'JULES-W1', 'LPJmL', 'MATSIRO', 'PCR-GLOBWB', 'WaterGAP2', 'mean of eight', 'H2MV'};
[R, Q] = rt_eight(p, G.lon, G.lat);
main = G.area <= 10000 & ~(G.snow >= 0.2) & ~isnan(G.ai) & ~isnan(G.q) & G.index > 0;
main = main & all(~isnan(R(:, 1:9)), 2) & all(~isnan(Q(:, 1:9)), 2);
u = main & all(B > 0, 2);  S.rivers = [sum(main & G.ai >= 0.5), sum(main & G.ai < 0.5); sum(u & G.ai >= 0.5), sum(u & G.ai < 0.5)];
fprintf('main group %d humid, %d dry; with four separations %d and %d\n', S.rivers');

S.share = {};  S.above = zeros(2, 4);                                                          % A
for c = 1:2
  for m = 1:10
    w = find(u & (G.ai >= 0.5) == (c == 1) & ~isnan(R(:, m)));  rt_rand('start', 9);
    r = rt_means(log(B(w, :)) - repmat(log((R(w, m) + 1) ./ (Q(w, m) + 1)), 1, 4), G.lon(w), G.lat(w), nb);
    r.climate = S.climate{c};  r.model = S.model{m};  r.n = numel(w);  r.index = mean(B(w, :), 1);
    if m <= 8, S.above(c, :) = S.above(c, :) + (r.lo > 1 & r.lob > 1); end
    S.share{end + 1} = r;  show(sprintf('share %-5s %-13s', r.climate, r.model), r);
  end
  fprintf('%s: models above 1 with each separation %s of 8; mean index %s\n', S.climate{c}, sprintf('%d ', S.above(c, :)), sprintf('%.3f ', r.index));
end
if all(S.above(1, :) >= 5), S.share_rule = 'holds for every method';
else, S.share_rule = ['depends on the method: ' strjoin(S.method(S.above(1, :) < 5), ', ')]; end
fprintf('A: %s\n', S.share_rule);

T = load(fullfile(p.res, 'field_table.mat'));  f = T.use & ~isnan(T.ai) & ~isnan(T.Rf);        % B
[~, X.site] = rt_map(p, T.lon, T.lat, f);  [q, b] = rt_map(p, G.lon, G.lat);
X.D = rt_distance(T.lon, T.lat, G.lon, G.lat);  X.rf = log(T.Rf + 1);  X.b = log(B .* repmat(G.q, 1, 4) + 1);
X.map = X.b - repmat(log(b + 1), 1, 4);  X.map(isnan(q), :) = NaN;
g = G.area <= 10000 & ~(G.snow >= 0.2) & ~isnan(G.ai) & all(~isnan(X.b), 2);
vir = ~cellfun('isempty', strfind(T.ref, 'hydrologic cycle in Virginia'));
sel = {'all', 100, f, true; 'within 50 km', 50, f, true; 'within 200 km', 200, f, true; 'without Virginia', 100, f & ~vir, true; ...
       'value of the model', 100, f & ~isnan(T.R), true; 'river value as it is', 100, f, false};
S.near = {};  S.check = {};  S.humid = cell(1, 4);  y = NaN(numel(f), 4);
for k = 1:size(sel, 1)
  for c = 1:2
    i = sel{k, 3} & (T.ai >= 0.5) == (c == 1);
    [z, nr] = near(X, i, g & (G.ai >= 0.5) == (c == 1), sel{k, 2}, sel{k, 4});  w = find(~isnan(z(:, 1)));  rt_rand('start', 9);
    r = rt_means(z(w, :), T.lon(w), T.lat(w), nb);  r.climate = S.climate{c};  r.name = sel{k, 1};  r.n = numel(w);  r.around = median(nr(w));
    r.limit = exp(abs(log([r.f; r.fb])) / 2);  show(sprintf('near  %-5s %-21s', r.climate, r.name), r);
    if k == 1, S.near{c} = r;  y(w, :) = z(w, :);  else, S.check{end + 1} = r; end
  end
end
r = S.near{1};
for j = 1:4                                                                                    % rule of the third step
  if r.lo(j) > 1 && r.lob(j) > 1, S.humid{j} = 'something beyond baseflow is needed';
  elseif r.lo(j) <= 1 && r.lob(j) <= 1 && r.hi(j) >= 1 && r.hib(j) >= 1 && r.hi(j) < 1.25 && r.hib(j) < 1.25, S.humid{j} = 'one outlet is enough';
  else, S.humid{j} = 'undecided'; end
  fprintf('B, humid, %-8s: %s\n', S.method{j}, S.humid{j});
end
low = min(S.near{2}.lo, S.near{2}.lob) > 1.25;
if all(low), S.dry = 'recharge beyond baseflow at the field sites, whatever the separation';
else, S.dry = ['not with ' strjoin(S.method(~low), ', ')]; end
fprintf('B, dry: %s\n', S.dry);
i = find(~isnan(y(:, 1)));                                                                     % C
r = rt_dry_humid(y, i(T.ai(i) < 0.5), i(T.ai(i) >= 0.5), T.lon, T.lat, nb, 9);  r.rest = 1 - 1 ./ [r.f; r.fb];  r.rest_low = 1 - 1 ./ [r.lo; r.lob];
S.contrast = r;  show('dry / humid, near the field sites', r);
if all([r.lo, r.lob] > 1), S.any_error = 'holds for any constant error of the baseflow'; else, S.any_error = 'does not hold for every separation'; end
fprintf('C: %s\n', S.any_error);

S.region = {};  place = unique(G.region)';
for c = 1:2
  for k = 1:numel(place)
    w = find(main & (G.ai >= 0.5) == (c == 1) & strcmp(G.region, place{k}));  if numel(w) < 5, continue, end
    r = struct('climate', S.climate{c}, 'region', place{k}, 'n', numel(w), 'n_h2mv', sum(~isnan(Q(w, 10))), 'f', NaN(1, 10), 'fb', NaN(1, 10));
    [~, id] = rt_blocks(G.lon(w), G.lat(w), 5);  r.blocks = max(id);
    for m = 1:10
      z = log((G.q(w) + 1) ./ (Q(w, m) + 1));  v = ~isnan(z);  if ~any(v), continue, end
      a = accumarray(id(v), z(v), [r.blocks 1]) ./ accumarray(id(v), 1, [r.blocks 1]);
      r.f(m) = exp(mean(z(v)));  r.fb(m) = exp(mean(a(~isnan(a))));
    end
    S.region{end + 1} = r;
    fprintf('runoff %-5s %-26s n %4d (%3d) | %s | once %s\n', r.climate, r.region, r.n, r.blocks, sprintf('%.2f ', r.f), sprintf('%.2f ', r.fb));
  end
end
fid = fopen(fullfile(p.res, 'separations.json'), 'w');  fprintf(fid, '%s\n', jsonencode(S));  fclose(fid);
end

function [y, nr] = near(X, cells, rivers, km, map)
% Logarithm of field recharge over baseflow at the cells, and the number of rivers around each.
n = numel(cells);  y = NaN(n, size(X.b, 2));  nr = zeros(n, 1);
for i = find(cells)'
  j = find(rivers & X.D(i, :)' <= km);
  if map
    j = j(~isnan(X.map(j, 1)));  if isempty(j) || isnan(X.site(i)), continue, end
    y(i, :) = X.rf(i) - log(X.site(i) + 1) - mean(X.map(j, :), 1);
  else
    if isempty(j), continue, end
    y(i, :) = X.rf(i) - mean(X.b(j, :), 1);
  end
  nr(i) = numel(j);
end
end

function show(name, r)
fprintf('%s n %4d (%3d) |', name, r.n(1), r.blocks);
fprintf(' %.2f [%.2f %.2f] %.2f [%.2f %.2f] |', [r.f; r.lo; r.hi; r.fb; r.lob; r.hib]);  fprintf('\n');
end
