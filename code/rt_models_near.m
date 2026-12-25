function S = rt_models_near(nb)
% Seventh step (plan_7.md). Runoff of eight global models and H2MV near the field sites, from the measured rivers.
% For a field cell the rivers within a distance and in the same climate are taken, and the model is read at the cell of the
% river. Columns of f, lo, hi, fb, lob, hib:
%   1  field / model, (Rf + 1)/(Rm + 1)
%   2  runoff, rivers / model: mean over the rivers of ln((q + 1)/(Qm + 1))
%   3  recharge per unit of runoff: 1 divided by 2
%   4  runoff with the map at the field cell, (Qo + 1)/(Qm + 1)
if nargin < 1, nb = 4000; end
p = rt_paths();
T = load(fullfile(p.res, 'field_table.mat'));  G = load(p.rivers);
u = T.use & ~isnan(T.R) & ~isnan(T.ai) & ~isnan(T.Rf);
[Qo, Bo] = rt_map(p, T.lon, T.lat, u);  u = u & ~isnan(Qo) & ~isnan(Bo);
S.model = {'CLM4.5', 'CWatM', 'H08', 'JULES-W1', 'LPJmL', 'MATSIRO', 'PCR-GLOBWB', 'WaterGAP2', 'mean of eight', 'H2MV'};
[Rc, Qc] = rt_eight(p, T.lon, T.lat);  Rc(:, 10) = T.R;  Qc(:, 10) = mean(T.Qm, 2);  [Rr, Qr] = rt_eight(p, G.lon, G.lat);
u = u & all(~isnan(Rc), 2) & all(~isnan(Qc), 2);  S.cells = [sum(u & T.ai >= 0.5), sum(u & T.ai < 0.5)];
g = all(~isnan(Qr(:, 1:9)), 2) & all(~isnan(Rr(:, 1:9)), 2) & G.index > 0 & ~isnan(G.ai) & ~isnan(G.q) & G.area <= 10000 & ~(G.snow >= 0.2);
D = rt_distance(T.lon, T.lat, G.lon, G.lat);
vir = ~cellfun('isempty', strfind(T.ref, 'hydrologic cycle in Virginia'));
sel = {'all', true(size(u)), 100; 'within 50 km', true(size(u)), 50; 'within 200 km', true(size(u)), 200; 'without Virginia', ~vir, 100};
S.climate = {'humid', 'dry'};  S.row = {};  h = 0;
for c = 1:2
  for k = 1:size(sel, 1)
    for m = 1:10
      y = near(T, G, D, u & sel{k, 2} & (T.ai >= 0.5) == (c == 1), g & (G.ai >= 0.5) == (c == 1) & ~isnan(Qr(:, m)), sel{k, 3}, Rc(:, m), Qc(:, m), Qr(:, m), Qo);
      q = find(~isnan(y(:, 2)));  rt_rand('start', 7);
      r = rt_means(y(q, :), T.lon(q), T.lat(q), nb);  r.climate = S.climate{c};  r.name = sel{k, 1};  r.model = S.model{m};  r.n = numel(q);
      r.runoff = verdict(r, 2);  r.map = verdict(r, 4);  r.both = r.hi(2) < 1 && r.hib(2) < 1 && r.lo(3) > 1 && r.lob(3) > 1;
      h = h + 1;  S.row{h} = r;
      if k == 1
        fprintf('%-5s %-13s n %3d (%2d) field %.2f %.2f | runoff %.2f [%.2f %.2f] once %.2f [%.2f %.2f] %-9s | rest %.2f [%.2f %.2f] once %.2f [%.2f %.2f] | map %.2f [%.2f %.2f] once %.2f [%.2f %.2f] %-9s both %d\n', ...
          r.climate, r.model, r.n, r.blocks, r.f(1), r.fb(1), r.f(2), r.lo(2), r.hi(2), r.fb(2), r.lob(2), r.hib(2), r.runoff, r.f(3), r.lo(3), r.hi(3), r.fb(3), r.lob(3), r.hib(3), ...
          r.f(4), r.lo(4), r.hi(4), r.fb(4), r.lob(4), r.hib(4), r.map, r.both);
      else
        fprintf('%-5s %-16s %-13s n %3d (%2d) runoff %.2f [%.2f %.2f] once %.2f [%.2f %.2f] %-9s both %d\n', r.climate, r.name, r.model, r.n, r.blocks, r.f(2), r.lo(2), r.hi(2), r.fb(2), r.lob(2), r.hib(2), r.runoff, r.both);
      end
    end
  end
end
fid = fopen(fullfile(p.res, 'models_near.json'), 'w');  fprintf(fid, '%s\n', jsonencode(S));  fclose(fid);
end

function y = near(T, G, D, cells, rivers, km, R, Q, Qr, Qo)
y = NaN(numel(cells), 4);
for i = find(cells)'
  j = find(rivers & D(i, :)' <= km);  if isempty(j), continue, end
  y(i, 1) = log((T.Rf(i) + 1) / (R(i) + 1));  y(i, 2) = mean(log((G.q(j) + 1) ./ (Qr(j) + 1)));
  y(i, 3) = y(i, 1) - y(i, 2);  y(i, 4) = log((Qo(i) + 1) / (Q(i) + 1));
end
end

function v = verdict(r, k)
v = 'undecided';
if r.hi(k) < 1 && r.hib(k) < 1, v = 'too much'; elseif r.lo(k) > 1 && r.lob(k) > 1, v = 'too little'; end
end
