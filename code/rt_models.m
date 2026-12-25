function S = rt_models(nb)
% Fourth step (plan_4.md). Field recharge against eight global water models (Gnann et al., 2023) and H2MV, in the
% same half-degree cells. For each model m, with runoff Qo and baseflow Bo of the map of measured rivers:
%   (Rf + 1)/(Rm + 1) = (s Qo + 1)/(Rm + 1) * (Bo + 1)/(s Qo + 1) * (Rf + 1)/(Bo + 1),   s = Rm/Qm,
% that is runoff, share of recharge in runoff, and field recharge beyond baseflow. The last factor holds no model value.
% f, lo, hi     geometric means over the cells: ratio, its three factors, and the product of the last two, which needs no
%               separation of baseflow; 95% intervals from blocks of 5 x 5 degrees
% fb, lob, hib  the same with each block counted once
% rank          Spearman correlation between |ln| of the product of the first two factors and |ln| of the ratio, dry and humid
if nargin < 1, nb = 4000; end
p = rt_paths();
T = load(fullfile(p.res, 'field_table.mat'));
u = T.use & ~isnan(T.R) & ~isnan(T.ai) & ~isnan(T.Rf);
[Qo, Bo] = rt_map(p, T.lon, T.lat, u);
u = u & ~isnan(Qo) & ~isnan(Bo);
S.model = {'CLM4.5', 'CWatM', 'H08', 'JULES-W1', 'LPJmL', 'MATSIRO', 'PCR-GLOBWB', 'WaterGAP2', 'H2MV', 'mean of eight'};
dirs = {'clm45', 'cwatm', 'h08', 'jules-w1', 'lpjml', 'matsiro', 'pcr-globwb', 'watergap2'};
n = numel(T.lon);  R = NaN(n, 10);  Q = NaN(n, 10);
for m = 1:8
  R(:, m) = rt_flux(p, dirs{m}, 'qr', T.lon, T.lat);
  Q(:, m) = rt_flux(p, dirs{m}, 'qtot', T.lon, T.lat);
end
R(:, 9) = T.R;  Q(:, 9) = mean(T.Qm, 2);
S.negative = [sum(R(u, 1:9) < 0, 1); sum(Q(u, 1:9) < 0, 1)];     % cells where the model has a loss; set to zero
R(R < 0) = 0;  Q(Q < 0) = 0;                                      % a missing value stays missing
R(:, 10) = mean(R(:, 1:8), 2);  Q(:, 10) = mean(Q(:, 1:8), 2);
S.cells = sum(u);  u = u & all(~isnan(R), 2) & all(~isnan(Q), 2);  S.used = sum(u);
vir = ~cellfun('isempty', strfind(T.ref, 'hydrologic cycle in Virginia'));
own = ~strcmp(T.m, 'baseflow') & ~strcmp(T.m, 'model');
S.name = {'all', 'without Virginia', 'without baseflow and models', 'Africa'};
sel = {true(n, 1), ~vir, own, strcmp(T.cont, 'Africa')};
S.climate = {'dry', 'humid'};  S.row = {};  h = 0;  S.identity = 0;  a = zeros(9, 4, 2);
for m = 1:10
  s = R(:, m) ./ Q(:, m);  k = Q(:, m) < 1;  s(k) = R(k, m) ./ (Q(k, m) + 1);
  y = log([(T.Rf + 1) ./ (R(:, m) + 1), (s .* Qo + 1) ./ (R(:, m) + 1), (Bo + 1) ./ (s .* Qo + 1), (T.Rf + 1) ./ (Bo + 1)]);
  y(:, 5) = y(:, 3) + y(:, 4);                                    % recharge per unit of runoff, field over model: no baseflow in it
  S.identity = max(S.identity, max(abs(y(u, 1) - sum(y(u, 2:4), 2))));
  rt_rand('start', 4);
  for c = 1:2
    for i = 1:numel(sel)
      if c == 1, q = find(u & sel{i} & T.ai < 0.5); else, q = find(u & sel{i} & T.ai >= 0.5); end
      if numel(q) < 5, continue, end
      G = rt_means(y(q, :), T.lon(q), T.lat(q), nb);
      G.model = S.model{m};  G.climate = S.climate{c};  G.name = S.name{i};  G.n = numel(q);
      G.field = median(T.Rf(q));  G.recharge = median(R(q, m));  G.runoff = median(Q(q, m));
      G.runoff_rivers = median(Qo(q));  G.baseflow_rivers = median(Bo(q));
      G.share = 100 * sum(R(q, m)) / sum(Q(q, m));  G.share_rivers = 100 * sum(Bo(q)) / sum(Qo(q));
      h = h + 1;  S.row{h} = G;
      if i == 1 && m <= 9, a(m, :, c) = abs(log([G.f(2) * G.f(3), G.f(1), G.fb(2) * G.fb(3), G.fb(1)])); end
      if i == 1
        fprintf('%-5s %-13s n %3d (%2d) %.2f [%.2f %.2f] = %.2f x %.2f x %.2f | once %.2f [%.2f %.2f] = %.2f x %.2f x %.2f | share %3.0f (%.0f)\n', ...
          G.climate, G.model, G.n, G.blocks, G.f(1), G.lo(1), G.hi(1), G.f(2:4), G.fb(1), G.lob(1), G.hib(1), G.fb(2:4), G.share, G.share_rivers);
      end
    end
  end
end
S.rank = zeros(2, 2);                                             % misfit to the rivers against misfit to the field values, nine models
for c = 1:2
  for j = 1:2
    [~, i1] = sort(a(:, 2 * j - 1, c));  [~, i2] = sort(a(:, 2 * j, c));  r = zeros(9, 2);  r(i1, 1) = 1:9;  r(i2, 2) = 1:9;
    r = corrcoef(r(:, 1), r(:, 2));  S.rank(c, j) = r(1, 2);
  end
end
fprintf('rank correlation over the nine models, all cells and each block once: dry %.2f %.2f, humid %.2f %.2f\n', S.rank');
fid = fopen(fullfile(p.res, 'models.json'), 'w');  fprintf(fid, '%s\n', jsonencode(S));  fclose(fid);
end
