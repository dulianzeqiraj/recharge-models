function S = rt_statements()
% Numerical check of the two statements of the article.
% split     largest difference between both sides of the split, and of the bounds (b) and (c), in random samples
% curve     e = 1 + b/((1 + b) ((1 + b)^(1/n) - 1)), b = (P/E0)^n, grows with n and the runoff falls with n, on a grid
% lines     runoff coefficient and elasticity along the curve for three values of P/E0
p = rt_paths();  rng(1, 'twister');  d = [0 -Inf -Inf];  N = 2000;
for i = 1:N
  k = 5 + ceil(45 * rand);  w = rand(k, 1);  w = w / sum(w);  x = exp(2 * randn(k, 5));                  % Rf, Rm, Qr, Qm, I
  m = @(v) exp(sum(w .* log(v)));  B = x(:, 5) .* x(:, 3);
  whole = m(x(:, 1) ./ x(:, 2));  one = m(x(:, 3) ./ x(:, 4));  two = m((x(:, 1) ./ x(:, 3)) ./ (x(:, 2) ./ x(:, 4)));
  d(1) = max(d(1), abs(log(whole) - log(one) - log(two)));
  c = rand * m(x(:, 1) ./ B);                                                                            % a constant allowed by (b)
  d(2) = max(d(2), log(m((c * B ./ x(:, 3)) ./ (x(:, 2) ./ x(:, 4)))) - log(two));                       % must stay below 0
  y = exp(2 * randn(k, 2));  C = m(y(:, 1) ./ y(:, 2)) / m(x(:, 1) ./ B);                                % the same constant in a second group
  d(3) = max(d(3), log(m(c * y(:, 2) ./ y(:, 1))) + log(C));                                             % must stay below 0
end
S.samples = N;  S.split = d(1);  S.ceiling = d(2);  S.contrast = d(3);
f = logspace(-1.5, 1.5, 61);  n = logspace(-1, 1.3, 400)';  [F, M] = meshgrid(f, n);  [e, q] = curve(F, M);
S.curve.p_e0 = [f(1), f(end)];  S.curve.n = [n(1), n(end)];  S.curve.smallest_step_e = min(min(diff(log(e - 1), 1, 1)));  S.curve.largest_step_q = max(max(diff(log(q), 1, 1)));
h = 1e-5;  P = F(:);  a = (log(rt_curve_flow(P * exp(h), ones(size(P)), M(:))) - log(rt_curve_flow(P * exp(-h), ones(size(P)), M(:)))) / (2 * h);
g = q(:) > 1e-3;  S.curve.against_derivative = max(abs(a(g) ./ e(g) - 1));
S.lines.p_e0 = [0.6 1 1.7];
for i = 1:3, [S.lines.e(i, :), S.lines.q(i, :)] = curve(S.lines.p_e0(i), logspace(-0.7, 1, 120)); end
fprintf('split %.1e, ceiling %.1e, contrast %.1e | steps: e %.1e, runoff %.1e | formula against derivative %.1e\n', d, S.curve.smallest_step_e, S.curve.largest_step_q, S.curve.against_derivative);
fid = fopen(fullfile(p.res, 'statements.json'), 'w');  fprintf(fid, '%s\n', jsonencode(S));  fclose(fid);
end

function [e, q] = curve(f, n)
% Elasticity and runoff coefficient Q/P for P/E0 = f.
b = f .^ n;  s = log1p(b) ./ n;  e = 1 + b ./ (1 + b) ./ expm1(s);  q = -expm1(-s);
end
