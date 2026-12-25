function S = rt_choices(nb)
% Eleventh step, part C (plan_11.md), for information. Field / model recharge, runoff ratio and recharge per unit of runoff
% in the field cells, with other choices: size of the blocks and the amount added to each value. The last two were added after
% the step: the recharge of the models for whole years (factor of rt_months), and the cells and rivers in which no model has more
% runoff than rain. above_rain, above_rain_rivers: number of cells and rivers with more runoff than rain, by climate and model;
% cell: the field cells among them, with rain, runoff and recharge of the model, mm/yr.
% Columns of f, lo, hi, fb, lob, hib: ratio; runoff of the map over runoff of the model, (Qo + a)/(Qm + a); the first divided by
% the second; and the same two factors with the rivers within 100 km. Rows without rivers are left out of the last two.
if nargin < 1, nb = 4000; end
p = rt_paths();  G = load(p.rivers);  T = load(fullfile(p.res, 'field_table.mat'));
f = T.use & ~isnan(T.R) & ~isnan(T.ai) & ~isnan(T.Rf);  [Qo, Bo] = rt_map(p, T.lon, T.lat, f);  f = f & ~isnan(Qo) & ~isnan(Bo);
[Rc, Qc] = rt_eight(p, T.lon, T.lat);  Rc(:, 10) = T.R;  Qc(:, 10) = mean(T.Qm, 2);  f = f & all(~isnan(Rc), 2) & all(~isnan(Qc), 2);
[Rr, Qr] = rt_eight(p, G.lon, G.lat);  D = rt_distance(T.lon, T.lat, G.lon, G.lat);
g = G.area <= 10000 & ~(G.snow >= 0.2) & ~isnan(G.ai) & ~isnan(G.q) & G.index > 0 & all(~isnan(Rr(:, 1:9)), 2) & all(~isnan(Qr(:, 1:9)), 2);
S.model = {'CLM4.5', 'CWatM', 'H08', 'JULES-W1', 'LPJmL', 'MATSIRO', 'PCR-GLOBWB', 'WaterGAP2', 'mean of eight', 'H2MV'};
S.climate = {'humid', 'dry'};  S.choice = {'as in the article', 'blocks of 2.5 degrees', 'blocks of 10 degrees', '0.1 mm added', '5 mm added', 'recharge of whole years', ...
  'no runoff above rain'};
dirs = {'clm45', 'cwatm', 'h08', 'jules-w1', 'lpjml', 'matsiro', 'pcr-globwb', 'watergap2'};  Rw = Rc;
for m = 1:8, Rw(:, m) = rt_months(dirs{m}) * Rc(:, m); end
Rw(:, 9) = mean(Rw(:, 1:8), 2);
half = @(v) floor(v * 2) / 2 + 0.25;  rain = @(lon, lat) rt_pick(fullfile(p.isimip, 'pr.csv'), half(lon), half(lat));
P = rain(T.lon, T.lat);  hf = bsxfun(@gt, Qc(:, 1:8), P);  hg = bsxfun(@gt, Qr(:, 1:8), rain(G.lon, G.lat));  S.cell = {};
for c = 1:2
  S.above_rain(c, :) = sum(hf(f & (T.ai >= 0.5) == (c == 1), :), 1);  S.above_rain_rivers(c, :) = sum(hg(g & (G.ai >= 0.5) == (c == 1), :), 1);
  for m = 1:8
    for i = find(f & (T.ai >= 0.5) == (c == 1) & hf(:, m))'
      S.cell{end + 1} = struct('climate', S.climate{c}, 'model', S.model{m}, 'lat', T.lat(i), 'lon', T.lon(i), 'rain', P(i), 'runoff', Qc(i, m), 'recharge', Rc(i, m));
    end
  end
end
size1 = [5 2.5 10 5 5 5 5];  add = [1 1 1 0.1 5 1 1];  S.row = {};
for c = 1:2
  for k = 1:7
    a = add(k);  Rk = Rc;  if k == 6, Rk = Rw; end
    ff = f;  gg = g;  if k == 7, ff = f & ~any(hf, 2);  gg = g & ~any(hg, 2); end
    for m = 1:10
      y = NaN(numel(f), 5);  y(:, 1) = log((T.Rf + a) ./ (Rk(:, m) + a));  y(:, 2) = log((Qo + a) ./ (Qc(:, m) + a));
      h = log((G.q + a) ./ (Qr(:, m) + a));  v = gg & (G.ai >= 0.5) == (c == 1) & ~isnan(h);  i = ff & (T.ai >= 0.5) == (c == 1);
      for s = find(i)', j = find(v & D(s, :)' <= 100);  if ~isempty(j), y(s, 4) = mean(h(j)); end, end
      y(:, 3) = y(:, 1) - y(:, 2);  y(:, 5) = y(:, 1) - y(:, 4);
      w = find(i);  rt_rand('start', 12);  r = rt_means(y(w, 1:3), T.lon(w), T.lat(w), nb, size1(k));  r.n = numel(w);
      w = find(i & ~isnan(y(:, 4)));  rt_rand('start', 12);  q = rt_means(y(w, [1 4 5]), T.lon(w), T.lat(w), nb, size1(k));  q.n = numel(w);  r.near = q;
      r.climate = S.climate{c};  r.model = S.model{m};  r.choice = S.choice{k};  S.row{end + 1} = r;
      fprintf('%-5s %-21s %-13s n %3d (%3d) %.2f [%.2f %.2f] = %.2f [%.2f %.2f] x %.2f [%.2f %.2f] | once %.2f [%.2f %.2f] = %.2f [%.2f %.2f] x %.2f [%.2f %.2f] | near %3d (%2d) %.2f = %.2f [%.2f %.2f] x %.2f once %.2f = %.2f [%.2f %.2f] x %.2f\n', ...
        r.climate, r.choice, r.model, r.n, r.blocks, [r.f; r.lo; r.hi], [r.fb; r.lob; r.hib], q.n, q.blocks, q.f(1), q.f(2), q.lo(2), q.hi(2), q.f(3), q.fb(1), q.fb(2), q.lob(2), q.hib(2), q.fb(3));
    end
  end
end
fid = fopen(fullfile(p.res, 'choices.json'), 'w');  fprintf(fid, '%s\n', jsonencode(S));  fclose(fid);
end
