function S = rt_contrast(T, set1, set2, opt)
% Does the excess of field over model recharge grow towards shallow water tables more in the
% estimates of set1 (recharge before plants use groundwater) than in those of set2 (after it)?
% y = a_m + b1 x + b2 x^2 + d_m z + e,  x = ln(P/PET), z = ln(depth).
% F = exp(-(d_1 - d_2) (z75 - z25)).
% With opt.step = s (metres) z is 0 for places with water within s metres and 1 for deeper water.
d = struct('offset', 1, 'fold', 0, 'depth', 'site', 'ratio', false, 'support', true, 'skip', '', 'step', 0, 'deg', 5, 'nb', 4000, 'seed', 1);
fn = fieldnames(opt);  for i = 1:numel(fn), d.(fn{i}) = opt.(fn{i}); end
in1 = member(T.m, set1);  in2 = member(T.m, set2);
if d.fold > 0, Rm = T.Rm(:, d.fold); else, Rm = T.R; end
if strcmp(d.depth, 'site'), w = T.wtd; else, w = T.wtdc; end
Rf = T.Rf;
if d.ratio                                            % both divided by their own precipitation
  Pm = mean(T.Pm, 2);  Rf = 1000 * Rf ./ T.Pw;  Rm = 1000 * Rm ./ Pm;
end
u = T.use & (in1 | in2) & ~isnan(Rm) & ~isnan(w) & ~isnan(T.ai) & ~isnan(Rf);
if ~isempty(d.skip), u = u & ~strcmp(T.cont, d.skip); end
if d.support
  lo = max(min(T.ai(u & in1)), min(T.ai(u & in2)));  hi = min(max(T.ai(u & in1)), max(T.ai(u & in2)));
  u  = u & T.ai >= lo & T.ai <= hi;
else
  lo = min(T.ai(u));  hi = max(T.ai(u));
end
y  = log((Rf(u) + d.offset) ./ (Rm(u) + d.offset));
x  = log(T.ai(u));  z = log(max(w(u), 1));  g = in1(u);
if d.step > 0, z = double(w(u) > d.step); end
xm = mean(x);  x = x - xm;  zm = mean(z);  zc = z - zm;
X  = [double(g), double(~g), x, x.^2, zc .* g, zc .* (~g)];
[b, s] = rt_huber(X, y);
q  = rt_quant(z, [0.25 0.75]);  dz = q(2) - q(1);
if d.step > 0, dz = 1; end
S.near = [sum(w(u) <= 8 & g), sum(w(u) <= 8 & ~g)];    % places with water within 8 m
S.n1 = sum(g);  S.n2 = sum(~g);  S.ai = [lo hi];  S.depth = exp(q');  S.dz = dz;  S.scatter = s;
S.d1 = b(5);  S.d2 = b(6);  S.F = exp(-(b(5) - b(6)) * dz);
S.F1 = exp(-b(5) * dz);  S.F2 = exp(-b(6) * dz);
S.level = exp(b(1) - b(2));                           % set1 over set2 at the mean climate and depth
list = rt_blocks(T.lon(u), T.lat(u), d.deg);  nb = numel(list);
rt_rand('start', d.seed);
B  = NaN(d.nb, 5);  tries = 0;
for k = 1:d.nb
  while true
    tries = tries + 1;
    r = cell2mat(list(ceil(rt_rand(nb, 1) * nb)));
    if d.step > 0
      v = [sum(z(r) == 0 & g(r)), sum(z(r) == 1 & g(r)), sum(z(r) == 0 & ~g(r)), sum(z(r) == 1 & ~g(r))];
      if min(v) >= 2 && rank(X(r, :)) == 6, break, end
    elseif sum(g(r)) >= 5 && numel(unique(z(r(g(r))))) >= 4 && rank(X(r, :)) == 6
      break
    end
  end
  c = rt_huber(X(r, :), y(r));
  B(k, :) = [-(c(5) - c(6)) * dz, -c(5) * dz, -c(6) * dz, c(1) - c(2), c(5) - c(6)];
end
S.blocks = nb;  S.tries = tries;
ci = exp(rt_quant(B(:, 1:4), [0.025 0.975]));
S.Fci = ci(:, 1)';  S.F1ci = ci(:, 2)';  S.F2ci = ci(:, 3)';  S.levelci = ci(:, 4)';
S.sd = std(B(:, 5));                                  % standard error of d_1 - d_2
S.prob = mean(B(:, 1) > 0);
end

function t = member(m, s)
t = false(numel(m), 1);
for i = 1:numel(s), t = t | strcmp(m, s{i}); end
end
