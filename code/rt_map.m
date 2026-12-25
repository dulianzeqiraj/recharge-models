function [Q, B] = rt_map(p, lon, lat, u)
% Runoff Q and baseflow B (mm/yr) of the map of Cheng et al. (2025).
% With u: mean of the four 0.25 degree cells in each half-degree cell (centre lon, lat), for the rows u.
% Without u: the 0.25 degree cell that holds the point lon, lat.
n = numel(lon);  Q = NaN(n, 1);  B = NaN(n, 1);
if nargin > 3
  r = round((90 - lat) / 0.25);  c = round((lon + 180) / 0.25);      % the four cells: rows r, r+1; columns c, c+1
  k = find(u(:))';  s = 0:1;
else
  r = floor((90 - lat) / 0.25) + 1;  c = floor((lon + 180) / 0.25) + 1;
  k = 1:n;  s = 0;
end
F = rt_tif(p.flow, reshape(bsxfun(@plus, r(k), s), [], 1));  G = rt_tif(p.base, reshape(bsxfun(@plus, r(k), s), [], 1));
for i = k
  if r(i) + s(end) > size(F, 1), continue, end                       % south of the map
  a = F(r(i) + s, c(i) + s);  d = G(r(i) + s, c(i) + s);  v = ~isnan(a) & ~isnan(d);
  if any(v(:)), Q(i) = mean(a(v));  B(i) = mean(d(v)); end
end
end
