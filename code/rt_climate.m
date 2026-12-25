function C = rt_climate(T, nb)
% Step 1. Excess of field over model recharge in four classes of P/PET.
if nargin < 2, nb = 4000; end
edge = [0 0.2 0.5 1 Inf];
u = T.use & ~isnan(T.R) & ~isnan(T.ai) & ~isnan(T.Rf);
e = (T.Rf + 1) ./ (T.R + 1);
Pm = mean(T.Pm, 2);
rt_rand('start', 1);
for c = 1:5
  if c <= 4, q = u & T.ai >= edge(c) & T.ai < edge(c + 1); else, q = u; end
  i = find(q);  C.n(c, 1) = numel(i);
  C.excess(c, 1) = median(e(i));
  C.below(c, 1)  = 100 * mean(T.Rf(i) < T.R(i));
  C.field(c, 1)  = median(T.Rf(i));  C.model(c, 1) = median(T.R(i));
  C.fieldP(c, 1) = 100 * median(T.Rf(i) ./ T.Pw(i));  C.modelP(c, 1) = 100 * median(T.R(i) ./ Pm(i));
  C.wg(c, 1)     = median((T.Rf(i) + 1) ./ (T.Rwg(i) + 1));
  list = rt_blocks(T.lon(i), T.lat(i), 5);  m = numel(list);  b = NaN(nb, 2);
  ei = e(i);  lt = T.Rf(i) < T.R(i);
  for k = 1:nb
    r = cell2mat(list(ceil(rt_rand(m, 1) * m)));
    b(k, :) = [median(ei(r)), 100 * mean(lt(r))];
  end
  qn = rt_quant(b, [0.025 0.975]);
  C.excessci(c, :) = qn(:, 1)';  C.belowci(c, :) = qn(:, 2)';  C.blocks(c, 1) = m;
end
end
