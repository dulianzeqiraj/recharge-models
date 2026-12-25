function S = rt_by_climate(nb)
% Runoff and evaporation of the rivers over those of the models in classes of P/PET, rivers of the main group. This step
% had no rule in advance. It was added after the results, to see where the excess of runoff comes from and why it is larger
% near the humid field cells than at all humid rivers.
% runoff        (q + 1)/(Qm + 1), as in the fifth step; columns: the eight models and their mean
% evaporation   (P - q + 1)/(a Em + 1), P the rain of the catchment, a the factor of rt_months.
%               Columns: seven models without MATSIRO, and their mean. Rivers with more runoff than rain are left out (their
%               number in n_above), and those where the balance of one of the seven models leaves more than a quarter of the
%               rain (n_open), as in the eleventh step
% rain          (P + 1)/(Pm + 1), the same rivers as for the evaporation
% flux          medians, mm/yr, the same rivers: rain, runoff and their difference, of the catchments; rain, runoff and
%               evaporation of the mean of the seven models
% part          part of the humid rivers in each class: all rivers, and rivers within 100 km of the field cells, where each
%               cell counts once
% standard      runoff ratio of all humid rivers when the classes get the parts they have near the field cells
% p_pet         quartiles of P/PET: all humid rivers, and the mean of the rivers of each field cell
if nargin < 1, nb = 4000; end
p = rt_paths();  G = load(p.rivers);  T = load(fullfile(p.res, 'field_table.mat'));  P = rt_river_climate(p, G);
[R, Q] = rt_eight(p, G.lon, G.lat);  [a, b] = rt_eight(p, T.lon, T.lat);  x = floor(G.lon * 2) / 2 + 0.25;  z = floor(G.lat * 2) / 2 + 0.25;
seven = [1:5 7 8];  dirs = {'clm45', 'cwatm', 'h08', 'jules-w1', 'lpjml', 'pcr-globwb', 'watergap2'};
Pm = rt_pick(fullfile(p.isimip, 'pr.csv'), x, z);  E = NaN(numel(x), 8);
for m = 1:7, E(:, m) = rt_months(dirs{m}) * rt_flux(p, dirs{m}, 'evap', x, z); end
closed = all(abs(repmat(Pm, 1, 7) - E(:, 1:7) - Q(:, seven)) <= repmat(Pm, 1, 7) / 4, 2);  E(:, 8) = mean(E(:, 1:7), 2);
g = G.area <= 10000 & ~(G.snow >= 0.2) & ~isnan(G.ai) & ~isnan(G.q) & G.index > 0 & all(~isnan(R(:, 1:9)), 2) & all(~isnan(Q(:, 1:9)), 2);
[Qo, Bo] = rt_map(p, T.lon, T.lat, T.use);
f = T.use & ~isnan(T.R) & ~isnan(T.ai) & ~isnan(T.Rf) & ~isnan(Qo) & ~isnan(Bo) & all(~isnan(a(:, 1:8)), 2) & all(~isnan(b(:, 1:8)), 2) & T.ai >= 0.5;
S.model = {'CLM4.5', 'CWatM', 'H08', 'JULES-W1', 'LPJmL', 'MATSIRO', 'PCR-GLOBWB', 'WaterGAP2', 'mean of eight'};  S.model_evaporation = [S.model(seven), {'mean of seven'}];
S.edges = [0 0.2 0.35 0.5 0.65 0.8 1 1.5 Inf];  n = numel(S.edges) - 1;
y = log(bsxfun(@rdivide, G.q + 1, Q(:, 1:9) + 1));  w = log((P + 1) ./ (Pm + 1));  c = NaN(n, 9);  S.runoff = {};  S.evaporation = {};  S.rain = {};
for i = 1:n
  s = g & G.ai >= S.edges(i) & G.ai < S.edges(i + 1);  k = find(s);  rt_rand('start', 13);
  r = rt_means(y(k, :), G.lon(k), G.lat(k), nb);  r.from = S.edges(i);  r.to = S.edges(i + 1);  r.n = numel(k);  S.runoff{i} = r;  c(i, :) = log(r.f);
  k = find(s & P > G.q & closed);  v = log(bsxfun(@rdivide, P(k) - G.q(k) + 1, E(k, :) + 1));  rt_rand('start', 13);  t = rt_means([v, w(k)], G.lon(k), G.lat(k), nb);
  e = part(t, 1:8);  e.n = numel(k);  e.n_above = sum(s & ~(P > G.q));  e.n_open = sum(s & ~closed);  S.evaporation{i} = e;  S.rain{i} = part(t, 9);
  S.flux(i, :) = median([P(k), G.q(k), P(k) - G.q(k), Pm(k), mean(Q(k, seven), 2), E(k, 8)], 1);
  fprintf('P/PET %.2f-%.2f  n %4d (%3d)  mean of eight: runoff %.2f [%.2f %.2f] once %.2f [%.2f %.2f] | n %4d, mean of seven: evaporation %.2f [%.2f %.2f] once %.2f [%.2f %.2f] | rain %.2f once %.2f | %d above rain, %d open\n   runoff %s| evaporation %s\n', r.from, r.to, r.n, r.blocks, ...
    r.f(9), r.lo(9), r.hi(9), r.fb(9), r.lob(9), r.hib(9), e.n, e.f(8), e.lo(8), e.hi(8), e.fb(8), e.lob(8), e.hib(8), S.rain{i}.f, S.rain{i}.fb, e.n_above, e.n_open, sprintf('%.2f ', r.f(1:8)), sprintf('%.2f ', e.f(1:7)));
end
disp(round(S.flux));
h = g & G.ai >= 0.5;  D = rt_distance(T.lon, T.lat, G.lon, G.lat);  q = zeros(numel(f), n);  u = NaN(numel(f), 1);
for i = find(f)'
  j = find(h & D(i, :)' <= 100);  if isempty(j), continue, end
  for k = 1:n, q(i, k) = mean(G.ai(j) >= S.edges(k) & G.ai(j) < S.edges(k + 1)); end
  u(i) = mean(G.ai(j));
end
S.part = [cellfun(@(r) r.n * (r.from >= 0.5), S.runoff) / sum(h); mean(q(~isnan(u), :), 1)];
S.standard = exp(sum(bsxfun(@times, S.part(2, :)', c), 1));  S.humid = exp(mean(y(h, :), 1));
S.p_pet = [rt_quant(G.ai(h), [0.25 0.5 0.75])'; rt_quant(u(~isnan(u)), [0.25 0.5 0.75])'];
fprintf('part of the classes: all %s, near %s\nP/PET: all %s, near %s\nratio of the mean of eight: all %.2f, with the climates near the field cells %.2f\n', mat2str(S.part(1, :), 2), mat2str(S.part(2, :), 2), ...
  mat2str(S.p_pet(1, :), 3), mat2str(S.p_pet(2, :), 3), S.humid(9), S.standard(9));
S.edges = S.edges(1:n);
fid = fopen(fullfile(p.res, 'by_climate.json'), 'w');  fprintf(fid, '%s\n', jsonencode(S));  fclose(fid);
end

function e = part(t, k)
for s = {'f', 'lo', 'hi', 'fb', 'lob', 'hib', 'm'}, e.(s{1}) = t.(s{1})(k); end
end
