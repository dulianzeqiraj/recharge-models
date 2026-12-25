function S = rt_pairs(L)
% Cells that hold an estimate from water-table rises and one from chloride or other tracers, and the
% number of places with both methods needed to see whether the ratio of the two doubles from deep to
% shallow water (two groups of equal size, 5% two-sided, power 80%).
key = round((L.lon + 180) * 4) * 10000 + round((L.lat + 90) * 4);
[k, ~, g] = unique(key);
S.ratio = [];  S.withCl = 0;  S.ncell = 0;  S.lon = [];  S.lat = [];
for i = 1:numel(k)
  r = find(g == i & L.use);
  a = r(strcmp(L.m(r), 'WTF'));  b = r(strcmp(L.m(r), 'CMB'));  c = r(strcmp(L.m(r), 'tracer'));
  if isempty(a) || (isempty(b) && isempty(c)), continue, end
  S.ncell = S.ncell + 1;  S.withCl = S.withCl + ~isempty(b);
  S.ratio(end + 1, 1) = mean(log(L.Rf(a))) - mean(log(L.Rf([b; c])));
  S.lon(end + 1, 1) = L.lon(r(1));  S.lat(end + 1, 1) = L.lat(r(1));
end
S.median = exp(median(S.ratio));
S.sd     = std(S.ratio);
S.need   = zeros(1, 3);  sd = [S.sd, 0.5, 1];
rng(1, 'twister');
for j = 1:3
  n = 3;
  while power2(n, sd(j)) < 0.8, n = n + 1; end
  S.need(j) = n;                                     % places in each of the two groups
end
S.sdused = sd;
end

function p = power2(n, s)
% Power of the two-sample t test for a difference ln 2, by simulation of the noncentral t.
N = 200000;  v = 2 * n - 2;
d = log(2) / (s * sqrt(2 / n));
c = tcrit(v);
t = (randn(N, 1) + d) ./ sqrt(2 * gammarnd(v / 2, N) / v);
p = mean(abs(t) > c);
end

function g = gammarnd(a, N)
% Gamma(a, 1) variates (Marsaglia and Tsang).
if a < 1, g = gammarnd(a + 1, N) .* rand(N, 1) .^ (1 / a); return, end
d = a - 1 / 3;  c = 1 / sqrt(9 * d);  g = zeros(N, 1);  todo = (1:N)';
while ~isempty(todo)
  x = randn(numel(todo), 1);  v = (1 + c * x) .^ 3;  u = rand(numel(todo), 1);
  ok = v > 0 & log(u) < 0.5 * x .^ 2 + d - d * v + d * log(max(v, realmin));
  g(todo(ok)) = d * v(ok);  todo = todo(~ok);
end
end

function c = tcrit(v)
% 97.5% point of Student's t, from the incomplete beta function by bisection.
lo = 1.9;  hi = 13;
for i = 1:60
  c = (lo + hi) / 2;
  p = 1 - 0.5 * betainc(v / (v + c ^ 2), v / 2, 0.5);
  if p < 0.975, lo = c; else, hi = c; end
end
end
