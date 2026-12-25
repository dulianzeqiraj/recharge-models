function S = rt_models_rivers(nb)
% Fifth step (plan_5.md). Runoff and share of recharge of eight global models at measured rivers.
%   runoff ratio (q + 1)/(Qm + 1),   share ratio index/((Rm + 1)/(Qm + 1))
% Geometric means with each river once (f) and with each block of 5 x 5 degrees once (fb); medians m; 95% intervals
% from resampling the blocks.
if nargin < 1, nb = 4000; end
p = rt_paths();
G = load(p.rivers);  n = numel(G.lon);
S.model = {'CLM4.5', 'CWatM', 'H08', 'JULES-W1', 'LPJmL', 'MATSIRO', 'PCR-GLOBWB', 'WaterGAP2', 'mean of eight', 'H2MV'};
[R, Q] = rt_eight(p, G.lon, G.lat);                                  % not every river lies in a cell of H2MV
u = all(~isnan(R(:, 1:9)), 2) & all(~isnan(Q(:, 1:9)), 2) & G.index > 0 & ~isnan(G.ai) & ~isnan(G.q) & G.area <= 10000 & ~(G.snow >= 0.2);
S.total = n;  S.used = sum(u);
S.name = {'all', 'up to 2500 km2', 'without the United States', 'without Brazil'};
sel = {true(n, 1), G.area <= 2500, ~strcmp(G.country, 'United States'), ~strcmp(G.country, 'Brazil')};
S.climate = {'humid', 'dry'};  S.row = {};  h = 0;
for c = 1:2
  for m = 1:10
    y = log([(G.q + 1) ./ (Q(:, m) + 1), G.index ./ ((R(:, m) + 1) ./ (Q(:, m) + 1))]);
    rt_rand('start', 5);
    for i = 1:numel(sel)
      k = find(u & sel{i} & (G.ai >= 0.5) == (c == 1) & ~isnan(y(:, 2)));
      g = rt_means(y(k, :), G.lon(k), G.lat(k), nb);
      g.climate = S.climate{c};  g.model = S.model{m};  g.name = S.name{i};  g.n = numel(k);
      g.both = all([g.hi(1), g.hib(1)] < 1) && all([g.lo(2), g.lob(2)] > 1);
      h = h + 1;  S.row{h} = g;
      if i == 1
        fprintf('%-5s %-13s n %4d (%3d) runoff %.2f [%.2f %.2f] | once %.2f [%.2f %.2f]   share %.2f [%.2f %.2f] | once %.2f [%.2f %.2f]  both %d\n', ...
          g.climate, g.model, g.n, g.blocks, g.f(1), g.lo(1), g.hi(1), g.fb(1), g.lob(1), g.hib(1), g.f(2), g.lo(2), g.hi(2), g.fb(2), g.lob(2), g.hib(2), g.both);
      end
    end
  end
end
fid = fopen(fullfile(p.res, 'models_rivers.json'), 'w');  fprintf(fid, '%s\n', jsonencode(S));  fclose(fid);
end
