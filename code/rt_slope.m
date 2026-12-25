function S = rt_slope(T, set1, opt)
% Trend of the excess with depth to water for one group of methods, at equal P/PET.
% G = exp(-d (z75 - z25)): factor by which the excess grows from deep to shallow water.
d = struct('offset', 1, 'depth', 'site', 'aimin', 0, 'aimax', Inf, 'deg', 5, 'nb', 2000, 'seed', 1);
fn = fieldnames(opt);  for i = 1:numel(fn), d.(fn{i}) = opt.(fn{i}); end
if isempty(set1), in1 = true(numel(T.m), 1);
else, in1 = false(numel(T.m), 1); for i = 1:numel(set1), in1 = in1 | strcmp(T.m, set1{i}); end
end
if strcmp(d.depth, 'site'), w = T.wtd; else, w = T.wtdc; end
u = T.use & in1 & ~isnan(T.R) & ~isnan(w) & ~isnan(T.ai) & ~isnan(T.Rf) & T.ai >= d.aimin & T.ai < d.aimax;
y = log((T.Rf(u) + d.offset) ./ (T.R(u) + d.offset));
x = log(T.ai(u));  x = x - mean(x);  z = log(max(w(u), 1));
X = [ones(sum(u), 1), x, x.^2, z - mean(z)];
b = rt_huber(X, y);
q = rt_quant(z, [0.25 0.75]);  dz = q(2) - q(1);
S.n = sum(u);  S.depth = exp(q');  S.G = exp(-b(4) * dz);
list = rt_blocks(T.lon(u), T.lat(u), d.deg);  nb = numel(list);
rt_rand('start', d.seed);  B = NaN(d.nb, 1);
for k = 1:d.nb
  while true
    r = cell2mat(list(ceil(rt_rand(nb, 1) * nb)));
    if rank(X(r, :)) == 4, break, end
  end
  c = rt_huber(X(r, :), y(r));  B(k) = -c(4) * dz;
end
S.blocks = nb;  S.Gci = exp(rt_quant(B, [0.025 0.975]))';
end
