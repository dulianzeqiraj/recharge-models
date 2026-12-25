function S = rt_outlet()
% Step 0. Does the recharge of the published model equal its baseflow in the long term?
% Also: global ratios of the water balance, weighted by the area of the cells.
p = rt_paths();
n = 10;
S.fold = (1:n)';
for k = 1:n
  M   = load(fullfile(p.res, sprintf('model_fold%d.mat', k)));
  ok  = ~isnan(M.r_gw) & ~isnan(M.ET);
  [~, LA] = ndgrid(M.lon, M.lat);
  A   = (sind(LA + 0.5) - sind(LA - 0.5));            % relative area of a 1-degree cell
  A(~ok) = 0;
  tot = @(X) sum(X(ok) .* A(ok)) / sum(A(ok));
  R = tot(M.r_gw);  B = tot(M.baseflow);  Q = tot(M.runoff_total);  E = tot(M.ET);
  P = E + Q + tot(M.dTWS);
  S.R(k, 1) = R;  S.B(k, 1) = B;  S.Q(k, 1) = Q;  S.E(k, 1) = E;  S.P(k, 1) = P;
  S.dGW(k, 1) = tot(M.dGW);
  d   = M.r_gw(ok) - M.baseflow(ok);
  big = M.r_gw(ok) > 1;
  S.maxdiff(k, 1)  = max(abs(d));
  rel = abs(d(big)) ./ M.r_gw(ok & M.r_gw > 1);
  S.reldiff50(k, 1) = median(rel);
  S.reldiff99(k, 1) = rt_quant(rel, 0.99);
  r1  = d - M.dGW(ok);
  S.residual(k, 1) = max(abs(r1));
  S.ncell(k, 1) = sum(ok(:));
  S.neg(k, 1)   = sum(M.r_gw(ok) < 0);
end
S.RP = 100 * S.R ./ S.P;  S.QP = 100 * S.Q ./ S.P;  S.BQ = 100 * S.B ./ S.Q;  S.BP = 100 * S.B ./ S.P;
fprintf('fold    P      ET     Q      B      R     Q/P   B/Q   B/P   R/P   max|R-B|  99%% of |R-B|/R\n');
for k = 1:n
  fprintf('%2d  %6.1f %6.1f %6.1f %6.1f %6.1f  %5.2f %5.2f %5.2f %5.2f  %7.2f   %8.4f\n', k, S.P(k), S.E(k), S.Q(k), ...
    S.B(k), S.R(k), S.QP(k), S.BQ(k), S.BP(k), S.RP(k), S.maxdiff(k), S.reldiff99(k));
end
fprintf('median over folds: Q/P %.2f  B/Q %.2f  B/P %.2f  R/P %.2f\n', median(S.QP), median(S.BQ), median(S.BP), median(S.RP));
end
