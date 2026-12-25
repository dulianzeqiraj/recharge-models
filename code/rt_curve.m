function [n, e] = rt_curve(Q, P, E0)
% Parameter n of the curve of rt_curve_flow that gives the runoff Q, by bisection of ln n; NaN where no n does.
% e: elasticity of the runoff, d ln Q / d ln P = 1 + (P - Q)/Q / (1 + (E0/P)^n).
a = log(0.05) * ones(size(Q));  b = log(50) * ones(size(Q));
for i = 1:60
  c = (a + b) / 2;  up = rt_curve_flow(P, E0, exp(c)) > Q;  a(up) = c(up);  b(~up) = c(~up);      % the runoff falls as n grows
end
n = exp((a + b) / 2);  n(~(Q < P & Q > max(P - E0, 0)) | n > 49 | n < 0.051) = NaN;
e = 1 + (P - Q) ./ Q ./ (1 + (E0 ./ P) .^ n);
end
