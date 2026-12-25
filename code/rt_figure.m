function rt_figure()
% The three figures of steps 1 to 3 (h2mv_figure1 to h2mv_figure3); those of the article come from rt_article.
% Figure 1. (a) Field recharge over model recharge in dry and humid climates, by region. Filled: all
% cells; open: each block of 5 x 5 degrees counted once; right: number of cells (blocks).
% (b) The same ratio split into three factors, all cells, with three sources of runoff and with the measured
% rivers near the sites.
% Figure 2. Field recharge over the baseflow of the measured rivers near the site, humid (a) and dry (b). Filled:
% all cells; open: each block counted once; right: number of cells (blocks). Grey: from 1 to 1.25, the limit of the
% rule in plan_3.md. Groups with fewer than ten cells have no symbol.
% Figure 3. (a) Virginia: where the runoff and the recharge go, in the field study and in the model.
% (b) The ratio against depth to water, for water-table rises and for chloride. Grey: water within 8 m
% of the surface.
% The numbers come from climate.json, rivers.json, split.json and near.json.
p = rt_paths();
if ~exist(p.fig, 'dir'), mkdir(p.fig); end
C = jsondecode(fileread(fullfile(p.res, 'climate.json')));
R = jsondecode(fileread(fullfile(p.res, 'rivers.json')));
V = jsondecode(fileread(fullfile(p.res, 'split.json')));
N = jsondecode(fileread(fullfile(p.res, 'near.json')));
L = load(fullfile(p.res, 'places_table.mat'));

h = sheet(17, 6.8);
regions(axes('units', 'centimeters', 'position', [2.45 1.25 5.9 4.55]), C.groups);
factors(axes('units', 'centimeters', 'position', [11.6 1.25 5.1 4.55]), R.row, N.split);
save_sheet(h, fullfile(p.fig, 'h2mv_figure1'));

h = sheet(17, 6.9);
nearby(axes('units', 'centimeters', 'position', [3.9 1.25 6.0 4.95]), N.row, 'humid', '(a)', true);
nearby(axes('units', 'centimeters', 'position', [10.8 1.25 6.0 4.95]), N.row, 'dry', '(b)', false);
save_sheet(h, fullfile(p.fig, 'h2mv_figure2'));

h = sheet(17, 7.2);
balance(axes('units', 'centimeters', 'position', [2.0 1.35 6.0 3.4]), V);
depth(axes('units', 'centimeters', 'position', [10.6 1.35 6.0 4.8]), L);
save_sheet(h, fullfile(p.fig, 'h2mv_figure3'));
end

function nearby(ax, row, climate, letter, names)
[ink, soft, fs] = style();
if strcmp(climate, 'dry'), k = [0.835 0.369 0]; m = 'o'; else, k = [0 0.447 0.698]; m = 's'; end
% name in near.json, label, estimate
item = {'all', 'All', 'carried'; 'all', 'All, without the map', 'direct'; 'within 50 km', 'Rivers within 50 km', 'carried'; ...
        'within 200 km', 'Rivers within 200 km', 'carried'; 'method recorded', 'Method recorded', 'carried'; ...
        'without Virginia', 'Without Virginia', 'carried'; 'Africa', 'Africa', 'carried'; 'Australia', 'Australia', 'carried'; ...
        'North America', 'North America', 'carried'; 'water balance', 'Water balance', 'carried'; 'chloride', 'Chloride', 'carried'};
n = size(item, 1);
hold(ax, 'on');
patch([1 1.25 1.25 1], [0.4 0.4 n + 0.6 n + 0.6], [0.88 0.88 0.88], 'parent', ax, 'edgecolor', 'none');
plot(ax, [1 1], [0.4 n + 0.6], '-', 'color', soft, 'linewidth', 0.8);
for i = 1:n
  y = n + 1 - i;  g = row(strcmp({row.climate}, climate) & strcmp({row.name}, item{i, 1}));  e = g.(item{i, 3});
  if strcmp(climate, 'dry') && strcmp(item{i, 1}, 'without Virginia'), continue, end                % Virginia is humid
  if strcmp(item{i, 3}, 'direct'), c = g.n; else, c = g.n_map; end
  if c >= 10
    plot(ax, [e.lo e.hi], [y y] + 0.17, '-', 'color', k, 'linewidth', 1.4);
    plot(ax, e.f, y + 0.17, m, 'color', k, 'markerfacecolor', k, 'markersize', 4);
    plot(ax, [e.lob e.hib], [y y] - 0.17, '-', 'color', k, 'linewidth', 0.7);
    plot(ax, e.fb, y - 0.17, m, 'color', k, 'markerfacecolor', 'w', 'markersize', 4, 'linewidth', 0.8);
  end
  text(19, y, sprintf('%d (%d)', c, e.blocks), 'parent', ax, 'fontsize', fs - 1.5, 'color', soft, 'horizontalalignment', 'right');
end
set(ax, 'xscale', 'log', 'xlim', [0.4 20], 'ylim', [0.4 n + 0.6], 'xtick', [0.5 1 2 5], 'xticklabel', {'0.5', '1', '2', '5'}, 'ytick', 1:n);
if names, set(ax, 'yticklabel', flipud(item(:, 2))); else, set(ax, 'yticklabel', {}); end
frame(ax, ink, fs);
xlabel(ax, 'Field recharge / baseflow of the rivers', 'fontsize', fs);
text(0, 1.07, climate, 'parent', ax, 'units', 'normalized', 'fontsize', fs, 'fontweight', 'bold', 'color', k);
text(-0.09, 1.07, letter, 'parent', ax, 'units', 'normalized', 'fontsize', fs + 1, 'fontweight', 'bold', 'horizontalalignment', 'right');
end

function regions(ax, G)
[ink, soft, fs] = style();
dry = [0.835 0.369 0];  wet = [0 0.447 0.698];
name = {'All', 'Africa', 'Australia', 'North America', 'Other regions'};
hold(ax, 'on');
plot(ax, [1 1], [0.45 5.5], '-', 'color', soft, 'linewidth', 0.8);
for i = 1:5
  for c = 1:2
    if c == 1, k = dry; m = 'o'; y = 6 - i + [0.34 0.13]; else, k = wet; m = 's'; y = 6 - i - [0.13 0.34]; end
    plot(ax, [G.lo(i, c) G.hi(i, c)], y([1 1]), '-', 'color', k, 'linewidth', 1.4);
    q(c) = plot(ax, G.med(i, c), y(1), m, 'color', k, 'markerfacecolor', k, 'markersize', 4);
    plot(ax, [G.lob(i, c) G.hib(i, c)], y([2 2]), '-', 'color', k, 'linewidth', 0.7);
    plot(ax, G.medb(i, c), y(2), m, 'color', k, 'markerfacecolor', 'w', 'markersize', 4, 'linewidth', 0.8);
    text(19, mean(y), sprintf('%d (%d)', G.n(i, c), G.blocks(i, c)), 'parent', ax, 'fontsize', fs - 1.5, ...
      'color', soft, 'horizontalalignment', 'right');
  end
end
set(ax, 'xscale', 'log', 'xlim', [0.12 20], 'ylim', [0.45 5.5], 'xtick', [0.2 0.5 1 2 5], ...
  'xticklabel', {'0.2', '0.5', '1', '2', '5'}, 'ytick', 1:5, 'yticklabel', fliplr(name));
frame(ax, ink, fs);
xlabel(ax, 'Field recharge / model recharge', 'fontsize', fs);
g = legend(q, {'dry (P/PET < 0.5)', 'humid (P/PET \geq 0.5)'}, 'orientation', 'horizontal', 'fontsize', fs - 0.5);
set(g, 'box', 'off', 'units', 'centimeters', 'position', [1.5 5.95 7.2 0.5]);
text(-0.4, 1.16, '(a)', 'parent', ax, 'units', 'normalized', 'fontsize', fs + 1, 'fontweight', 'bold');
end

function factors(ax, row, near)
[ink, soft, fs] = style();
kc = {[0 0.447 0.698], [0.835 0.369 0]};  clim = {'humid', 'dry'};  mk = {'o', 's', '^', 'd'};
source = {'Cheng', 'G-RUN', 'WaterGAP'};
hold(ax, 'on');
plot(ax, [1 1], [0.4 7.6], '-', 'color', soft, 'linewidth', 0.8);
for c = 1:2
  for k = 1:4
    if k < 4, g = row(strcmp({row.source}, source{k}) & strcmp({row.climate}, clim{c}) & strcmp({row.name}, 'all'));
    else, g = near(strcmp({near.climate}, clim{c}) & strcmp({near.name}, 'all')); end
    for j = 2:4
      y = 13 - 4 * c - j + 0.21 * (2.5 - k);
      plot(ax, [g.lo(j) g.hi(j)], [y y], '-', 'color', kc{c}, 'linewidth', 1.0);
      plot(ax, g.f(j), y, mk{k}, 'color', kc{c}, 'markerfacecolor', kc{c}, 'markersize', 4);
    end
  end
  text(0.2, 11.62 - 4 * c, clim{c}, 'parent', ax, 'fontsize', fs - 0.5, 'color', kc{c}, 'fontweight', 'bold');
end
what = {'Runoff', 'Share of baseflow', 'Beyond baseflow'};
set(ax, 'xscale', 'log', 'xlim', [0.19 3.4], 'ylim', [0.4 8.0], 'xtick', [0.2 0.5 1 2], 'xticklabel', {'0.2', '0.5', '1', '2'}, ...
  'ytick', [1 2 3 5 6 7], 'yticklabel', [fliplr(what), fliplr(what)]);
frame(ax, ink, fs);
xlabel(ax, 'Factor of the ratio', 'fontsize', fs);
k0 = axes('units', 'centimeters', 'position', [9.1 5.95 7.8 0.5], 'xlim', [0 7.8], 'ylim', [0 1], 'visible', 'off');
hold(k0, 'on');  label = {'Cheng et al.', 'G-RUN', 'WaterGAP', 'rivers'};  x = [0.2 2.45 4.2 6.35];
for k = 1:4
  plot(k0, x(k), 0.5, mk{k}, 'color', soft, 'markerfacecolor', soft, 'markersize', 4);
  text(x(k) + 0.25, 0.5, label{k}, 'parent', k0, 'fontsize', fs - 0.5, 'color', ink);
end
text(-0.50, 1.16, '(b)', 'parent', ax, 'units', 'normalized', 'fontsize', fs + 1, 'fontweight', 'bold');
end

function balance(ax, S)
[ink, ~, fs] = style();
kc = [0.10 0.36 0.42; 0.62 0.72 0.20; 0.84 0.84 0.84];
f = [S.field.G S.field.riparian S.field.surface; S.model.B 0 S.model.surface];
hold(ax, 'on');
for i = 1:2
  y = 3 - i;  a = 0;
  for j = 1:3
    if f(i, j) == 0, continue, end
    q(j) = patch(a + f(i, j) * [0 1 1 0], y + 0.24 * [-1 -1 1 1], kc(j, :), 'parent', ax, 'edgecolor', 'w', 'linewidth', 0.8);
    if j == 1, tc = [1 1 1]; else, tc = ink; end
    text(a + f(i, j) / 2, y, sprintf('%.0f', f(i, j)), 'parent', ax, 'fontsize', fs - 0.5, 'color', tc, 'horizontalalignment', 'center');
    a = a + f(i, j);
  end
  r = f(i, 1) + f(i, 2);
  plot(ax, [1 1 r - 1 r - 1], y + [0.30 0.37 0.37 0.30], '-', 'color', ink, 'linewidth', 0.7);
  text(5, y + 0.50, sprintf('recharge %.0f', r), 'parent', ax, 'fontsize', fs - 0.5, 'color', ink);
end
set(ax, 'xlim', [0 480], 'ylim', [0.6 2.75], 'xtick', 0:100:400, 'ytick', [1 2], 'yticklabel', {'Model', 'Field'});
frame(ax, ink, fs);
xlabel(ax, 'Virginia, mm per year', 'fontsize', fs);
g = legend(q, {'groundwater to rivers', 'groundwater to plants', 'surface runoff'}, 'fontsize', fs - 0.5);
set(g, 'box', 'off', 'units', 'centimeters', 'position', [2.6 5.1 4.6 1.5]);
text(-0.3, 1.62, '(a)', 'parent', ax, 'units', 'normalized', 'fontsize', fs + 1, 'fontweight', 'bold');
end

function depth(bx, T)
[ink, soft, fs] = style();
[D, S] = depth_fit(T);
hold(bx, 'on');
patch([1.5 8 8 1.5], [0.02 0.02 60 60], [0.92 0.92 0.92], 'parent', bx, 'edgecolor', 'none');
text(3.4, 0.032, 'within 8 m', 'parent', bx, 'fontsize', fs - 1, 'color', soft, 'horizontalalignment', 'center');
plot(bx, [1.5 400], [1 1], '-', 'color', soft, 'linewidth', 0.8);
kc = {[0 0.45 0.33], [0.72 0.36 0.56]};  mk = {'^', 'o'};
for g1 = [2 1]
  r = D.g == g1;
  s(g1) = plot(bx, D.depth(r), D.ratio(r), mk{g1}, 'color', kc{g1}, 'markersize', 4, 'linewidth', 0.8);
end
for g1 = [2 1]
  z = linspace(min(log(D.depth(D.g == g1))), max(log(D.depth(D.g == g1))), 20);
  plot(bx, exp(z), exp(S.a(g1) + S.d(g1) * (z - S.zm)), '-', 'color', kc{g1}, 'linewidth', 1.8);
end
set(bx, 'xscale', 'log', 'yscale', 'log', 'xlim', [1.5 400], 'ylim', [0.02 60], 'layer', 'top', 'xtick', [2 5 10 20 50 100 200], ...
  'xticklabel', {'2', '5', '10', '20', '50', '100', '200'}, 'ytick', [0.1 1 10], 'yticklabel', {'0.1', '1', '10'});
frame(bx, ink, fs);
xlabel(bx, 'Depth to water (m)', 'fontsize', fs);
ylabel(bx, 'Field / model, at equal climate', 'fontsize', fs);
g = legend(s, {'water-table rises', 'chloride'}, 'orientation', 'horizontal', 'fontsize', fs - 0.5);
set(g, 'box', 'off', 'units', 'centimeters', 'position', [10.4 6.35 6.4 0.5]);
text(-0.26, 1.15, '(b)', 'parent', bx, 'units', 'normalized', 'fontsize', fs + 1, 'fontweight', 'bold');
end

function [ink, soft, fs] = style()
ink = [0.15 0.15 0.15];  soft = [0.40 0.40 0.40];  fs = 9;
end

function frame(ax, ink, fs)
set(ax, 'fontsize', fs, 'box', 'off', 'xminortick', 'off', 'yminortick', 'off', 'ticklength', [0.012 0.012], ...
  'xcolor', ink, 'ycolor', ink, 'linewidth', 0.6);
end

function h = sheet(w, t)
h = figure('visible', 'off', 'color', 'w', 'units', 'centimeters', 'position', [2 2 w t], ...
  'paperunits', 'centimeters', 'papersize', [w t] + 0.05, 'paperposition', [0 0 w t]);
end

function save_sheet(h, f)
print(h, [f '.png'], '-dpng', '-r400');
print(h, [f '.pdf'], '-dpdf');
close(h);
end

function [D, S] = depth_fit(T)
% The fit of rt_contrast for the places, and the ratios brought to the mean climate.
in1 = strcmp(T.m, 'WTF');  in2 = strcmp(T.m, 'CMB');
u = T.use & (in1 | in2) & ~isnan(T.R) & ~isnan(T.wtd) & ~isnan(T.ai) & ~isnan(T.Rf);
lo = max(min(T.ai(u & in1)), min(T.ai(u & in2)));  hi = min(max(T.ai(u & in1)), max(T.ai(u & in2)));
u = u & T.ai >= lo & T.ai <= hi;
y = log((T.Rf(u) + 1) ./ (T.R(u) + 1));  x = log(T.ai(u));  x = x - mean(x);
z = log(max(T.wtd(u), 1));  S.zm = mean(z);  g = in1(u);
b = rt_huber([double(g), double(~g), x, x.^2, (z - S.zm) .* g, (z - S.zm) .* (~g)], y);
D.depth = exp(z);  D.ratio = exp(y - b(3) * x - b(4) * x.^2);  D.g = 2 - g;
S.a = b(1:2)';  S.d = b(5:6)';
end
