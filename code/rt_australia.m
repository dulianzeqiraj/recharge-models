function S = rt_australia(nb)
% Eighth step (plan_8.md). Recharge of whole Australian catchments (map and bores of Lee et al., 2024) against the
% baseflow of their own rivers (CAMELS-AUS version 2), with four separations of the daily flow.
% row       ratio (R + 1)/(B + 1) by climate and recharge; one column for each separation
% contrast  ratio in dry climates over ratio in humid climates, blocks drawn together
% why       the catchments with at least 5 bores: geometric means of the recharge by the map, by the map in the cells of
%           the bores, by the arithmetic and by the geometric mean of the bores, of the baseflow (LH 0.925) and of the
%           runoff, mm/yr; spread: median standard deviation of ln(recharge) of the bores inside a catchment
% check     the ratio in dry climates with other choices
if nargin < 1, nb = 4000; end
p = rt_paths();  T = tables(p);
S.method = {'LH 0.925', 'LH 0.95', 'LH 0.98', 'minima'};  S.recharge = {'map', 'bores'};  S.climate = {'humid', 'dry'};
main = T.area <= 10000 & ~(T.snow >= 0.2) & ~isnan(T.ai) & all(T.B > 0, 2);
S.catchments = [numel(T.area), sum(main & T.ai >= 0.5), sum(main & T.ai < 0.5)];
S.row = {};  S.contrast = {};  X = {T.map, T.geo};
for j = 1:2
  y = logs(X{j}, T.B, 1);  u = main & ~isnan(X{j});  w = cell(1, 2);
  for c = 1:2
    w{c} = find(u & (T.ai >= 0.5) == (c == 1));
    r = group(y, w{c}, T, nb);  r.climate = S.climate{c};  r.recharge = S.recharge{j};
    r.depth = [median(X{j}(w{c})), median(T.B(w{c}, :), 1)];  r.mean = [mean(X{j}(w{c})), mean(T.B(w{c}, :), 1)];  r.runoff = median(T.q(w{c}));
    S.row{end + 1} = r;  show(sprintf('%-5s %-6s', r.climate, r.recharge), r);
    fprintf('             median recharge %.1f mm/yr, baseflow %s, runoff %.1f\n', r.depth(1), sprintf('%.1f ', r.depth(2:end)), r.runoff);
  end
  r = rt_dry_humid(y, w{2}, w{1}, T.lon, T.lat, nb, 8);  r.recharge = S.recharge{j};  S.contrast{end + 1} = r;
  show(sprintf('dry / humid %-6s', r.recharge), r);
end
d = [S.row{[2 4]}];  lo = [d.lo; d.lob];  hi = [d.hi; d.hib];
if all(lo(:) > 1.25), S.level = 'second outlet proven'; elseif all(hi(:) < 1.25), S.level = 'no sign of a second outlet'; else, S.level = 'not decided'; end
c = [S.contrast{:}];  low = [c.lo; c.lob];
S.rest = 1 - 1 ./ [c.f; c.fb];  S.rest_low = 1 - 1 ./ low;
if all(low(:) > 1), S.any_error = 'proven for any constant error'; else, S.any_error = 'not proven'; end
fprintf('level: %s\ncontrast: %s\n', S.level, S.any_error);

m = @(v) exp(mean(log(v)));
for c = 1:2                                                                % why the map and the bores differ
  k = main & T.bores >= 5 & (T.ai >= 0.5) == (c == 1);
  S.why(c) = struct('climate', S.climate{c}, 'n', sum(k), 'map', m(T.map(k)), 'map_at_bores', m(T.at(k)), 'arithmetic', m(T.ari(k)), ...
    'geometric', m(T.geo(k)), 'baseflow', m(T.B(k, 1)), 'runoff', m(T.q(k)), 'spread', median(T.spread(k)));
  fprintf('%-5s %d catchments with bores: map %.1f, map at the bores %.1f, arithmetic %.1f, geometric %.1f mm/yr, spread %.2f\n', S.climate{c}, ...
    S.why(c).n, S.why(c).map, S.why(c).map_at_bores, S.why(c).arithmetic, S.why(c).geometric, S.why(c).spread);
end
u = main & ~isnan(T.ari);  y = logs(T.ari, T.B, 1);
S.contrast_arithmetic = rt_dry_humid(y, find(u & T.ai < 0.5), find(u & T.ai >= 0.5), T.lon, T.lat, nb, 8);  show('dry / humid, arithmetic mean', S.contrast_arithmetic);
S.humid_arithmetic = group(y, find(u & T.ai >= 0.5), T, nb);  show('humid, arithmetic mean', S.humid_arithmetic);

good = ~(T.snow >= 0.2) & ~isnan(T.ai) & all(T.B > 0, 2);  dry = main & T.ai < 0.5;         % for information, not part of the rules
list = {'not nested', T.map, dry & T.alone, 1;               'not nested, bores', T.geo, dry & T.alone, 1; ...
        'all sizes', T.map, good & T.ai < 0.5, 1;            'all sizes, bores', T.geo, good & T.ai < 0.5, 1; ...
        'at least 20 bores', T.geo, dry & T.bores >= 20, 1;  'bores, arithmetic mean', T.ari, dry, 1; ...
        'P/PET below 0.35', T.map, main & T.ai < 0.35, 1;    'P/PET below 0.35, bores', T.geo, main & T.ai < 0.35, 1; ...
        'P/PET below 0.65', T.map, main & T.ai < 0.65, 1;    'P/PET below 0.65, bores', T.geo, main & T.ai < 0.65, 1; ...
        '0.1 mm added', T.map, dry, 0.1;                     '0.1 mm added, bores', T.geo, dry, 0.1; ...
        '5 mm added', T.map, dry, 5;                         '5 mm added, bores', T.geo, dry, 5; ...
        'map R05', T.map05, dry, 1;                          'map R95', T.map95, dry, 1};
S.check = cell(1, size(list, 1));
for j = 1:size(list, 1)
  r = group(logs(list{j, 2}, T.B, list{j, 4}), find(list{j, 3} & ~isnan(list{j, 2})), T, nb);
  r.name = list{j, 1};  S.check{j} = r;  show(sprintf('%-26s', r.name), r);
end
fid = fopen(fullfile(p.res, 'australia.json'), 'w');  fprintf(fid, '%s\n', jsonencode(S));  fclose(fid);
end

function y = logs(R, B, h)
y = log((repmat(R, 1, size(B, 2)) + h) ./ (B + h));
end

function r = group(y, k, T, nb)
rt_rand('start', 8);  r = rt_means(y(k, :), T.lon(k), T.lat(k), nb);  r.n = numel(k);
end

function show(name, r)
fprintf('%s n %3d (%2d) |', name, r.n(1), r.blocks);
fprintf(' %.2f [%.2f %.2f] %.2f [%.2f %.2f] |', [r.f; r.lo; r.hi; r.fb; r.lob; r.hib]);  fprintf('\n');
end

function T = tables(p)
% One row for each catchment: recharge of the map and of the bores inside the boundary, baseflow, runoff, climate.
f = fullfile(p.res, 'australia_table.mat');
if exist(f, 'file'), T = load(f);  return, end
G = load(p.rivers);  D = load(fullfile(p.res, 'index_methods.mat'));  a = find(G.table == 2);  n = numel(a);
[x, id, s] = rt_table(fullfile(p.camels, 'CAMELS_AUS_Attributes&Indices_MasterTable.csv'), ',', {'catchment_area', 'nested_status'});
if numel(id) ~= n || max(abs(x(:, 1) - G.area(a))) > 0, error('rt_australia: the rivers do not match their table'); end
[ok, j] = ismember(a, D.k);  if ~all(ok), error('rt_australia: a river without separations'); end
T.id = id;  T.lon = G.lon(a);  T.lat = G.lat(a);  T.area = G.area(a);  T.snow = G.snow(a);  T.ai = G.ai(a);  T.q = G.q(a);
T.alone = strcmp(s(:, 2), 'Not nested');  T.B = D.B(j, 1:4) .* repmat(T.q, 1, 4);
d = fullfile(p.root, 'australia');
[ring, name] = rt_shape(fullfile(d, 'CAMELS_AUS_v2_Boundaries_adopted'));
[ok, j] = ismember(id, name);  if ~all(ok), error('rt_australia: %d catchments without a boundary', sum(~ok)); end
ring = ring(j);
gx = 112 + 0.05 * (0:840);  gy = -10 - 0.05 * (0:680)';  [gx, gy] = meshgrid(gx, gy);         % centres of the cells
M = cell(1, 3);  file = {'aus_0p05_r50.txt', 'aus_0p05_r05.txt', 'aus_0p05_r95.txt'};
for k = 1:3
  M{k} = dlmread(fullfile(d, file{k}), ' ', 6, 0);  M{k} = M{k}(:, 1:841);  M{k}(M{k} == -999) = NaN;
  if ~isequal(size(M{k}), [681 841]), error('rt_australia: unexpected size of %s', file{k}); end
end
fid = fopen(fullfile(d, 'dat07_u.csv'));  h = strsplit(strtrim(fgetl(fid)), ',');
c = [find(strcmp(h, 'lon')), find(strcmp(h, 'lat')), find(strcmp(h, 'Recharge RC 50% mm/y'))];
w = repmat({'%*s'}, 1, numel(h));  w(c) = {'%f'};  C = textscan(fid, [w{:}], 'Delimiter', ',');  fclose(fid);
[~, o] = sort(c);  C(o) = C;  bx = C{1};  by = C{2};  br = C{3};                    % the columns come in the order of the file
fprintf('bores read: %d, without recharge %d\n', numel(br), sum(isnan(br)));
T.map = NaN(n, 1);  T.map05 = NaN(n, 1);  T.map95 = NaN(n, 1);  T.cells = zeros(n, 1);  T.bores = zeros(n, 1);
T.geo = NaN(n, 1);  T.ari = NaN(n, 1);  T.at = NaN(n, 1);  T.spread = NaN(n, 1);
for i = 1:n
  v = cell2mat(ring{i});  k = find(gx >= min(v(:, 1)) & gx <= max(v(:, 1)) & gy >= min(v(:, 2)) & gy <= max(v(:, 2)) & ~isnan(M{1}));
  k = k(rt_inside(ring{i}, gx(k), gy(k)));  T.cells(i) = numel(k);
  if isempty(k), k = round((-10 - T.lat(i)) / 0.05) + 1 + 681 * round((T.lon(i) - 112) / 0.05); end
  v = cosd(gy(k));  v = v / sum(v);  T.map(i) = sum(v .* M{1}(k));  T.map05(i) = sum(v .* M{2}(k));  T.map95(i) = sum(v .* M{3}(k));
  k = find(rt_inside(ring{i}, bx, by) & ~isnan(br));  T.bores(i) = numel(k);
  if numel(k) < 5, continue, end
  [g, ~, e] = unique(floor((bx(k) - 111.975) / 0.05) * 1000 + floor((by(k) + 44.025) / 0.05));      % one value for each cell
  g = 681 * floor(g / 1000) + 681 - mod(g, 1000);  v = M{1}(g);  T.at(i) = mean(v(~isnan(v)));  T.spread(i) = std(log(br(k)));
  T.geo(i) = exp(mean(accumarray(e, log(br(k))) ./ accumarray(e, 1)));
  T.ari(i) = mean(accumarray(e, br(k)) ./ accumarray(e, 1));
end
fprintf('catchments without a centre of the map: %d; with at least 5 bores: %d\n', sum(T.cells == 0), sum(T.bores >= 5));
save(f, '-struct', 'T', '-v7');
end
