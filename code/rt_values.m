function S = rt_values(nb)
% How far the ratios at the field cells depend on the field values that are used, on the way eight models are made into one
% value, and on the limit between humid and dry. This check was made after the results were known (notes/field_values.md).
% row       the three ratios of rt_choices (recharge, runoff with the map of rivers, recharge per unit of runoff) and, in near,
%           ratio, runoff with the rivers within 100 km, recharge per unit of runoff, and runoff with the map in the same cells
% group     all             the field values of the article
%           technique       without the techniques 'baseflow' and 'model'
%           not derived     the same, and without the study of Virginia (Sanford et al., 2012), whose values come from river flow
%           by title        the same, and without every source whose title names river flow, baseflow or a model
%           named           'not derived', and only values with a technique in the table
%           no Australia    'not derived', and without the cells of Australia
%           bores           all, with the chloride of the bores of Lee et al. (2024) in place of the field value where a cell has 5
%           0.5 to 0.65     all, cells and rivers with P/E0 in this range
%           0.65, 0.75, 1   all, cells and rivers with at least this P/E0
%           0.65 not derived
% model     the eight models, their mean, H2MV, their median, their geometric mean (1 mm/yr added to each)
% left_out  the mean of seven models, each model left out once, with all values and with 'not derived'
% changed   verdicts of the first ten models that differ from those of the group 'all'
if nargin < 1, nb = 4000; end
p = rt_paths();  G = load(p.rivers);  T = load(fullfile(p.res, 'field_table.mat'));
f = T.use & ~isnan(T.R) & ~isnan(T.ai) & ~isnan(T.Rf);  [Qo, Bo] = rt_map(p, T.lon, T.lat, f);  f = f & ~isnan(Qo) & ~isnan(Bo);
[Rc, Qc] = rt_eight(p, T.lon, T.lat);  Rc(:, 10) = T.R;  Qc(:, 10) = mean(T.Qm, 2);  f = f & all(~isnan(Rc), 2) & all(~isnan(Qc), 2);
[Rr, Qr] = rt_eight(p, G.lon, G.lat);  D = rt_distance(T.lon, T.lat, G.lon, G.lat);
g = G.area <= 10000 & ~(G.snow >= 0.2) & ~isnan(G.ai) & ~isnan(G.q) & G.index > 0 & all(~isnan(Rr(:, 1:9)), 2) & all(~isnan(Qr(:, 1:9)), 2);
[Rc, Qc, Qr] = two_means(Rc, Qc, Qr);

vir = ~cellfun('isempty', strfind(T.ref, 'hydrologic cycle in Virginia'));  aus = strcmp(T.cont, 'Australia');
tec = ~strcmp(T.m, 'baseflow') & ~strcmp(T.m, 'model');  own = tec & ~vir;  text = lower(T.ref);  tit = false(size(own));
word = {'baseflow', 'base flow', 'stream flow', 'streamflow', 'hydrograph', 'discharge', 'runoff', 'model', 'simulat', 'swat'};
for i = 1:numel(word), tit = tit | ~cellfun('isempty', strfind(text, word{i})); end
L = rt_chloride(p, T.lon, T.lat, f & aus);  F = T.Rf;  k = aus & ~isnan(L(:, 2));  F(k) = L(k, 2);
S.group = {'all', 'technique', 'not derived', 'by title', 'named', 'no Australia', 'bores', '0.5 to 0.65', '0.65', '0.75', '1', '0.65 not derived'};
all1 = true(size(f));  sel = {all1, tec, own, own & ~tit, own & ~strcmp(T.m, 'none'), own & ~aus, all1, all1, all1, all1, all1, own};
low = [0.5 0.5 0.5 0.5 0.5 0.5 0.5 0.5 0.65 0.75 1 0.65];  high = Inf(1, 12);  high(8) = 0.65;  S.climate = {'humid', 'dry'};  S.row = {};  S.changed = {};  S.left_out = {};
S.model = {'CLM4.5', 'CWatM', 'H08', 'JULES-W1', 'LPJmL', 'MATSIRO', 'PCR-GLOBWB', 'WaterGAP2', 'mean of eight', 'H2MV', 'median of eight', 'geometric mean'};
S.words = word;  S.virginia = [sum(f & vir), sum(f & vir & T.ai >= 0.5), sum(f & vir & ~tec & T.ai >= 0.5)];  S.bores = [sum(f & k & T.ai >= 0.5), sum(f & k & T.ai < 0.5)];
v = cell(2, numel(sel), 12, 5);
for c = 1:2
  for k = 1:numel(sel)
    if c == 2 && k > 7, continue, end
    R = T.Rf;  if k == 7, R = F; end
    if c == 1, i = f & sel{k} & T.ai >= low(k) & T.ai < high(k);  u = g & G.ai >= low(k) & G.ai < high(k); else, i = f & sel{k} & T.ai < 0.5;  u = g & G.ai < 0.5; end
    for m = 1:12
      r = ratios(T, G, D, i, u, R, Rc(:, m), Qo, Qc(:, m), Qr(:, m), nb);
      r.climate = S.climate{c};  r.name = S.group{k};  r.model = S.model{m};  S.row{end + 1} = r;  q = r.near;
      v(c, k, m, :) = [side(r), side(q, 2:3)];
      fprintf('%-5s %-16s %-15s n %3d (%2d) %.2f [%.2f %.2f] = %.2f [%.2f %.2f] x %.2f [%.2f %.2f] | once %.2f [%.2f %.2f] = %.2f [%.2f %.2f] x %.2f [%.2f %.2f] | near %3d (%2d) %.2f [%.2f %.2f] = %.2f [%.2f %.2f] x %.2f [%.2f %.2f], map %.2f [%.2f %.2f] once %.2f [%.2f %.2f] = %.2f [%.2f %.2f] x %.2f [%.2f %.2f], map %.2f [%.2f %.2f]\n', ...
        r.climate, r.name, r.model, r.n, r.blocks, [r.f; r.lo; r.hi], [r.fb; r.lob; r.hib], q.n, q.blocks, [q.f; q.lo; q.hi], [q.fb; q.lob; q.hib]);
      part = {'recharge', 'runoff', 'recharge per unit of runoff', 'runoff near', 'recharge per unit of runoff near'};
      for j = 1:5
        if k > 1 && m <= 10 && ~strcmp(v{c, k, m, j}, v{c, 1, m, j})
          S.changed{end + 1} = struct('climate', S.climate{c}, 'name', S.group{k}, 'model', S.model{m}, 'factor', part{j}, 'before', v{c, 1, m, j}, 'after', v{c, k, m, j});
        end
      end
    end
  end
end
for k = [1 3]
  for m = 1:8
    o = setdiff(1:8, m);  i = f & sel{k} & T.ai >= 0.5;  u = g & G.ai >= 0.5;
    r = ratios(T, G, D, i, u, T.Rf, mean(Rc(:, o), 2), Qo, mean(Qc(:, o), 2), mean(Qr(:, o), 2), nb);  r.climate = 'humid';  r.name = S.group{k};  r.model = S.model{m};
    S.left_out{end + 1} = r;  fprintf('humid %-16s without %-11s %.2f = %.2f x %.2f | once %.2f = %.2f x %.2f\n', r.name, r.model, r.f, r.fb);
  end
end
for i = 1:numel(S.changed), r = S.changed{i};  fprintf('changed: %s, %s, %s, %s: %s -> %s\n', r.climate, r.name, r.model, r.factor, r.before, r.after); end
fid = fopen(fullfile(p.res, 'values.json'), 'w');  fprintf(fid, '%s\n', jsonencode(S));  fclose(fid);
end

function [Rc, Qc, Qr] = two_means(Rc, Qc, Qr)
% Columns 11 and 12: median and geometric mean of the eight models.
Rc(:, 11) = median(Rc(:, 1:8), 2);  Rc(:, 12) = exp(mean(log(Rc(:, 1:8) + 1), 2)) - 1;
Qc(:, 11) = median(Qc(:, 1:8), 2);  Qc(:, 12) = exp(mean(log(Qc(:, 1:8) + 1), 2)) - 1;
Qr(:, 11) = median(Qr(:, 1:8), 2);  Qr(:, 12) = exp(mean(log(Qr(:, 1:8) + 1), 2)) - 1;
end

function r = ratios(T, G, D, i, u, R, Rm, Qo, Qm, Qr, nb)
% The ratios in the cells i, with the map and, in near, with the rivers u within 100 km.
y = NaN(numel(i), 5);  y(:, 1) = log((R + 1) ./ (Rm + 1));  y(:, 2) = log((Qo + 1) ./ (Qm + 1));  y(:, 3) = y(:, 1) - y(:, 2);
h = log((G.q + 1) ./ (Qr + 1));  u = u & ~isnan(h);
for s = find(i)', j = find(u & D(s, :)' <= 100);  if ~isempty(j), y(s, 4) = mean(h(j)); end, end
y(:, 5) = y(:, 1) - y(:, 4);
w = find(i);  rt_rand('start', 12);  r = rt_means(y(w, 1:3), T.lon(w), T.lat(w), nb);  r.n = numel(w);
w = find(i & ~isnan(y(:, 4)));  rt_rand('start', 12);  q = rt_means(y(w, [1 4 5 2]), T.lon(w), T.lat(w), nb);  q.n = numel(w);  r.near = q;
end

function v = side(r, j)
% Verdict on each column: the model has too much (both intervals below 1), too little (both above 1), or it is undecided.
if nargin < 2, j = 1:numel(r.f); end
v = cell(1, numel(j));
for i = 1:numel(j)
  v{i} = 'undecided';
  if r.hi(j(i)) < 1 && r.hib(j(i)) < 1, v{i} = 'too much'; elseif r.lo(j(i)) > 1 && r.lob(j(i)) > 1, v{i} = 'too little'; end
end
end
