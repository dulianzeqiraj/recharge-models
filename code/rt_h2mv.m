function [r, q] = rt_h2mv(p, lon, lat)
% Mean recharge and runoff of the ten simulations of H2MV in the one-degree cell that holds the point, mm/yr.
r = zeros(numel(lon), 1);  q = r;
for k = 1:10
  M = load(fullfile(p.res, sprintf('model_fold%d.mat', k)), 'lon', 'lat', 'r_gw', 'runoff_total');
  if k == 1
    a = zeros(numel(lon), 1);  b = a;
    for i = 1:numel(lon)
      x = find(abs(M.lon - lon(i)) <= 0.5, 1);  y = find(abs(M.lat - lat(i)) <= 0.5, 1);
      if ~isempty(x) && ~isempty(y), a(i) = x;  b(i) = y; end
    end
    in = a > 0;  j = sub2ind(size(M.r_gw), a(in), b(in));  r(~in) = NaN;  q(~in) = NaN;
  end
  r(in) = r(in) + M.r_gw(j) / 10;  q(in) = q(in) + M.runoff_total(j) / 10;
end
end
