function S = rt_balance(nb, note)
% Eleventh step, part A (plan_11.md). In the files of the global models the runoff is averaged over fewer years than the
% precipitation, the evaporation and the recharge. Here the runoff of the same 30 years is taken from the balance,
% Qb = P - a E, and the comparisons of steps 4, 5, 7 and 9 are repeated with Qb and a R. The factor a of a model is that of
% rt_months. With note = true it is a = 365.25/360 for every model, as written in plan_11.md, before it was known that the
% last of the 31 yearly sums of seven models holds one month only; the results then go to balance_plan_11.json.
% Seven models and their mean; MATSIRO is left out. A point counts for a model if |P - a E - Q| <= P/4.
%   field   columns: ratio, runoff, rest with Q; ratio, runoff, rest with Qb and a R. Runoff from the map, field cells
%   near    the same with the rivers within 100 km of the field cells
%   rivers  columns: runoff with Q, runoff with Qb; all rivers of the main group
%   share   index / share of recharge in the runoff of the model: four separations with Q, four with Qb
if nargin < 1, nb = 4000; end
if nargin < 2, note = false; end
p = rt_paths();  G = load(p.rivers);  T = load(fullfile(p.res, 'field_table.mat'));  B = rt_index_all(p, G);
S.model = {'CLM4.5', 'CWatM', 'H08', 'JULES-W1', 'LPJmL', 'PCR-GLOBWB', 'WaterGAP2', 'mean of seven'};  S.climate = {'humid', 'dry'};
f = T.use & ~isnan(T.R) & ~isnan(T.ai) & ~isnan(T.Rf);  [Qo, Bo] = rt_map(p, T.lon, T.lat, f);  f = f & ~isnan(Qo) & ~isnan(Bo);
[Rc, Qc, Qd, Re] = values(p, T.lon, T.lat, note);  [a, b] = rt_eight(p, T.lon, T.lat);  f = f & all(~isnan(a(:, 1:8)), 2) & all(~isnan(b(:, 1:8)), 2);
[Rr, Qr, Qs, Rs] = values(p, G.lon, G.lat, note);  [a, b] = rt_eight(p, G.lon, G.lat);
g = G.area <= 10000 & ~(G.snow >= 0.2) & ~isnan(G.ai) & ~isnan(G.q) & G.index > 0 & all(~isnan(a(:, 1:8)), 2) & all(~isnan(b(:, 1:8)), 2);
D = rt_distance(T.lon, T.lat, G.lon, G.lat);
S.field = {};  S.near = {};  S.rivers = {};  S.share = {};  S.above = zeros(2, 8);
for c = 1:2
  fc = f & (T.ai >= 0.5) == (c == 1);  gc = g & (G.ai >= 0.5) == (c == 1);
  for m = 1:8
    r1 = log((T.Rf + 1) ./ (Rc(:, m) + 1));  r2 = log((T.Rf + 1) ./ (Re(:, m) + 1));
    q1 = log((Qo + 1) ./ (Qc(:, m) + 1));    q2 = log((Qo + 1) ./ (Qd(:, m) + 1));                                       % map
    w = find(fc & ~isnan(q2));  y = [r1, q1, r1 - q1, r2, q2, r2 - q2];
    S.field{end + 1} = means(y(w, :), T.lon(w), T.lat(w), nb, S.climate{c}, S.model{m}, sum(fc) - numel(w), 2, 5, 'field');

    v = gc & ~isnan(Qs(:, m));  h1 = log((G.q + 1) ./ (Qr(:, m) + 1));  h2 = log((G.q + 1) ./ (Qs(:, m) + 1));  z = NaN(numel(f), 2);   % rivers
    for i = find(fc)'
      j = find(v & D(i, :)' <= 100);  if ~isempty(j), z(i, :) = [mean(h1(j)), mean(h2(j))]; end
    end
    y = [r1, z(:, 1), r1 - z(:, 1), r2, z(:, 2), r2 - z(:, 2)];  w = find(~isnan(z(:, 1)));
    S.near{end + 1} = means(y(w, :), T.lon(w), T.lat(w), nb, S.climate{c}, S.model{m}, NaN, 2, 5, 'near');
    w = find(v);
    S.rivers{end + 1} = means([h1(w), h2(w)], G.lon(w), G.lat(w), nb, S.climate{c}, S.model{m}, sum(gc) - numel(w), 1, 2, 'rivers');

    w = find(v & all(B > 0, 2));  x = [repmat(log((Rr(w, m) + 1) ./ (Qr(w, m) + 1)), 1, 4), repmat(log((Rs(w, m) + 1) ./ (Qs(w, m) + 1)), 1, 4)];
    rt_rand('start', 11);  r = rt_means(log([B(w, :), B(w, :)]) - x, G.lon(w), G.lat(w), nb);  r.climate = S.climate{c};  r.model = S.model{m};  r.n = numel(w);
    S.share{end + 1} = r;  if m <= 7, S.above(c, :) = S.above(c, :) + (r.lo > 1 & r.lob > 1); end
  end
  fprintf('%s: of seven models with too small a share, four separations, with Q %s and with Qb %s\n', S.climate{c}, sprintf('%d ', S.above(c, 1:4)), sprintf('%d ', S.above(c, 5:8)));
end
name = {'balance.json', 'balance_plan_11.json'};  fid = fopen(fullfile(p.res, name{1 + note}), 'w');  fprintf(fid, '%s\n', jsonencode(S));  fclose(fid);
end

function r = means(y, lon, lat, nb, climate, model, left, i, j, name)
% Means with the verdict on the runoff with Q (column i) and with Qb (column j).
rt_rand('start', 11);  r = rt_means(y, lon, lat, nb);  r.climate = climate;  r.model = model;  r.n = numel(lon);  r.left = left;
k = [i, j];  r.too_much = r.hi(k) < 1 & r.hib(k) < 1;  r.too_little = r.lo(k) > 1 & r.lob(k) > 1;
fprintf('%-6s %-5s %-13s n %4d (%3d) left out %3d | runoff with Q %.2f [%.2f %.2f] once %.2f [%.2f %.2f] | with Qb %.2f [%.2f %.2f] once %.2f [%.2f %.2f] | too much %d %d\n', ...
  name, climate, model, r.n, r.blocks, left, r.f(i), r.lo(i), r.hi(i), r.fb(i), r.lob(i), r.hib(i), r.f(j), r.lo(j), r.hi(j), r.fb(j), r.lob(j), r.hib(j), r.too_much);
end

function [R, Q, Qb, Ra] = values(p, lon, lat, note)
% Recharge and runoff of the files, runoff of the balance and recharge times a at the points; column 8 is the mean of the
% seven models.
dirs = {'clm45', 'cwatm', 'h08', 'jules-w1', 'lpjml', 'pcr-globwb', 'watergap2'};
x = floor(lon * 2) / 2 + 0.25;  y = floor(lat * 2) / 2 + 0.25;  R = NaN(numel(lon), 8);  Q = R;  Qb = R;
P = rt_pick(fullfile(p.isimip, 'pr.csv'), x, y);
for m = 1:7
  R(:, m) = rt_flux(p, dirs{m}, 'qr', x, y);
  Q(:, m) = rt_flux(p, dirs{m}, 'qtot', x, y);
  a(m) = rt_months(dirs{m});  if note, a(m) = 365.25 / 360; end
  Qb(:, m) = P - a(m) * rt_flux(p, dirs{m}, 'evap', x, y);
end
R(R < 0) = 0;  Q(Q < 0) = 0;  Ra = R;  Ra(:, 1:7) = bsxfun(@times, R(:, 1:7), a);                    % a missing value stays missing
Qb(~(abs(Qb - Q) <= repmat(P, 1, 8) / 4)) = NaN;  Qb = (Qb + abs(Qb)) / 2;
R(:, 8) = mean(R(:, 1:7), 2);  Ra(:, 8) = mean(Ra(:, 1:7), 2);  Q(:, 8) = mean(Q(:, 1:7), 2);  Qb(:, 8) = mean(Qb(:, 1:7), 2);
end
