function S = rt_rivers(nb, first)
% Second step (plan_2.md). In each cell the ratio of field to model recharge is split into three factors with
% runoff Qo and baseflow Bo of a map built on measured rivers:
%   (Rf + 1)/(Rm + 1) = (b Qo + 1)/(Rm + 1) * (Bo + 1)/(b Qo + 1) * (Rf + 1)/(Bo + 1),
% that is runoff, share of baseflow, and recharge beyond baseflow. The model has recharge = baseflow = b Q.
% Runoff from three sources; the share of baseflow is always that of Cheng et al. (2025):
%   Cheng     runoff of Cheng et al. (2025), 0.25 degree cells
%   G-RUN     Ghiggi et al. (2021), mean of 2001-2019
%   WaterGAP  runoff of WaterGAP in the table of Wan et al. (2024)
% f, lo, hi     geometric means over the cells: ratio and its three factors; 95% intervals from
%               resampling blocks of 5 x 5 degrees
% fb, lob, hib  the same with each block counted once
% m, mlo, mhi   medians over the cells; mb, mblo, mbhi medians of the block medians. The three factors of a
%               median do not multiply to the median of the ratio.
% first: true for the first version of the map (Cheng et al., 2023), the source of plan_2.md.
if nargin < 1, nb = 4000; end
p = rt_paths();
if nargin > 1 && first, p.flow = p.flow1;  p.base = p.base1; end
T = load(fullfile(p.res, 'field_table.mat'));
u = T.use & ~isnan(T.R) & ~isnan(T.ai) & ~isnan(T.Rf);
[Q1, B1] = rt_map(p, T.lon, T.lat, u);
S.source = {'Cheng', 'G-RUN', 'WaterGAP'};
Qo = [Q1, grun(p, T, u), T.Qwg];
share = B1 ./ Q1;
Q = mean(T.Qm, 2);  b = T.R ./ Q;
S.cells = sum(u);  u = u & all(~isnan(Qo), 2) & ~isnan(share);  S.with_runoff = sum(u);

vir = ~cellfun('isempty', strfind(T.ref, 'hydrologic cycle in Virginia'));
rec = ~strcmp(T.m, 'none');
own = ~strcmp(T.m, 'baseflow') & ~strcmp(T.m, 'model');
big = strcmp(T.cont, 'Africa') | strcmp(T.cont, 'Australia') | strcmp(T.cont, 'North America');
S.name = {'all', 'without Virginia', 'without baseflow and models', 'method recorded', 'Africa', 'Australia', ...
          'North America', 'other regions', 'Virginia', 'WTF', 'chloride', 'tracers', 'water balance', 'not recorded'};
sel = {true(size(u)), ~vir, own, rec, strcmp(T.cont, 'Africa'), strcmp(T.cont, 'Australia'), strcmp(T.cont, 'North America'), ...
       ~big, vir, strcmp(T.m, 'WTF'), strcmp(T.m, 'CMB'), strcmp(T.m, 'tracer'), strcmp(T.m, 'balance'), ~rec};
S.climate = {'dry', 'humid'};  S.row = {};  S.identity = 0;  h = 0;
for k = 1:3
  Bo = share .* Qo(:, k);
  y = log([(T.Rf + 1) ./ (T.R + 1), (b .* Qo(:, k) + 1) ./ (T.R + 1), (Bo + 1) ./ (b .* Qo(:, k) + 1), (T.Rf + 1) ./ (Bo + 1)]);
  S.identity = max(S.identity, max(abs(y(u, 1) - sum(y(u, 2:4), 2))));
  rt_rand('start', 2);
  for c = 1:2
    for i = 1:numel(sel)
      if c == 1, q = find(u & sel{i} & T.ai < 0.5); else, q = find(u & sel{i} & T.ai >= 0.5); end
      if isempty(q), continue, end                    % no dry cell in Virginia
      G = rt_means(y(q, :), T.lon(q), T.lat(q), nb);
      G.source = S.source{k};  G.climate = S.climate{c};  G.name = S.name{i};  G.n = numel(q);
      G.field = mean(T.Rf(q));  G.model = mean(T.R(q));  G.baseflow = mean(Bo(q));       % mm/yr
      G.runoff = mean(Qo(q, k));  G.runoff_model = mean(Q(q));                           % mm/yr
      G.share_model = 100 * sum(T.R(q)) / sum(Q(q));   G.share_rivers = 100 * sum(Bo(q)) / sum(Qo(q, k));
      h = h + 1;  S.row{h} = G;
      if i <= 9
        fprintf('%-8s %-5s %-27s n %3d (%2d) ratio %.2f = %.2f x %.2f x %.2f [%.2f %.2f] | blocks once %.2f = %.2f x %.2f x %.2f [%.2f %.2f]\n', ...
          G.source, G.climate, G.name, G.n, G.blocks, G.f, G.lo(4), G.hi(4), G.fb, G.lob(4), G.hib(4));
      end
    end
  end
end
end

function q = grun(p, T, u)
% Mean runoff of 2001-2019 in each half-degree cell, mm/yr. The file starts in January 1902.
x = double(ncread(p.grun, 'X'));  y = double(ncread(p.grun, 'Y'));
q = NaN(numel(u), 1);  t0 = (2001 - 1902) * 12;  days = [31 28 31 30 31 30 31 31 30 31 30 31];
w = [];  for yr = 2001:2019, d = days;  if mod(yr, 4) == 0, d(2) = 29; end, w = [w, d]; end %#ok<AGROW>
A = zeros(numel(x), numel(y));
for m = 1:12:numel(w)
  R = double(ncread(p.grun, 'Runoff', [1 1 t0 + m], [Inf Inf 12]));  R(R < -9000) = NaN;
  for k = 1:12, A = A + R(:, :, k) * w(m + k - 1); end
end
A = A / 19;
for i = find(u)'
  [~, ii] = min(abs(x - T.lon(i)));  [~, jj] = min(abs(y - T.lat(i)));
  q(i) = A(ii, jj);
end
end
