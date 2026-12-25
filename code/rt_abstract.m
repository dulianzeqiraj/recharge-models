function rt_abstract()
% The graphical abstract of the article, drawn from the results (26 x 10.4 cm, to be read at a width of 13 cm).
% 1. The two factors of the ratio of field to model recharge.
% 2. Water balance of the humid field cells: field recharge and runoff of the map against the mean of the eight models. The
%    lengths are geometric means over the cells, so that they stand in the ratios of the article; the rain is that of the models.
% 3. Change of runoff, computed with the curve of the water balance for 10% less rain: rivers near the humid field sites, and
%    mean of the models.
p = rt_paths();  if ~exist(p.fig, 'dir'), mkdir(p.fig); end
[W, r, n] = balance(p);  c = response(p);
h = figure('visible', 'off', 'color', 'w', 'units', 'centimeters', 'position', [2 2 26 10.4], 'paperunits', 'centimeters', 'papersize', [26 10.4], 'paperposition', [0 0 26 10.4]);
ax = axes('parent', h, 'units', 'normalized', 'position', [0 0 1 1], 'xlim', [0 26], 'ylim', [0 10.4], 'visible', 'off');  hold(ax, 'on');
for x = [8.45 18.88], plot(ax, [x x], [0.5 9.95], '-', 'color', [0.80 0.80 0.80], 'linewidth', 0.8); end
factors(ax, 0.5);  bars(ax, 9.0, W, r, n);  change(ax, 19.35, c);
print(h, fullfile(p.fig, 'graphical_abstract.png'), '-dpng', '-r300');  print(h, fullfile(p.fig, 'graphical_abstract.pdf'), '-dpdf', '-painters');  close(h);
end

function [W, r, n] = balance(p)
% W: rain, runoff, recharge (mm/yr) for the field and rivers (first row) and for the mean of the eight models (second row).
% r: the ratio of recharge and its two factors, as in the results.  n: number of cells.
T = load(fullfile(p.res, 'field_table.mat'));  f = T.use & ~isnan(T.R) & ~isnan(T.ai) & ~isnan(T.Rf);
[Qo, Bo] = rt_map(p, T.lon, T.lat, f);  [R, Q] = rt_eight(p, T.lon, T.lat);
f = f & T.ai >= 0.5 & ~isnan(Qo) & ~isnan(Bo) & all(~isnan(R(:, 1:9)), 2) & all(~isnan(Q(:, 1:9)), 2);
half = @(v) floor(v * 2) / 2 + 0.25;  P = rt_pick(fullfile(p.isimip, 'pr.csv'), half(T.lon), half(T.lat));
g = @(x) exp(mean(log(x(f) + 1)));  P = g(P);  n = sum(f);  W = [P, g(Qo), g(T.Rf); P, g(Q(:, 9)), g(R(:, 9))];
S = jsondecode(fileread(fullfile(p.res, 'choices.json')));
for i = 1:numel(S.row)
  q = item(S.row, i);  if strcmp(q.climate, 'humid') && strcmp(q.choice, 'as in the article') && strcmp(q.model, 'mean of eight'), r = q.f(1:3); end
end
if abs(W(1, 3) / W(2, 3) - r(1)) > 1e-9 || abs(W(1, 2) / W(2, 2) - r(2)) > 1e-9, error('the lengths do not stand in the ratios of the results'); end
end

function c = response(p)
S = jsondecode(fileread(fullfile(p.res, 'response.json')));
for i = 1:numel(S.row)
  q = item(S.row, i);
  if strcmp(q.climate, 'humid') && strcmp(q.model, 'mean') && strcmp(q.group, 'near the field sites'), c = [q.river_change(1, 1), q.model_change(1, 1)]; end
end
end

function factors(ax, x)
% A hillslope with its water, and the split of the ratio.
[ink, soft, field, model] = colours();  head(ax, x, '1', 'Two factors', 'field (f), rivers (r), models (m)');
u = linspace(0, 1, 60);  v = max(0, (u - 0.42) / 0.58);  s = 6.55 - 1.75 * (3 * v .^ 2 - 2 * v .^ 3);  lx = x + 5.85 * u;   % land surface
patch([lx, x + [6.10 7.4 7.4 0]], [s, 4.30 4.30 3.70 3.70], [0.93 0.90 0.83], 'parent', ax, 'edgecolor', 'none');
w = 5.20 - 0.55 * u .^ 2;                                                                                               % water table
patch([lx, x + [6.10 7.4 7.4 0]], [w, 4.30 4.30 3.70 3.70], [0.80 0.88 0.95], 'parent', ax, 'edgecolor', 'none');
patch(x + [5.90 6.10 7.4 7.4], [4.65 4.30 4.30 4.65], [0.45 0.68 0.87], 'parent', ax, 'edgecolor', 'none');
plot(ax, lx, w, '--', 'color', [0.25 0.48 0.70], 'linewidth', 1.2);
plot(ax, [lx, x + [6.10 7.4]], [s, 4.30 4.30], '-', 'color', [0.42 0.36 0.28], 'linewidth', 1.6);
grey = [0.55 0.55 0.55];
arrow(ax, x + [0.55 0.55], [8.15 6.75], 0.32, grey);  label(ax, x + 1.05, 7.40, 'rain', 'left');
arrow(ax, x + [3.05 3.05], [6.75 8.15], 0.32, grey);  label(ax, x + 3.55, 7.40, 'evaporation', 'left');
arrow(ax, x + [2.80 2.80], [6.25 5.05], 0.20, ink);   label(ax, x + 2.42, 5.62, 'recharge', 'right');
arrow(ax, x + [2.80 5.75], [4.18 4.18], 0.10, ink);
arrow(ax, x + [6.20 7.45], [5.00 5.00], 0.28, ink);   label(ax, x + 7.45, 5.62, 'runoff', 'right');
part = {'R', 'f', 'R', 'm'; 'Q', 'r', 'Q', 'm'; 's', 'f', 's', 'm'};  c = x + [1.05 3.25 6.05];
for i = 1:3
  symbol(ax, c(i), 2.72, part{i, 1}, part{i, 2}, field);  plot(ax, c(i) + [-0.55 0.55], [2.42 2.42], '-', 'color', ink, 'linewidth', 1.2);  symbol(ax, c(i), 1.72, part{i, 3}, part{i, 4}, model);
end
sign2(ax, c, ink);  words(ax, c, soft);
end

function bars(ax, x, W, r, n)
% The two balances with the same rain; runoff and recharge end at the same edge, and the two recharges face each other.
[ink, soft, field, model] = colours();  head(ax, x, '2', 'Recharge close, runoff not', sprintf('the same rain at %d humid field cells', n));
L = 9.4;  k = L / W(1, 1);  e = x + L;  y = [6.45 7.65; 3.95 5.15];  col = [field; model];
g = e - k * W(:, 3);  patch([g(1) e e g(2)], [y(1, 1) y(1, 1) y(2, 2) y(2, 2)], [0.93 0.93 0.93], 'parent', ax, 'edgecolor', 'none');
for i = 1:2
  q = e - k * W(i, 2);  t = col(i, :);  a = y(i, 1);  b = y(i, 2);
  patch([x q q x], [a a b b], 1 - 0.14 * (1 - t), 'parent', ax, 'edgecolor', 'none');
  patch([q e e q], [a a b b], 1 - 0.50 * (1 - t), 'parent', ax, 'edgecolor', 'none');
  z = [a, a + 0.48];  if i == 2, z = [b - 0.48, b]; end
  patch([g(i) e e g(i)], z([1 1 2 2]), t, 'parent', ax, 'edgecolor', 'none');
end
label(ax, x, 7.88, 'field and rivers', 'left');  label(ax, x + 0.2, 6.86, 'evaporation', 'left');  label(ax, e - 0.1, 7.14, 'runoff', 'right');
label(ax, x, 3.36, 'mean of eight models', 'left');  label(ax, x + 0.2, 4.36, 'less evaporation', 'left');  label(ax, e - 0.1, 4.13, 'more runoff', 'right');
label(ax, min(g) - 0.2, 5.62, 'nearly the same recharge', 'right');
c = x + [1.30 4.10 7.50];
for i = 1:3, text(c(i), 2.14, sprintf('%.2f', r(i)), 'parent', ax, 'fontsize', 22, 'color', ink, 'horizontalalignment', 'center', 'verticalalignment', 'baseline', 'fontweight', 'bold'); end
sign2(ax, c, ink);  words(ax, c, soft);
end

function change(ax, x, c)
[ink, ~, field, model] = colours();  head(ax, x, '3', 'Weak response', 'runoff if rain falls by 10%');
top = 7.65;  k = 4.0 / 24;  col = [field; model];  name = {'rivers', 'models'};  v = x + [1.45 4.45];
for i = 1:2
  b = top + k * c(i);  patch(v(i) + [-1.05 1.05 1.05 -1.05], [top top b b], 1 - 0.50 * (1 - col(i, :)), 'parent', ax, 'edgecolor', 'none');
  text(v(i), top + 0.23, name{i}, 'parent', ax, 'fontsize', 15, 'color', ink, 'horizontalalignment', 'center', 'verticalalignment', 'baseline');
  text(v(i) + 0.18, b + 0.25, sprintf('%.0f%%', -c(i)), 'parent', ax, 'fontsize', 20, 'color', ink, 'horizontalalignment', 'center', 'verticalalignment', 'baseline', 'fontweight', 'bold');
  patch(v(i) - 0.72 + [-0.17 0.17 0.17 -0.17], b + 0.46 + [-0.04 -0.04 0.04 0.04], ink, 'parent', ax, 'edgecolor', 'none');     % minus sign
end
plot(ax, x + [0 5.9], [top top], '-', 'color', ink, 'linewidth', 1.4);
t = {'Models with too much runoff', 'respond too weakly to rain,', 'even with the right recharge.'};
for i = 1:3, text(x, 2.42 - 0.72 * (i - 1), t{i}, 'parent', ax, 'fontsize', 14, 'color', ink, 'verticalalignment', 'baseline'); end
end

function sign2(ax, c, ink)
text(mean(c(1:2)), 2.22, '=', 'parent', ax, 'fontsize', 20, 'color', ink, 'horizontalalignment', 'center', 'verticalalignment', 'baseline');
text(mean(c(2:3)), 2.22, '\times', 'parent', ax, 'fontsize', 20, 'color', ink, 'horizontalalignment', 'center', 'verticalalignment', 'baseline');
end

function words(ax, c, soft)
t = {'recharge', ''; 'runoff', ''; 'recharge per', 'unit of runoff'};
for i = 1:3, for j = 1:2, text(c(i), 1.02 - 0.58 * (j - 1), t{i, j}, 'parent', ax, 'fontsize', 14, 'color', soft, 'horizontalalignment', 'center', 'verticalalignment', 'baseline'); end, end
end

function symbol(ax, x, y, a, b, col)
text(x, y, [a '_{' b '}'], 'parent', ax, 'fontname', 'Times', 'fontangle', 'italic', 'fontsize', 22, 'color', col, 'horizontalalignment', 'center', 'verticalalignment', 'baseline');
end

function label(ax, x, y, t, side)
text(x, y, t, 'parent', ax, 'fontsize', 15, 'color', colours(), 'horizontalalignment', side, 'verticalalignment', 'baseline');
end

function head(ax, x, n, t, below)
[ink, soft] = colours();
text(x, 9.52, n, 'parent', ax, 'fontsize', 18, 'fontweight', 'bold', 'color', soft, 'verticalalignment', 'baseline');
text(x + 0.62, 9.52, t, 'parent', ax, 'fontsize', 18, 'fontweight', 'bold', 'color', ink, 'verticalalignment', 'baseline');
text(x, 8.76, below, 'parent', ax, 'fontsize', 14, 'color', soft, 'verticalalignment', 'baseline');
end

function arrow(ax, x, y, w, col)
% Arrow from the first to the second point with a shaft of width w.
d = [x(2) - x(1), y(2) - y(1)];  l = hypot(d(1), d(2));  d = d / l;  n = [-d(2), d(1)];  m = 0.85 * w + 0.10;  s = l - 1.4 * m;
q = [0 -w / 2; s -w / 2; s -m; l 0; s m; s w / 2; 0 w / 2];
patch(x(1) + q(:, 1) * d(1) + q(:, 2) * n(1), y(1) + q(:, 1) * d(2) + q(:, 2) * n(2), col, 'parent', ax, 'edgecolor', 'none');
end

function [ink, soft, field, model] = colours()
ink = [0.15 0.15 0.15];  soft = [0.40 0.40 0.40];  field = [0 0.45 0.70];  model = [0.80 0.40 0];
end

function r = item(s, i)
if iscell(s), r = s{i}; else, r = s(i); end
end
