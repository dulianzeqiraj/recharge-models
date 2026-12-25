function [b, s] = rt_huber(X, y)
% Linear fit with Huber weights (k = 1.345) and the scale from the median absolute residual.
b = X \ y;  s = 0;
for it = 1:60
  r  = y - X * b;
  s  = 1.4826 * median(abs(r - median(r)));
  if s < 1e-10, return, end
  w  = min(1, 1.345 * s ./ max(abs(r), 1e-12));
  q  = sqrt(w);
  bn = (X .* q) \ (y .* q);
  if max(abs(bn - b)) < 1e-7 * (1 + max(abs(b))), b = bn; return, end
  b = bn;
end
end
