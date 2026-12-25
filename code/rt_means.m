function G = rt_means(y, lon, lat, nb, deg)
% Means of the columns of y (logarithms of factors), one row for each place, with 95% intervals from resampling
% blocks of deg x deg degrees nb times (5 if deg is not given).
% f, lo, hi     geometric means over the places;  fb, lob, hib  with each block counted once
% m, mlo, mhi   medians over the places;          mb, mblo, mbhi  medians of the block medians
if nargin < 5, deg = 5; end
[list, id] = rt_blocks(lon, lat, deg);  m = numel(list);  nc = size(y, 2);
s = zeros(m, nc);  k = accumarray(id, 1, [m 1]);
for j = 1:nc, s(:, j) = accumarray(id, y(:, j), [m 1]); end
G.blocks = m;  a = s ./ repmat(k, 1, nc);
G.f = exp(sum(s, 1) / sum(k));  G.fb = exp(mean(a, 1));
r = ceil(rt_rand(m, nb) * m);  z = zeros(nb, nc);  zb = zeros(nb, nc);  w = reshape(k(r), m, nb);
for j = 1:nc
  sj = s(:, j);  aj = a(:, j);
  z(:, j) = (sum(reshape(sj(r), m, nb), 1) ./ sum(w, 1))';  zb(:, j) = mean(reshape(aj(r), m, nb), 1)';
end
t = exp(rt_quant(z, [0.025 0.975]));   G.lo = t(1, :);   G.hi = t(2, :);
t = exp(rt_quant(zb, [0.025 0.975]));  G.lob = t(1, :);  G.hib = t(2, :);

d = zeros(m, nc);                                    % medians of the blocks
for i = 1:m, d(i, :) = median(y(list{i}, :), 1); end
c = accumarray([r(:), reshape(repmat(1:nb, m, 1), [], 1)], 1, [m nb]);      % times each block is drawn
for j = 1:nc
  [v, o] = sort(y(:, j));  w = cumsum(c(id(o), :), 1);  half = repmat(w(end, :) / 2, numel(v), 1);
  z(:, j) = (v(sum(w < half, 1) + 1) + v(sum(w <= half, 1) + 1)) / 2;       % median of the cells drawn
  dj = d(:, j);  zb(:, j) = median(reshape(dj(r), m, nb), 1)';
end
G.m = exp(median(y, 1));   t = exp(rt_quant(z, [0.025 0.975]));   G.mlo = t(1, :);   G.mhi = t(2, :);
G.mb = exp(median(d, 1));  t = exp(rt_quant(zb, [0.025 0.975]));  G.mblo = t(1, :);  G.mbhi = t(2, :);
end
