function r = rt_dry_humid(y, d, h, lon, lat, nb, k)
% Ratio of the geometric means of two groups of places: rows d of y over rows h, one result for each column of y.
% The blocks of 5 x 5 degrees that hold one or both groups are drawn together nb times. k: start of the random numbers.
% f, lo, hi  all places;  fb, lob, hib  each block counted once
v = [d; h];  [list, id] = rt_blocks(lon(v), lat(v), 5);  m = numel(list);  one = (1:numel(v))' <= numel(d);  nc = size(y, 2);
nd = accumarray(id(one), 1, [m 1]);  nh = accumarray(id(~one), 1, [m 1]);  sd = zeros(m, nc);  sh = zeros(m, nc);
for j = 1:nc, sd(:, j) = accumarray(id(one), y(d, j), [m 1]);  sh(:, j) = accumarray(id(~one), y(h, j), [m 1]); end
ad = sd ./ max(repmat(nd, 1, nc), 1);  ah = sh ./ max(repmat(nh, 1, nc), 1);  hd = nd > 0;  hh = nh > 0;
r.f = exp(sum(sd, 1) / sum(nd) - sum(sh, 1) / sum(nh));  r.fb = exp(sum(ad, 1) / sum(hd) - sum(ah, 1) / sum(hh));
rt_rand('start', k);  q = ceil(rt_rand(m, nb) * m);  z = zeros(nb, nc);  zb = zeros(nb, nc);
for j = 1:nc
  z(:, j)  = total(sd(:, j), q) ./ total(nd, q) - total(sh(:, j), q) ./ total(nh, q);
  zb(:, j) = total(ad(:, j), q) ./ total(double(hd), q) - total(ah(:, j), q) ./ total(double(hh), q);
end
r.empty = sum(any(isnan(z), 2));  z = z(~any(isnan(z), 2), :);  zb = zb(~any(isnan(zb), 2), :);   % a draw without one group
t = exp(rt_quant(z, [0.025 0.975]));   r.lo = t(1, :);   r.hi = t(2, :);
t = exp(rt_quant(zb, [0.025 0.975]));  r.lob = t(1, :);  r.hib = t(2, :);  r.n = [numel(d), numel(h)];  r.blocks = m;
end

function s = total(v, q)
s = sum(reshape(v(q), size(q)), 1)';
end
