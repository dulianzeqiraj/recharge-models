function q = rt_quant(x, p)
% Quantiles with linear interpolation, column by column; NaN left out.
q = NaN(numel(p), size(x, 2));
for j = 1:size(x, 2)
  v = sort(x(~isnan(x(:, j)), j));  n = numel(v);
  if n == 0, continue, end
  h = (n - 1) * p(:) + 1;  l = floor(h);  u = min(l + 1, n);
  q(:, j) = v(l) + (h - l) .* (v(u) - v(l));
end
end
