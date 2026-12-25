function S = rt_lee(nb)
% Thirteenth step (plan_13.md). Do the results rest on the field values of Australia?
% chloride  field recharge over the recharge that Lee et al. (2024) find from chloride, (Rf + 1)/(RL + 1), in the Australian
%           field cells. Columns: mean of their map over the cell; geometric mean of their bores (at least 5), one value for
%           each cell of the map. median: field, map and field, bores, mm/yr
% row       the three ratios of rt_choices (recharge, runoff with the map of rivers, recharge per unit of runoff) and, in near,
%           ratio, runoff with the rivers within 100 km and recharge per unit of runoff, for three groups of field cells:
%           without the Australian cells; all cells with the map of Lee et al. in place of the field value in Australia;
%           the Australian cells alone (for information)
% changed   verdicts of the first two groups that differ from those with all cells and the field values
if nargin < 1, nb = 4000; end
p = rt_paths();  G = load(p.rivers);  T = load(fullfile(p.res, 'field_table.mat'));
f = T.use & ~isnan(T.R) & ~isnan(T.ai) & ~isnan(T.Rf);  [Qo, Bo] = rt_map(p, T.lon, T.lat, f);  f = f & ~isnan(Qo) & ~isnan(Bo);
[Rc, Qc] = rt_eight(p, T.lon, T.lat);  Rc(:, 10) = T.R;  Qc(:, 10) = mean(T.Qm, 2);  f = f & all(~isnan(Rc), 2) & all(~isnan(Qc), 2);
S.climate = {'humid', 'dry'};  aus = strcmp(T.cont, 'Australia');  [L, n] = rt_chloride(p, T.lon, T.lat, f & aus);
S.cells = [sum(f & T.ai >= 0.5), sum(f & T.ai < 0.5); sum(f & aus & T.ai >= 0.5), sum(f & aus & T.ai < 0.5)];
name = {'map', 'bores'};  S.chloride = {};
for c = 1:2                                                                                    % A
  lim = zeros(2, 4);
  for j = 1:2
    w = find(f & aus & (T.ai >= 0.5) == (c == 1) & ~isnan(L(:, j)));  rt_rand('start', 13);
    r = rt_means(log((T.Rf(w) + 1) ./ (L(w, j) + 1)), T.lon(w), T.lat(w), nb);  r.climate = S.climate{c};  r.recharge = name{j};  r.n = numel(w);
    r.median = [median(T.Rf(w)), median(L(w, j))];  r.mean = [mean(T.Rf(w)), mean(L(w, j))];  r.bores = median(n(w));  S.chloride{end + 1} = r;
    lim(j, :) = [r.lo, r.lob, r.hi, r.hib];
    fprintf('%-5s field over %-5s n %3d (%2d) %.2f [%.2f %.2f] once %.2f [%.2f %.2f] | median %.1f and %.1f, mean %.1f and %.1f mm/yr\n', ...
      r.climate, r.recharge, r.n, r.blocks, r.f, r.lo, r.hi, r.fb, r.lob, r.hib, r.median, r.mean);
  end
  if all(all(lim(:, 1:2) > 1)), S.field{c} = 'higher than the chloride';
  elseif all(all(lim(:, 3:4) < 1)), S.field{c} = 'lower'; else, S.field{c} = 'undecided'; end
  fprintf('%s, field values of Australia: %s\n', S.climate{c}, S.field{c});
end

[Rr, Qr] = rt_eight(p, G.lon, G.lat);  D = rt_distance(T.lon, T.lat, G.lon, G.lat);           % B
g = G.area <= 10000 & ~(G.snow >= 0.2) & ~isnan(G.ai) & ~isnan(G.q) & G.index > 0 & all(~isnan(Rr(:, 1:9)), 2) & all(~isnan(Qr(:, 1:9)), 2);
S.model = {'CLM4.5', 'CWatM', 'H08', 'JULES-W1', 'LPJmL', 'MATSIRO', 'PCR-GLOBWB', 'WaterGAP2', 'mean of eight', 'H2MV'};
S.group = {'all', 'without Australia', 'chloride in Australia', 'Australia'};  F = T.Rf;  k = aus & ~isnan(L(:, 1));  F(k) = L(k, 1);
S.no_map = sum(f & aus & isnan(L(:, 1)));  sel = {f, f & ~aus, f & ~(aus & isnan(L(:, 1))), f & aus};  S.row = {};  S.changed = {};  v = cell(2, 4, 10, 5);
for c = 1:2
  for k = 1:4
    R = T.Rf;  if k == 3, R = F; end
    for m = 1:10
      i = sel{k} & (T.ai >= 0.5) == (c == 1);  y = NaN(numel(f), 5);
      y(:, 1) = log((R + 1) ./ (Rc(:, m) + 1));  y(:, 2) = log((Qo + 1) ./ (Qc(:, m) + 1));  y(:, 3) = y(:, 1) - y(:, 2);
      h = log((G.q + 1) ./ (Qr(:, m) + 1));  u = g & (G.ai >= 0.5) == (c == 1) & ~isnan(h);
      for s = find(i)', j = find(u & D(s, :)' <= 100);  if ~isempty(j), y(s, 4) = mean(h(j)); end, end
      y(:, 5) = y(:, 1) - y(:, 4);
      w = find(i);  rt_rand('start', 13);  r = rt_means(y(w, 1:3), T.lon(w), T.lat(w), nb);  r.n = numel(w);
      w = find(i & ~isnan(y(:, 4)));  rt_rand('start', 13);  q = rt_means(y(w, [1 4 5]), T.lon(w), T.lat(w), nb);  q.n = numel(w);  r.near = q;
      r.climate = S.climate{c};  r.model = S.model{m};  r.name = S.group{k};  S.row{end + 1} = r;
      v(c, k, m, :) = [side(r), side(q, 2:3)];
      fprintf('%-5s %-21s %-13s n %3d (%2d) %.2f [%.2f %.2f] = %.2f [%.2f %.2f] x %.2f [%.2f %.2f] | once %.2f [%.2f %.2f] = %.2f [%.2f %.2f] x %.2f [%.2f %.2f] | near %3d (%2d) %.2f [%.2f %.2f] x %.2f once %.2f [%.2f %.2f] x %.2f\n', ...
        r.climate, r.name, r.model, r.n, r.blocks, [r.f; r.lo; r.hi], [r.fb; r.lob; r.hib], q.n, q.blocks, q.f(2), q.lo(2), q.hi(2), q.f(3), q.fb(2), q.lob(2), q.hib(2), q.fb(3));
      for j = 1:3
        if (k == 2 || k == 3) && ~strcmp(v{c, k, m, j}, v{c, 1, m, j})
          part = {'recharge', 'runoff', 'recharge per unit of runoff'};
          S.changed{end + 1} = struct('climate', S.climate{c}, 'name', S.group{k}, 'model', S.model{m}, 'factor', part{j}, 'before', v{c, 1, m, j}, 'after', v{c, k, m, j});
        end
      end
    end
  end
end
for i = 1:numel(S.changed), r = S.changed{i};  fprintf('changed: %s, %s, %s, %s: %s -> %s\n', r.climate, r.name, r.model, r.factor, r.before, r.after); end
if strcmp(v{1, 2, 9, 2}, 'too much') && strcmp(v{1, 2, 9, 4}, 'too much'), S.runoff = 'does not rest on Australia'; else, S.runoff = 'rests on Australia, wholly or in part'; end
if strcmp(v{1, 2, 9, 3}, 'too little') && strcmp(v{1, 3, 9, 3}, 'too little'), S.second = 'does not rest on the field values of Australia'; else, S.second = 'rests on the field values of Australia, wholly or in part'; end
fprintf('excess of runoff, humid: %s\nsecond factor, humid: %s\n', S.runoff, S.second);
fid = fopen(fullfile(p.res, 'lee.json'), 'w');  fprintf(fid, '%s\n', jsonencode(S));  fclose(fid);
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
