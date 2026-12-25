function S = rt_split()
% Virginia: the difference between field and model recharge split into three factors.
% Over many years recharge R leaves as groundwater outflow G or as evapotranspiration from
% groundwater E, and runoff Q is G plus surface runoff. The model has E = 0, so its recharge is its
% baseflow B. Then
%   Rf/Rm = (Qf/Qm) * ((Gf/Qf)/(Bm/Qm)) * (Rf/Gf),
% that is runoff, share of baseflow in runoff, and outlet other than the river.
% Field: counties of Virginia, Table 16 of Sanford et al. (2012), 1971-2000, inches a year
% (data/virginia.csv; the model cell of each county from the coordinates in Moeck et al., 2020).
p   = rt_paths();
fid = fopen(p.county);
C   = textscan(fid, ['%s' repmat(' %f', 1, 9)], 'Delimiter', ',', 'HeaderLines', 1);  fclose(fid);
V   = 25.4 * [C{2:8}];                                 % P ET E surface R G Q, mm/yr
la  = C{9};  lo = C{10};
S.counties = size(V, 1);
S.balance  = max(max(abs([V(:, 5) - V(:, 6) - V(:, 3), V(:, 7) - V(:, 6) - V(:, 4), V(:, 7) - V(:, 1) + V(:, 2)])));
r = 100 * V(:, 3) ./ V(:, 5);
S.riparian_share = [median(r) min(r) max(r)];          % evapotranspiration from groundwater, % of recharge

M = cell(10, 1);
for k = 1:10, M{k} = load(fullfile(p.res, sprintf('model_fold%d.mat', k)), 'lon', 'lat', 'r_gw', 'baseflow', 'runoff_total', 'ET', 'dTWS'); end
row = NaN(size(la));
for i = 1:numel(la)
  if isnan(la(i)), continue, end
  a = find(M{1}.lon == lo(i));  b = find(M{1}.lat == la(i));
  if ~isnan(M{1}.r_gw(a, b)), row(i) = sub2ind(size(M{1}.r_gw), a, b); end
end
use = ~isnan(row);  [cells, ~, id] = unique(row(use));  n = numel(cells);
F = zeros(n, 7);
for j = 1:7, F(:, j) = accumarray(id, V(use, j), [n 1], @mean); end    % mean of the counties in a cell
Y = zeros(n, 5, 10);                                                   % P ET Q B R of the model
for k = 1:10
  m = M{k};
  Y(:, :, k) = [m.ET(cells) + m.runoff_total(cells) + m.dTWS(cells), m.ET(cells), m.runoff_total(cells), m.baseflow(cells), m.r_gw(cells)];
end
S.used  = sum(use);  S.cells = n;
S.field = struct('P', mean(F(:, 1)), 'ET', mean(F(:, 2)), 'riparian', mean(F(:, 3)), 'surface', mean(F(:, 4)), ...
                 'R', mean(F(:, 5)), 'G', mean(F(:, 6)), 'Q', mean(F(:, 7)));
A = mean(Y, 3);
S.model = struct('P', mean(A(:, 1)), 'ET', mean(A(:, 2)), 'surface', mean(A(:, 3) - A(:, 4)), 'R', mean(A(:, 5)), ...
                 'B', mean(A(:, 4)), 'Q', mean(A(:, 3)));
S.baseflow_share = 100 * [sum(F(:, 6)) / sum(F(:, 7)), sum(A(:, 4)) / sum(A(:, 3))];     % field, model
[S.ratio, S.factors] = split(F, A);
S.part = 100 * log(S.factors) / log(S.ratio);          % part of the logarithm of the ratio, %
for k = 1:10, [S.fold_ratio(k, 1), S.fold_factors(k, :)] = split(F, Y(:, :, k)); end
% Baseflow from the shape of the hydrograph (program PART) instead of the specific conductance of the
% water: 61% against 72% of runoff, means over the watersheds of the same report; E stays the same.
H = F;  H(:, 6) = 61 / 72 * F(:, 6);  H(:, 5) = H(:, 6) + F(:, 3);
[S.graphical_ratio, S.graphical_factors] = split(H, A);
S.excess = S.field.R - S.model.R;                      % mm/yr, against S.field.riparian
fprintf('Virginia: %d of %d counties in %d cells; largest gap in the field balance %.1f mm/yr\n', S.used, S.counties, n, S.balance);
fprintf('  evapotranspiration from groundwater: %.1f%% of recharge (%.1f to %.1f)\n', S.riparian_share);
fprintf('  recharge field/model %.2f = runoff %.2f x share of baseflow %.2f x other outlet %.2f\n', S.ratio, S.factors);
fprintf('  ten simulations: %.2f to %.2f\n', min(S.fold_ratio), max(S.fold_ratio));
fprintf('  with graphical separation: %.2f = %.2f x %.2f x %.2f\n', S.graphical_ratio, S.graphical_factors);
end

function [r, f] = split(F, A)
% Geometric means over the cells, so that the product of the three factors is the ratio.
g = @(x) exp(mean(log(x)));
r = g(F(:, 5) ./ A(:, 5));
f = [g(F(:, 7) ./ A(:, 3)), g((F(:, 6) ./ F(:, 7)) ./ (A(:, 5) ./ A(:, 3))), g(F(:, 5) ./ F(:, 6))];
end
