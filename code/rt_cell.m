function C = rt_cell(lo, la)
% Values of the published model in one 1-degree cell (default 19-20 E, 41-42 N, coast of Albania).
if nargin < 2, lo = 19.5; la = 41.5; end
p = rt_paths();
for k = 1:10
  M = load(fullfile(p.res, sprintf('model_fold%d.mat', k)));
  [~, i] = min(abs(M.lon - lo));  [~, j] = min(abs(M.lat - la));
  C.lon = M.lon(i);  C.lat = M.lat(j);
  C.valid(k, 1) = M.nvalid(i, j);
  C.R(k, 1) = M.r_gw(i, j);  C.B(k, 1) = M.baseflow(i, j);  C.Q(k, 1) = M.runoff_total(i, j);  C.E(k, 1) = M.ET(i, j);
  C.P(k, 1) = M.ET(i, j) + M.runoff_total(i, j) + M.dTWS(i, j);
  C.cycle(k, :) = reshape(M.cycle(i, j, :), 1, 12);
end
fprintf('cell %.1f E, %.1f N: months with values %s\n', C.lon, C.lat, mat2str(C.valid'));
fprintf('recharge %s mm/yr\n', mat2str(round(C.R'))), fprintf('P %s, runoff %s\n', mat2str(round(C.P')), mat2str(round(C.Q')));
fprintf('month   '); fprintf('%6d', 1:12); fprintf('\nmean    '); fprintf('%6.1f', mean(C.cycle)); fprintf('\nlowest  '); fprintf('%6.1f', min(C.cycle)); fprintf('\nhighest '); fprintf('%6.1f', max(C.cycle)); fprintf('\n');
end
