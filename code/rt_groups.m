function G = rt_groups(T, nb)
% Median excess of field over model recharge in dry (P/PET < 0.5) and humid (>= 0.5) climates:
% by region, by field method, by region for the estimates with a recorded method alone, and without
% the study of Virginia, which holds most of the humid cells of North America.
% med, lo, hi     all cells; 95% interval from resampling blocks of 5 x 5 degrees
% medb, lob, hib  each block counted once (median of the medians of the blocks)
if nargin < 2, nb = 4000; end
u = T.use & ~isnan(T.R) & ~isnan(T.ai) & ~isnan(T.Rf);
e = (T.Rf + 1) ./ (T.R + 1);
region = {'all', 'Africa', 'Australia', 'North America', 'other regions'};
big = strcmp(T.cont, 'Africa') | strcmp(T.cont, 'Australia') | strcmp(T.cont, 'North America');
rec = ~strcmp(T.m, 'none');
vir = ~cellfun('isempty', strfind(T.ref, 'hydrologic cycle in Virginia'));
sel = {true(size(u)), strcmp(T.cont, 'Africa'), strcmp(T.cont, 'Australia'), strcmp(T.cont, 'North America'), ~big, ...
       strcmp(T.m, 'WTF'), strcmp(T.m, 'CMB'), strcmp(T.m, 'tracer'), strcmp(T.m, 'balance'), ~rec};
G.name = [region, {'WTF', 'chloride', 'tracers', 'water balance', 'not recorded'}, ...
          strcat(region, ', method recorded'), {'all, without Virginia', 'North America, without Virginia'}];
for i = 1:5, sel{10 + i} = sel{i} & rec; end
sel{16} = ~vir;  sel{17} = sel{4} & ~vir;
rt_rand('start', 1);
for i = 1:numel(sel)
  for c = 1:2
    if c == 1, q = find(u & sel{i} & T.ai < 0.5); else, q = find(u & sel{i} & T.ai >= 0.5); end
    v = e(q);  list = rt_blocks(T.lon(q), T.lat(q), 5);  m = numel(list);
    vb = zeros(m, 1);  for j = 1:m, vb(j) = median(v(list{j})); end
    b = NaN(nb, 2);
    for k = 1:nb
      r = ceil(rt_rand(m, 1) * m);  b(k, :) = [median(v(cell2mat(list(r)))), median(vb(r))];
    end
    z = rt_quant(b, [0.025 0.975]);
    G.n(i, c)   = numel(q);    G.blocks(i, c) = m;   G.below(i, c) = 100 * mean(T.Rf(q) < T.R(q));
    G.med(i, c) = median(v);   G.lo(i, c)  = z(1, 1);  G.hi(i, c)  = z(2, 1);
    G.medb(i, c) = median(vb); G.lob(i, c) = z(1, 2);  G.hib(i, c) = z(2, 2);
  end
end
end
