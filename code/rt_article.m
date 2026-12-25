function rt_article(list)
% The six figures of the article, drawn from the results. rt_article() draws all, rt_article([2 3]) only these.
% Figure 1. Field cells with recharge and measured rivers.
% Figure 2. The two factors of the misfit in humid climates: runoff, rivers over model (across), and recharge per unit of runoff,
%           field over model (up); (a) runoff from the map at the field cells, (b) from the rivers within 100 km.
% Figure 3. By class of climate: (a) runoff, rivers over model; (b) evaporation, catchments over model.
% Figure 4. (a) Elasticity of the runoff along the curve; (b) elasticity of the models over that of the rivers.
% Figure 5. Field recharge over the baseflow of the rivers within 100 km, with four separations.
% Figure 6. Share of baseflow in the runoff, rivers over model, with four separations of the daily flow.
if nargin < 1, list = 1:6; end
p = rt_paths();  if ~exist(p.fig, 'dir'), mkdir(p.fig); end
r = @(s) jsondecode(fileread(fullfile(p.res, [s '.json'])));
for k = list(:)'
  switch k
    case 1, h = sheet(17, 8.6);    world(axes('units', 'centimeters', 'position', [0.1 0.9 16.8 7.6]), p);
    case 2, h = sheet(17, 9.0);    S = r('choices');
            plane(axes('units', 'centimeters', 'position', [1.55 1.35 7.0 6.9]), S, false);
            plane(axes('units', 'centimeters', 'position', [9.85 1.35 7.0 6.9]), S, true);
    case 3, h = sheet(17, 7.6);    S = r('by_climate');
            classes(axes('units', 'centimeters', 'position', [1.55 1.35 6.6 5.6]), S, S.runoff, S.model, 9, true);
            classes(axes('units', 'centimeters', 'position', [10.1 1.35 6.6 5.6]), S, S.evaporation, S.model_evaporation, 8, false);
    case 4, h = sheet(17, 7.6);    curves(axes('units', 'centimeters', 'position', [1.5 1.35 6.2 5.6]), r('statements'));
            response(axes('units', 'centimeters', 'position', [10.6 1.35 6.1 5.6]), r('response'));
    case 5, h = sheet(12, 6.6);    outlet(axes('units', 'centimeters', 'position', [3.3 1.35 8.4 5.0]), r('separations'));
    case 6, h = sheet(17, 9.4);    S = r('separations');
            shares(axes('units', 'centimeters', 'position', [2.85 1.35 6.6 7.2]), S, 'humid', '(a)', true);
            shares(axes('units', 'centimeters', 'position', [10.1 1.35 6.6 7.2]), S, 'dry', '(b)', false);
  end
  print(h, fullfile(p.fig, sprintf('figure%d.png', k)), '-dpng', '-r400');  print(h, fullfile(p.fig, sprintf('figure%d.pdf', k)), '-dpdf', '-painters');  close(h);
end
end

function world(ax, p)
[ink, soft, fs] = style();  T = load(fullfile(p.res, 'field_table.mat'));  G = load(p.rivers);
fid = fopen(fullfile(p.isimip, 'pr.csv'));  C = textscan(fid, '%f %f %f', 'Delimiter', ',', 'HeaderLines', 1);  fclose(fid);
A = zeros(360, 722);  A(sub2ind(size(A), round((C{1} + 90.25) * 2), round((C{2} + 180.25) * 2) + 1)) = 1;                 % land cells of the models
d = diff(A, 1, 2)';  [c1, r1] = find(d == 1);  [c2, ~] = find(d == -1);                                                   % runs of land in each row
x = [c1, c2, c2, c1]' / 2 - 180.5;  y = [r1 - 0.1, r1 - 0.1, r1 + 1.1, r1 + 1.1]' / 2 - 90.5;
patch(x, y, 0.87 * [1 1 1], 'parent', ax, 'edgecolor', 'none');  hold(ax, 'on');
[a, b] = rt_eight(p, T.lon, T.lat);  f = T.use & ~isnan(T.R) & ~isnan(T.ai) & ~isnan(T.Rf) & all(~isnan(a(:, 1:8)), 2) & all(~isnan(b(:, 1:8)), 2);
[Qo, Bo] = rt_map(p, T.lon, T.lat, f);  f = f & ~isnan(Qo) & ~isnan(Bo);
[R, Q] = rt_eight(p, G.lon, G.lat);  g = G.area <= 10000 & ~(G.snow >= 0.2) & ~isnan(G.ai) & ~isnan(G.q) & G.index > 0 & all(~isnan(R(:, 1:9)), 2) & all(~isnan(Q(:, 1:9)), 2);
plot(ax, G.lon(g), G.lat(g), '.', 'color', [0.42 0.42 0.42], 'markersize', 3);
k = f & T.ai >= 0.5;  plot(ax, T.lon(k), T.lat(k), 's', 'color', [0 0.33 0.58], 'markerfacecolor', [0.25 0.62 0.90], 'markersize', 3.2, 'linewidth', 0.5);
k = f & T.ai < 0.5;   plot(ax, T.lon(k), T.lat(k), 'o', 'color', [0.62 0.24 0], 'markerfacecolor', [0.95 0.55 0.15], 'markersize', 3.2, 'linewidth', 0.5);
set(ax, 'xlim', [-172 180], 'ylim', [-57 76], 'xtick', [], 'ytick', [], 'box', 'on', 'xcolor', soft, 'ycolor', soft, 'linewidth', 0.5);
y = -66;  x = [-165 -75 40];  name = {sprintf('measured river (%d)', sum(g)), sprintf('field recharge, humid (%d cells)', sum(f & T.ai >= 0.5)), sprintf('field recharge, dry (%d cells)', sum(f & T.ai < 0.5))};
m = {'.', 's', 'o'};  c = [0.42 0.42 0.42; 0 0.33 0.58; 0.62 0.24 0];  e = [0.42 0.42 0.42; 0.25 0.62 0.90; 0.95 0.55 0.15];
for i = 1:3
  plot(ax, x(i), y, m{i}, 'color', c(i, :), 'markerfacecolor', e(i, :), 'markersize', 4 + 3 * (i == 1), 'clipping', 'off');
  text(x(i) + 5, y, name{i}, 'parent', ax, 'fontsize', fs, 'color', ink);
end
end

function plane(ax, S, near)
[ink, soft, fs] = style();  hold(ax, 'on');  z = [0.36 1.6];  v = [0.6 8.2];  pale = [0.72 0.72 0.72];
patch([z(1) 1 1 z(1)], [1 1 v(2) v(2)], [0.93 0.93 0.93], 'parent', ax, 'edgecolor', 'none');
x = logspace(log10(z(1)), log10(z(2)), 50);
for c = [0.5 2 4], plot(ax, x, c ./ x, ':', 'color', soft, 'linewidth', 0.6); end
plot(ax, z, [1 1], '-', 'color', pale, 'linewidth', 0.6);  plot(ax, [1 1], v, '-', 'color', pale, 'linewidth', 0.6);  plot(ax, x, 1 ./ x, '-', 'color', ink, 'linewidth', 1.3);
for c = [2 4], text(1.57, c / 1.57 * 1.11, sprintf('%d', c), 'parent', ax, 'fontsize', fs - 1, 'color', soft, 'horizontalalignment', 'right'); end
text(1.57, 0.70, '1', 'parent', ax, 'fontsize', fs - 1, 'color', ink, 'horizontalalignment', 'right', 'fontweight', 'bold');
text(0.375, 7.5, {'too much runoff,', 'too little recharge', 'per unit of runoff'}, 'parent', ax, 'fontsize', fs - 1.5, 'color', soft, 'verticalalignment', 'top', 'backgroundcolor', [0.93 0.93 0.93], 'margin', 1);
% name, place of the name and side: panel (a), panel (b)
s = {'CLM4.5', 0.61, 0.90, 'l', 0.64, 0.86, 'r'; 'CWatM', 0.47, 1.64, 'r', 0.54, 1.68, 'r'; 'H08', 0.655, 2.30, 'l', 0.735, 1.98, 'l'; 'JULES-W1', 0.89, 7.05, 'r', 1.14, 4.70, 'l'; ...
     'LPJmL', 0.595, 3.90, 'l', 0.625, 2.50, 'r'; 'MATSIRO', 0.80, 0.79, 'l', 0.775, 0.76, 'l'; 'PCR-GLOBWB', 0.80, 2.75, 'l', 1.04, 1.06, 'l'; ...
     'WaterGAP2', 1.03, 1.28, 'l', 1.07, 2.45, 'r'; 'mean of eight', 0.575, 1.27, 'r', 0.54, 1.13, 'r'; 'H2MV', 1.07, 2.00, 'l', 1.16, 1.90, 'l'};
lines = {{'H08', 'PCR-GLOBWB', 'WaterGAP2'}, {'H08', 'WaterGAP2', 'PCR-GLOBWB'}};
for i = 1:numel(S.row)
  r = item(S.row, i);  if ~strcmp(r.climate, 'humid') || ~strcmp(r.choice, 'as in the article'), continue, end
  g = r;  if near, g = r.near; end
  [k, m] = symbol(r.model);  both = g.hi(2) < 1 && g.hib(2) < 1 && g.lo(3) > 1 && g.lob(3) > 1;  f = [1 1 1];  if both, f = k; end
  plot(ax, [g.lo(2) g.hi(2)], g.f([3 3]), '-', 'color', k, 'linewidth', 0.6);  plot(ax, g.f([2 2]), [g.lo(3) min(g.hi(3), v(2))], '-', 'color', k, 'linewidth', 0.6);
  plot(ax, g.f(2), g.f(3), m, 'color', k, 'markerfacecolor', f, 'markersize', 5.5, 'linewidth', 1.1);
  j = find(strcmp(s(:, 1), r.model));  o = 3 * near;  a = 'left';  if s{j, 4 + o} == 'r', a = 'right'; end
  w = 'normal';  if strcmp(r.model, 'mean of eight'), w = 'bold'; end
  text(s{j, 2 + o}, s{j, 3 + o}, r.model, 'parent', ax, 'fontsize', fs - 1, 'horizontalalignment', a, 'color', ink, 'fontweight', w);
  if any(strcmp(lines{1 + near}, r.model)), plot(ax, [g.f(2), s{j, 2 + o} * (1.02 - 0.12 * (a(1) == 'r'))], [g.f(3), s{j, 3 + o} / 1.07 ^ sign(s{j, 3 + o} - g.f(3))], '-', 'color', soft, 'linewidth', 0.4); end
end
set(ax, 'xscale', 'log', 'yscale', 'log', 'xlim', z, 'ylim', v, 'xtick', [0.4 0.5 0.7 1 1.4], 'xticklabel', {'0.4', '0.5', '0.7', '1', '1.4'}, 'ytick', [1 2 4 8], 'yticklabel', {'1', '2', '4', '8'});
frame(ax, ink, fs);  xlabel(ax, 'Runoff, rivers / model', 'fontsize', fs);
if near, t = '(b) rivers within 100 km (135 cells)'; else, t = '(a) map of runoff (189 cells)';  ylabel(ax, 'Recharge per unit of runoff, field / model', 'fontsize', fs); end
text(0, 1.05, t, 'parent', ax, 'units', 'normalized', 'fontsize', fs, 'fontweight', 'bold');
end

function classes(ax, S, row, name, last, runoff)
% Eight classes of P/PET across; ticks stand on the limits between the classes. The last column of the rows is the mean of the models.
[ink, soft, fs] = style();  hold(ax, 'on');  n = numel(row);  v = [0.22 2.6];  if ~runoff, v = [0.68 1.62]; end
patch([3.5 n + 0.5 n + 0.5 3.5], v([1 1 2 2]), [0.945 0.945 0.945], 'parent', ax, 'edgecolor', 'none');  plot(ax, [0.5 n + 0.5], [1 1], '-', 'color', soft, 'linewidth', 0.8);
f = zeros(n, last);  e = zeros(n, 6);
for i = 1:n, r = item(row, i);  f(i, :) = r.f(:)';  e(i, :) = [r.lo(last), r.hi(last), r.fb(last), r.lob(last), r.hib(last), 0]; end
shown = {'CLM4.5', 'CWatM', 'LPJmL'};  c = [0 0.45 0.70; 0.80 0.40 0; 0 0.55 0.40];
for j = 1:last - 1
  if ~any(strcmp(shown, name{j})), plot(ax, 1:n, min(max(f(:, j), v(1)), v(2)), '-', 'color', [0.70 0.70 0.70], 'linewidth', 0.7); end
end
for j = 1:3, plot(ax, 1:n, f(:, strcmp(name, shown{j})), '-', 'color', c(j, :), 'linewidth', 1.2); end
for i = 1:n
  plot(ax, [i i] - 0.10, e(i, 1:2), '-', 'color', ink, 'linewidth', 1.3);  plot(ax, [i i] + 0.14, e(i, 4:5), '-', 'color', ink, 'linewidth', 0.6);
end
plot(ax, (1:n) - 0.10, f(:, last), '-', 'color', ink, 'linewidth', 1.6);  plot(ax, (1:n) - 0.10, f(:, last), 'o', 'color', ink, 'markerfacecolor', ink, 'markersize', 4.2, 'linewidth', 0.6);  plot(ax, (1:n) + 0.14, e(:, 3), 'o', 'color', ink, 'markerfacecolor', 'w', 'markersize', 3.6, 'linewidth', 0.8);
if runoff
  t = [0.25 0.5 1 2];  label = {'0.25', '0.5', '1', '2'};
else
  t = [0.7 0.8 1 1.2 1.4 1.6];  label = {'0.7', '0.8', '1', '1.2', '1.4', '1.6'};
end
set(ax, 'yscale', 'log', 'xlim', [0.5 n + 0.5], 'ylim', v, 'ytick', t, 'yticklabel', label, 'xtick', 1.5:n - 0.5, 'xticklabel', limits(S.edges));
frame(ax, ink, fs);  xlabel(ax, 'Rain / potential evaporation', 'fontsize', fs);
if runoff
  ylabel(ax, 'Runoff, rivers / model', 'fontsize', fs);  h = '(a) runoff';
  text(3.65, v(2) / 1.12, 'humid', 'parent', ax, 'fontsize', fs - 1, 'color', soft, 'verticalalignment', 'baseline');  text(3.35, v(2) / 1.12, 'dry', 'parent', ax, 'fontsize', fs - 1, 'color', soft, 'horizontalalignment', 'right', 'verticalalignment', 'baseline');
  d = 0.24 * 1.19 .^ (4:-1:0);  w = {'mean of the models', shown{:}, 'other models'};  k = [ink; c; 0.70 0.70 0.70];
  for j = 1:5, plot(ax, [5.15 5.6], d([j j]), '-', 'color', k(j, :), 'linewidth', 1.6 - 0.4 * (j > 1) - 0.4 * (j > 4));  text(5.75, d(j), w{j}, 'parent', ax, 'fontsize', fs - 1.5, 'color', ink); end
else
  ylabel(ax, 'Evaporation, catchments / model', 'fontsize', fs);  h = '(b) evaporation';
end
text(0, 1.06, h, 'parent', ax, 'units', 'normalized', 'fontsize', fs, 'fontweight', 'bold');
end

function shares(ax, S, climate, letter, names)
[ink, soft, fs] = style();
name = {'JULES-W1', 'LPJmL', 'H08', 'PCR-GLOBWB', 'CWatM', 'WaterGAP2', 'MATSIRO', 'CLM4.5', 'mean of eight', 'H2MV'};
[col, mk, label] = ways();  n = numel(name);  hold(ax, 'on');  x = [0.2 20];
for i = 1:2:n, patch(x([1 2 2 1]), n + 1 - i + [-0.5 -0.5 0.5 0.5], [0.955 0.955 0.955], 'parent', ax, 'edgecolor', 'none'); end
plot(ax, [1 1], [0.5 n + 0.5], '-', 'color', soft, 'linewidth', 0.8);
for i = 1:numel(S.share)
  if iscell(S.share), r = S.share{i}; else, r = S.share(i); end
  if ~strcmp(r.climate, climate), continue, end
  y = n + 1 - find(strcmp(name, r.model));
  for j = 1:4
    d = y + 0.30 - 0.2 * (j - 1);  f = [1 1 1];  if (r.lo(j) > 1 && r.lob(j) > 1) || (r.hi(j) < 1 && r.hib(j) < 1), f = col(j, :); end
    plot(ax, [r.lo(j) r.hi(j)], [d d], '-', 'color', col(j, :), 'linewidth', 0.9);
    plot(ax, r.f(j), d, mk{j}, 'color', col(j, :), 'markerfacecolor', f, 'markersize', 3.6, 'linewidth', 0.8);
  end
end
set(ax, 'xscale', 'log', 'xlim', x, 'ylim', [0.5 n + 0.5], 'xtick', [0.25 0.5 1 2 4 8 16], 'xticklabel', {'0.25', '0.5', '1', '2', '4', '8', '16'}, 'ytick', 1:n);
if names, set(ax, 'yticklabel', fliplr(name)); else, set(ax, 'yticklabel', {}); end
frame(ax, ink, fs);  xlabel(ax, 'Share of baseflow, rivers / model', 'fontsize', fs);
text(0, 1.04, sprintf('%s %s climates', letter, climate), 'parent', ax, 'units', 'normalized', 'fontsize', fs, 'fontweight', 'bold');
if names
  for j = 1:4
    d = 3.7 - 0.62 * (j - 1);  plot(ax, 4.2, d, mk{j}, 'color', col(j, :), 'markerfacecolor', col(j, :), 'markersize', 3.8);  text(4.9, d, label{j}, 'parent', ax, 'fontsize', fs - 1.5, 'color', ink);
  end
end
end

function outlet(ax, S)
[ink, soft, fs] = style();  [col, mk, label] = ways();  hold(ax, 'on');  x = [0.6 7.5];
for i = [1 3], patch(x([1 2 2 1]), i + [-0.5 -0.5 0.5 0.5], [0.955 0.955 0.955], 'parent', ax, 'edgecolor', 'none'); end
plot(ax, [1 1], [0.5 3.5], '-', 'color', soft, 'linewidth', 0.8);  r = {S.contrast, item(S.near, 2), item(S.near, 1)};
for i = 1:3
  for j = 1:4
    d = i + 0.36 - 0.24 * (j - 1);
    plot(ax, [r{i}.lo(j) r{i}.hi(j)], [d d], '-', 'color', col(j, :), 'linewidth', 1.3);  plot(ax, [r{i}.lob(j) r{i}.hib(j)], [d d] - 0.09, '-', 'color', col(j, :), 'linewidth', 0.6);
    plot(ax, r{i}.f(j), d, mk{j}, 'color', col(j, :), 'markerfacecolor', col(j, :), 'markersize', 4);  plot(ax, r{i}.fb(j), d - 0.09, mk{j}, 'color', col(j, :), 'markerfacecolor', 'w', 'markersize', 3.2, 'linewidth', 0.7);
  end
end
for j = 1:4
  d = 3.36 - 0.2 * (j - 1);  plot(ax, 3.55, d, mk{j}, 'color', col(j, :), 'markerfacecolor', col(j, :), 'markersize', 4);  text(3.85, d, label{j}, 'parent', ax, 'fontsize', fs - 1.5, 'color', ink);
end
set(ax, 'xscale', 'log', 'xlim', x, 'ylim', [0.5 3.5], 'xtick', [1 2 4], 'xticklabel', {'1', '2', '4'}, 'ytick', 1:3, 'yticklabel', {'dry / humid', 'dry climates', 'humid climates'});
frame(ax, ink, fs);  xlabel(ax, 'Field recharge / baseflow of the rivers', 'fontsize', fs);
end

function curves(ax, S)
[ink, soft, fs] = style();  hold(ax, 'on');  c = [0.80 0.40 0; 0.25 0.25 0.25; 0 0.45 0.70];
for i = 1:3
  q = S.lines.q(i, :);  e = S.lines.e(i, :);  k = q > 0.02 & e < 6.5;  plot(ax, q(k), e(k), '-', 'color', c(i, :), 'linewidth', 1.5);
end
name = {'P/E_0 = 0.6', 'P/E_0 = 1.0', 'P/E_0 = 1.7'};
for i = 1:3, plot(ax, [0.44 0.51], [6.1 6.1] - 0.5 * (i - 1), '-', 'color', c(i, :), 'linewidth', 1.5);  text(0.53, 6.1 - 0.5 * (i - 1), name{i}, 'parent', ax, 'fontsize', fs, 'color', ink); end
q = [0.28 0.42];  for i = 1:2, [~, k] = min(abs(S.lines.q(2, :) - q(i)));  e(i) = S.lines.e(2, k);  q(i) = S.lines.q(2, k); end       % an example on the middle curve
plot(ax, q(1), e(1), 'o', 'color', c(2, :), 'markerfacecolor', 'w', 'markersize', 5, 'linewidth', 1.1);  plot(ax, q(2), e(2), 'o', 'color', c(2, :), 'markerfacecolor', c(2, :), 'markersize', 5);
text(q(1) + 0.025, e(1) + 0.22, 'river', 'parent', ax, 'fontsize', fs - 1, 'color', ink);  text(q(2) + 0.02, e(2) + 0.95, {'model with', 'more runoff'}, 'parent', ax, 'fontsize', fs - 1, 'color', ink);
plot(ax, q(2) + [0.004 0.03], e(2) + [0.12 0.62], '-', 'color', soft, 'linewidth', 0.4);
set(ax, 'xlim', [0 0.8], 'ylim', [1 6.5], 'xtick', 0:0.2:0.8, 'ytick', 1:6);  frame(ax, ink, fs);
xlabel(ax, 'Runoff coefficient Q/P', 'fontsize', fs);  ylabel(ax, 'Elasticity of runoff to rain', 'fontsize', fs);
text(0, 1.06, '(a) more runoff, weaker response', 'parent', ax, 'units', 'normalized', 'fontsize', fs, 'fontweight', 'bold');
end

function response(ax, S)
[ink, soft, fs] = style();  name = {'CWatM', 'CLM4.5', 'LPJmL', 'MATSIRO', 'H08', 'WaterGAP2', 'PCR-GLOBWB', 'JULES-W1', 'mean'};  n = numel(name);  hold(ax, 'on');  x = [0.55 1.35];
for i = 1:2:n, patch(x([1 2 2 1]), n + 1 - i + [-0.5 -0.5 0.5 0.5], [0.955 0.955 0.955], 'parent', ax, 'edgecolor', 'none'); end
plot(ax, [1 1], [0.5 n + 0.5], '-', 'color', soft, 'linewidth', 0.8);
for i = 1:numel(S.row)
  r = item(S.row, i);  if ~strcmp(r.climate, 'humid') || ~strcmp(r.group, 'near the field sites'), continue, end
  y = n + 1 - find(strcmp(name, r.model));  k = [0 0.40 0.66];  if strcmp(r.model, 'mean'), k = [0.05 0.05 0.05]; end
  plot(ax, [r.lo(1) r.hi(1)], [y y] + 0.15, '-', 'color', k, 'linewidth', 1.4);  plot(ax, r.f(1), y + 0.15, 'o', 'color', k, 'markerfacecolor', k, 'markersize', 4.5);
  plot(ax, [r.lob(1) r.hib(1)], [y y] - 0.17, '-', 'color', k, 'linewidth', 0.7);  plot(ax, r.fb(1), y - 0.17, 'o', 'color', k, 'markerfacecolor', 'w', 'markersize', 4, 'linewidth', 0.8);
end
name{end} = 'mean of eight';
set(ax, 'xscale', 'log', 'xlim', x, 'ylim', [0.5 n + 0.5], 'xtick', [0.6 0.8 1 1.2], 'xticklabel', {'0.6', '0.8', '1', '1.2'}, 'ytick', 1:n, 'yticklabel', fliplr(name));
frame(ax, ink, fs);  xlabel(ax, 'Elasticity, model / rivers', 'fontsize', fs);
text(0, 1.06, '(b) humid field sites', 'parent', ax, 'units', 'normalized', 'fontsize', fs, 'fontweight', 'bold');
end

function t = limits(e)
e = e(2:end);  t = cell(1, numel(e));
for i = 1:numel(e), t{i} = sprintf('%g', e(i)); end
end

function r = item(c, i)
if iscell(c), r = c{i}; else, r = c(i); end
end

function [col, mk, label] = ways()
% Order of the separations in the results: filter 0.925, 0.95, 0.98, minima.
col = [0 0.447 0.698; 0.85 0.55 0; 0.70 0.25 0.50; 0 0.55 0.40];  mk = {'o', 's', 'd', '^'};  label = {'filter 0.925', 'filter 0.95', 'filter 0.98', 'five-day minima'};
end

function [k, m] = symbol(model)
k = [0 0.40 0.66];  m = 'o';
if strcmp(model, 'mean of eight'), k = [0.05 0.05 0.05];  m = 's'; elseif strcmp(model, 'H2MV'), k = [0.80 0.35 0];  m = 'd'; end
end

function [ink, soft, fs] = style()
ink = [0.15 0.15 0.15];  soft = [0.40 0.40 0.40];  fs = 9;
end

function frame(ax, ink, fs)
set(ax, 'layer', 'top', 'fontsize', fs, 'box', 'off', 'xminortick', 'off', 'yminortick', 'off', 'ticklength', [0.012 0.012], 'xcolor', ink, 'ycolor', ink, 'linewidth', 0.6);
end

function h = sheet(w, t)
h = figure('visible', 'off', 'color', 'w', 'units', 'centimeters', 'position', [2 2 w t], 'paperunits', 'centimeters', 'papersize', [w t], 'paperposition', [0 0 w t]);
end
